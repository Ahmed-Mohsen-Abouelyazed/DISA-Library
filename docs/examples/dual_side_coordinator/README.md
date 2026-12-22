# Dual-Side Coordinator Example

**Scenario:** Two parallel sorting lines (Side A & B) with shared diverter using `FB_Coordinator`

---

## System Overview

```
          ┌─────────────┐
    Boxes │  Infeed     │
    ─────►│  Conveyor   │
          └──────┬──────┘
                 ▼
          ┌─────────────┐
          │  Diverter   │◄─── FB_Coordinator decides
          └──────┬──────┘
        ┌────────┴────────┐
        ▼                 ▼
   ┌─────────┐       ┌─────────┐
   │ Side A  │       │ Side B  │
   │ Sorting │       │ Sorting │
   │ Line    │       │ Line    │
   └────┬────┘       └────┬────┘
        ▼                 ▼
   ┌─────────┐       ┌─────────┐
   │ Pallet  │       │ Pallet  │
   │ FIFO A  │       │ FIFO B  │
   └─────────┘       └─────────┘
```

---

## Hardware

| Signal | Side | Type | Address |
|--------|------|------|---------|
| `xDI_Infeed_Photoeye` | Shared | DI | `%IX0.0` |
| `xDO_Diverter_A` | Shared | DO | `%QX0.0` |
| `xDO_Diverter_B` | Shared | DO | `%QX0.1` |
| `xDI_SideA_Conv_FB` | A | DI | `%IX1.0` |
| `xDI_SideA_Div_FB` | A | DI | `%IX1.1` |
| `xDI_SideB_Conv_FB` | B | DI | `%IX2.0` |
| `xDI_SideB_Div_FB` | B | DI | `%IX2.1` |

---

## GVL_IO_Mapping

```st
VAR_GLOBAL RETAIN
    (* Shared *)
    xDI_Infeed_PE : BOOL;
    xDO_Divert_A : BOOL;
    xDO_Divert_B : BOOL;
    
    (* Side A *)
    xDI_SideA_Conv_FB : BOOL;
    xDI_SideA_Div_FB : BOOL;
    xDO_SideA_Conv : BOOL;
    xDO_SideA_Div : BOOL;
    
    (* Side B *)
    xDI_SideB_Conv_FB : BOOL;
    xDI_SideB_Div_FB : BOOL;
    xDO_SideB_Conv : BOOL;
    xDO_SideB_Div : BOOL;
END_VAR
```

---

## Coordinator Instance (Layer 4)

```st
fbCoordinator(
    rCycleTime := GVL_System.tCycleTime,
    module := stCoordinator
);
```

---

## Side Sequence Instances (Layer 4)

```st
fbSideA_Sequence(
    rCycleTime := GVL_System.tCycleTime,
    module := stSideA
);

fbSideB_Sequence(
    rCycleTime := GVL_System.tCycleTime,
    module := stSideB
);
```

---

## Coordinator Logic (Simplified)

```st
(* FB_Coordinator internal arbitration *)
CASE stat_r_state OF
    0: (* Idle *)
        IF stCoordinator.Cmd.xEnable THEN
            stat_r_state := 10;
        END_IF;
    
    10: (* Wait for box at infeed *)
        IF GVL_IO_Mapping.xDI_Infeed_PE THEN
            (* Decide side based on load balancing *)
            IF stSideA.Sts.nPalletCount < stSideB.Sts.nPalletCount THEN
                stat_n_nextSide := 1;  (* Side A *)
            ELSE
                stat_n_nextSide := 2;  (* Side B *)
            END_IF;
            stat_r_state := 20;
        END_IF;
    
    20: (* Actuate diverter *)
        IF stat_n_nextSide = 1 THEN
            GVL_IO_Mapping.xDO_Divert_A := TRUE;
            GVL_IO_Mapping.xDO_Divert_B := FALSE;
            stCoordinator.Sts.nActiveSide := 1;
        ELSE
            GVL_IO_Mapping.xDO_Divert_A := FALSE;
            GVL_IO_Mapping.xDO_Divert_B := TRUE;
            stCoordinator.Sts.nActiveSide := 2;
        END_IF;
        stat_r_state := 30;
    
    30: (* Wait for diverter feedback *)
        IF (stat_n_nextSide = 1 AND GVL_IO_Mapping.xDI_SideA_Div_FB) OR
           (stat_n_nextSide = 2 AND GVL_IO_Mapping.xDI_SideB_Div_FB) THEN
            (* Push to side FIFO *)
            FC_FIFO_Push(
                stFIFO := GVL_Sequence.stSideFIFO[stat_n_nextSide],
                stData := stNewPallet
            );
            stat_r_state := 10;  (* Back to wait *)
        END_IF;
    
    99: (* Fault *)
        GVL_IO_Mapping.xDO_Divert_A := FALSE;
        GVL_IO_Mapping.xDO_Divert_B := FALSE;
END_CASE;
```

