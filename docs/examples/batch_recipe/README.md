# Batch Recipe Example

**Scenario:** Pharmaceutical batch process using `FB_Batch_Sequence` (ISA-88 10-state machine)

---

## Recipe Structure (typeSequenceMeta)

```st
TYPE typeSequenceMeta :
STRUCT
    sRecipeID : STRING[32];        (* e.g., "BATCH-001" *)
    sProductName : STRING[64];     (* e.g., "Aspirin 500mg" *)
    rBatchSize : REAL;             (* Target quantity *)
    rTargetPV : REAL;              (* Target temp/pressure *)
    tStepDurations : ARRAY[1..10] OF TIME;  (* Per-state durations *)
    rStepParams : ARRAY[1..10] OF REAL;     (* Per-state setpoints *)
    xStepEnabled : ARRAY[1..10] OF BOOL;    (* Skip disabled steps *)
END_STRUCT
END_TYPE
```

---

## Batch Instance (Layer 4)

```st
fbBatch_Reactor(
    rCycleTime := GVL_System.tCycleTime,
    module := stBatch_Reactor
);
```

---

## Recipe Loading (HMI/SCADA)

```st
(* Load recipe into GVL_Sequence *)
GVL_Sequence.stCurrentRecipe.sRecipeID := 'BATCH-2024-001';
GVL_Sequence.stCurrentRecipe.sProductName := 'Aspirin 500mg';
GVL_Sequence.stCurrentRecipe.rBatchSize := 1000.0;  (* kg *)

(* Step durations *)
GVL_Sequence.stCurrentRecipe.tStepDurations[1] := T#30s;   (* Idle→Charging *)
GVL_Sequence.stCurrentRecipe.tStepDurations[2] := T#5m;    (* Charging *)
GVL_Sequence.stCurrentRecipe.tStepDurations[3] := T#2m;    (* Heating *)
GVL_Sequence.stCurrentRecipe.tStepDurations[4] := T#30m;   (* Reaction *)
GVL_Sequence.stCurrentRecipe.tStepDurations[5] := T#10m;   (* Cooling *)
GVL_Sequence.stCurrentRecipe.tStepDurations[6] := T#5m;    (* Discharging *)
GVL_Sequence.stCurrentRecipe.tStepDurations[7] := T#2m;    (* Cleaning *)

(* Step setpoints *)
GVL_Sequence.stCurrentRecipe.rStepParams[3] := 85.0;   (* Heat to 85°C *)
GVL_Sequence.stCurrentRecipe.rStepParams[4] := 85.0;   (* Hold 85°C *)
GVL_Sequence.stCurrentRecipe.rStepParams[5] := 25.0;   (* Cool to 25°C *)
```

---

## UDT Configuration

```st
(* typeBatch_FCfg *)
stBatch_Reactor.FCfg.tStepTimeout := T#1h;        (* Global step timeout *)
stBatch_Reactor.FCfg.bAutoAdvance := TRUE;        (* Auto next step *)
stBatch_Reactor.FCfg.bHoldAtEnd := FALSE;         (* Hold at complete *)

(* typeBatch_Par - recipe parameters loaded at runtime *)
(* Setpoints come from GVL_Sequence.stCurrentRecipe *)
```

---

## HMI Interface

| HMI Element | UDT Member | Access |
|-------------|------------|--------|
| Recipe ID | `GVL_Sequence.stCurrentRecipe.sRecipeID` | Read/Write |
| Start Batch | `stBatch_Reactor.Cmd.xStart` | Write |
| Hold | `stBatch_Reactor.Cmd.xHold` | Write |
| Resume | `stBatch_Reactor.Cmd.xResume` | Write |
| Abort | `stBatch_Reactor.Cmd.xAbort` | Write |
| Reset | `stBatch_Reactor.Cmd.xReset` | Write |
| Current State | `stBatch_Reactor.Sts.nState` | Read |
| State Name | `stBatch_Reactor.Sts.sStateName` | Read |
| Current Step | `stBatch_Reactor.Sts.nStep` | Read |
| Step Progress | `stBatch_Reactor.Sts.rStepProgress` | Read (0–100%) |
| Batch Progress | `stBatch_Reactor.Sts.rBatchProgress` | Read (0–100%) |
| Fault Active | `stBatch_Reactor.Flt.FaultActive` | Read |

---

## ISA-88 State Mapping

| State # | ISA-88 Name | PackML Equivalent | Description |
|---------|-------------|-------------------|-------------|
| 0 | **Idle** | Idle | Waiting for start |
| 1 | **Charging** | Execute | Load raw materials |
| 2 | **Heating** | Execute | Heat to reaction temp |
| 3 | **Reaction** | Execute | Main reaction hold |
| 4 | **Cooling** | Execute | Cool to discharge temp |
| 5 | **Discharging** | Execute | Unload product |
| 6 | **Cleaning** | Execute | CIP/SIP cycle |
| 7 | **Holding** | Holding | Paused (hold cmd) |
| 8 | **Aborting** | Aborting | Emergency stop |
| 99 | **Fault** | Aborted | Fault latched |

---

## Fault Scenarios

| FaultID | Condition | Reaction |
|---------|-----------|----------|
| 5001 | Step timeout exceeded | Abort → Fault |
| 5002 | Temperature deviation > 5°C | Hold → Fault if persists |
| 5003 | Pressure exceed limit | Abort → Fault |
| 5004 | Invalid recipe (missing steps) | Prevent start |
| 5005 | Scale weight mismatch | Hold → Fault |

---

## Batch Report Generation

```st
(* At state 0 after complete, generate report *)
IF stBatch_Reactor.Sts.nState = 0 AND 
   stBatch_Reactor.Sts.bBatchComplete THEN
    (* Write to CSV/log *)
    Report.sRecipeID := GVL_Sequence.stCurrentRecipe.sRecipeID;
    Report.tStartTime := GVL_Sequence.tBatchStart;
    Report.tEndTime := DT#NOW;
    Report.rActualYield := stBatch_Reactor.Sts.rActualYield;
    Report.xPassed := NOT stBatch_Reactor.Flt.FaultActive;
    (* Save report *)
END_IF;
```

---

## FIFO Tracking Integration

```st
(* Each batch gets pallet ID from Coordinator *)
stBatch_Reactor.Cmd.nPalletID := GVL_Sequence.nNextPalletID;
(* Pallet tracked through FB_Coordinator FIFO *)
```