---

## Deviant Detection

```st
(* Check for unexpected box at wrong side *)
IF GVL_IO_Mapping.xDI_SideA_Conv_FB AND stCoordinator.Sts.nActiveSide = 2 THEN
    (* Box arrived at Side A but diverter sent to B *)
    stCoordinator.Flt.FaultActive := TRUE;
    stCoordinator.Flt.nFaultID := 6001;  (* Deviant detected *)
    stat_r_state := 99;
END_IF;

IF GVL_IO_Mapping.xDI_SideB_Conv_FB AND stCoordinator.Sts.nActiveSide = 1 THEN
    stCoordinator.Flt.FaultActive := TRUE;
    stCoordinator.Flt.nFaultID := 6001;
    stat_r_state := 99;
END_IF;
```

---

## UDT Configuration

```st
(* typeSide_FCfg - per side *)
stSideA.FCfg.nMaxPallets := 10;
stSideA.FCfg.tPalletTimeout := T#30s;
stSideA.FCfg.bAutoMode := TRUE;

stSideB.FCfg.nMaxPallets := 10;
stSideB.FCfg.tPalletTimeout := T#30s;
stSideB.FCfg.bAutoMode := TRUE;
```

---

## HMI Interface

| HMI Element | UDT Member | Access |
|-------------|------------|--------|
| Enable Coordinator | `stCoordinator.Cmd.xEnable` | Write |
| Active Side | `stCoordinator.Sts.nActiveSide` | Read |
| Side A Pallets | `stSideA.Sts.nPalletCount` | Read |
| Side B Pallets | `stSideB.Sts.nPalletCount` | Read |
| Deviant Count | `stCoordinator.Sts.nDeviantCount` | Read |
| Fault Active | `stCoordinator.Flt.FaultActive` | Read |
| Reset | `stCoordinator.Cmd.xReset` | Write |

---

## Fault Scenarios

| FaultID | Condition | Reaction |
|---------|-----------|----------|
| 6001 | Deviant detected (box at wrong side) | Stop diverter, Fault |
| 6002 | Diverter feedback timeout | Stop, Fault |
| 6003 | Side FIFO overflow | Hold infeed, Fault |
| 6004 | Both sides full | Hold infeed, Warning |
| 6005 | Side sequence fault | Coordinator fault |

---

## FIFO Structure (GVL_Sequence)

```st
VAR_GLOBAL RETAIN
    stSideFIFO : ARRAY[1..2] OF typeFIFO;  (* 1=SideA, 2=SideB *)
    nNextPalletID : UDINT := 1;
END_VAR

(* typeFIFO: Circular buffer *)
TYPE typeFIFO :
STRUCT
    FCfg : typeFIFO_FCfg;   (* nCapacity := 10 *)
    Sts  : typeFIFO_Sts;    (* nCount, nHead, nTail *)
    Cmd  : typeFIFO_Cmd;    (* xPush, xPop, xClear *)
    Par  : typeFIFO_Par;
    Flt  : typeFIFO_Flt;
    Data : ARRAY[1..10] OF typePartData;
END_STRUCT
END_TYPE
```

---

## Load Balancing Strategy

```st
(* Configurable in typeSide_Par *)
stSideA.Par.rLoadWeight := 1.0;  (* Equal priority *)
stSideB.Par.rLoadWeight := 1.0;

(* Or weighted for different speed lines *)
(* stSideA.Par.rLoadWeight := 1.5;  (* Faster line gets more *)
(* stSideB.Par.rLoadWeight := 1.0; *)
```

---

## Integration with Batch

```st
(* When batch completes on Side A *)
IF stSideA.Sts.nState = 6 THEN  (* Complete *)
    (* Notify coordinator side available *)
    stCoordinator.Cmd.xSideAFree := TRUE;
    (* Get next pallet ID for next batch *)
    GVL_Sequence.nNextPalletID := GVL_Sequence.nNextPalletID + 1;
END_IF;
```