# DISA Library — Architecture & Design Decisions

> **DISA** = **D**eterministic **I**ndustrial **S**ystems **A**rchitecture

This document describes the architectural principles, design patterns, and rationale behind both libraries in this repository.

---

## 1. Core Design Philosophy

### 1.1 Determinism First
Both libraries are built for **deterministic cyclic execution**:
- Fixed cycle time (50ms default for CoDeSys)
- No dynamic memory allocation
- No recursion
- All loops bounded by compile-time constants
- Scan cycle layers execute in fixed order every cycle

### 1.2 Schynemakers 5-Part UDT Pattern
Every control module uses a structured data type with five parts:

```
typeModule
├── FCfg  (Configuration)  — Hardware addresses, enable flags, mode settings
├── Sts   (Status)         — Process values, state, ready/fault flags
├── Cmd   (Command)        — Operator/sequence commands (Start, Stop, Reset, Auto)
├── Par   (Parameter)      — Tuning parameters, limits, timeouts
└── Flt   (Fault)          — FaultActive, FaultID, FaultTime
```

**Benefits:**
- Uniform interface across all modules
- HMI/SCADA can generically browse any module
- Clear separation: config (engineering) vs parameters (operator) vs status (runtime)
- Fault information always in same location

### 1.3 Fault-First Execution
Every Function Block follows this pattern:

```st
IF module.Flt.FaultActive THEN
    (* Safe state: disable outputs, hold/reset internal state *)
    module.Cmd.Enable := FALSE;
    module.Sts.Ready := FALSE;
    stat_r_state := 99;  (* Fault state *)
ELSE
    (* Normal state machine execution *)
    CASE stat_r_state OF ...
END_CASE;
END_IF;
```

---

## 2. CoDeSys Library Architecture

### 2.1 6-Layer Scan Cycle (PRG_Main_Cycle)

```
┌─────────────────────────────────────────────────────────────┐
│                    CYCLIC TASK (t#50ms)                     │
├─────────────────────────────────────────────────────────────┤
│ L1  Input Conditioning    │ Phys → Log, edge detection      │
│ L2  Safety                │ E-stop, system ready, blink     │
│ L3  Mode Management       │ Auto/Manual, step arbitration   │
│ L4  Domain Control        │ PID, Batch, Motor, Axis, Coord  │
│ L5  Output Interlocking   │ Log → Phys, safety mask         │
│ L6  Diagnostics           │ Fault latching, watchdog, cycle │
└─────────────────────────────────────────────────────────────┘
```

**Layer Independence:** Each layer reads only from previous layers; no backward dependencies.

### 2.2 Folder Organization (7 Folders)

| Folder | Contents | Retentive? |
|--------|----------|------------|
| `System` | GVL_System, GVL_Sequence | Yes (RETAIN) |
| `IO` | GVL_IO_Mapping, FC_Input/Output_Mapping | Yes (RETAIN) |
| `Utilities` | FC_Safety_Logic, FC_FIFO_Push/Pop | No (stateless) |
| `Data_Types` | 68+ DUTs (all Schynemakers) | N/A |
| `Control_FBs` | 6 FBs (PID, Motor, Axis, Batch, Coordinator, Mode) | VAR_STAT persistent |
| `Main_Programs` | PLC_PRG (stub), PRG_Main_Cycle | VAR_STAT in PRG |
| `Test` | TEST_MINIMAL | No |

### 2.3 Function vs Function Block Discipline

| Category | Examples | State? |
|----------|----------|--------|
| **FC (Pure)** | FC_Input_Mapping, FC_Output_Mapping, FC_FIFO_Push/Pop, FC_Safety_Logic* | No (stateless) |
| **FB (Stateful)** | FB_PID_Control, FB_Motor_Control, FB_Axis_Control, FB_Batch_Sequence, FB_Coordinator, FB_Mode_Manager | Yes (VAR_STAT) |

*FC_Safety_Logic uses `VAR_STAT` for blink timers and E-stop latch — acceptable for safety function.

### 2.4 Data Type Hierarchy (68+ DUTs)

```
Base Types (5-part Schynemakers)
├── typePID       → FB_PID_Control
├── typeMotor     → FB_Motor_Control
├── typeAxis      → FB_Axis_Control
├── typeBatch     → FB_Batch_Sequence
├── typeSide      → FB_Mode_Manager, FB_Coordinator
├── typeSideData  → FB_Mode_Manager
├── typeSequenceMeta → FB_Mode_Manager
├── typeMachineStatus  → HMI/System
├── typePartData       → FIFO tracking
├── typeSensorSignals  → Input conditioning
├── typeActuatorCommands → Output interlocking
├── typePIDLoop        → Multi-loop PID
└── typeFIFO           → FC_FIFO_Push/Pop
```

---

## 3. TIA Portal Library Architecture

### 3.1 Global Data Block Strategy

| DB | Number | Purpose | Retentive |
|----|--------|---------|-----------|
| `DB_IO_Mapping` | DB1 | Physical I/O → Logical signals (NO/NC normalization) | Yes |
| `DB_Sequence` | DB2 | PackML state + FIFO pallet buffer (10 slots) | Yes |
| `DB_System` | DB3 | System status, box counter, safety flags | Yes |

### 3.2 PackML State Machine (FB_State_Handler)

```
States (per ISA-TR88.00.02 / PackML):
  0  Aborted        (E-Stop / Major Fault)
  1  Idle           (Ready to start)
  2  Starting       (Initialization)
  3  Executing      (Normal production)
  4  Paused         (Hold/Stop commanded)
  5  Stopping       (Graceful stop)
  6  Clearing       (Reset from Abort)
  9  Aborted        (Duplicate for transition)
```

**Transitions implemented in LAD Networks 4-15:**
- Network 4: E-Stop → Aborted (highest priority)
- Network 5: Fault watchdog → Aborted
- Network 6: Reset from Aborted → Clearing
- Network 8: Clearing → Idle (FIFO reset)
- Network 9: Idle + Start → Starting
- Network 10: Starting + Load_Position → Executing
- Network 11: Executing + Stop → Paused
- Network 12: Paused + Start (Auto) → Executing
- Network 13: Executing → STS_Running
- Network 14: Idle → STS_Ready
- Network 15: Scene Running check

### 3.3 FIFO Pallet Buffer (Embedded in DB_Sequence)

```st
Pipeline : STRUCT
    Height_Buffer : ARRAY[0..9] OF UDT_Pallet_Data;
    Write_Index   : INT;  (* Sensor entry *)
    Read_Index    : INT;  (* Turntable exit *)
    Items_In_Pipe : INT;  (* Count *)
END_STRUCT
```

`UDT_Pallet_Data`:
- `is_Tall`, `is_Short` (BOOLEAN)
- `Measured` (BOOLEAN)
- `ID` (INT)
- `Timestamp` (DATE_AND_TIME)

---

## 4. Cross-Library Comparison

| Aspect | CoDeSys Library | TIA Library |
|--------|-----------------|-------------|
| **Paradigm** | Component toolkit (reusable blocks) | Application library (machine-specific) |
| **Language** | ST (textual, OOP-ready) | LAD (graphical, TIA-native) |
| **State Machine** | ISA-88 Batch (10 states) in ST | PackML (8 states) in LAD |
| **FIFO** | Generic FC + typeFIFO DUT | Embedded in DB_Sequence |
| **Safety** | FC_Safety_Logic (ST, separate timers) | FC_Safety_Logic (LAD, edge arrays) |
| **I/O Mapping** | FC_Input/Output_Mapping (pure FCs) | FC_Input/Output_Mapping (LAD, DB-backed) |
| **Extensibility** | High (inheritance, interfaces possible) | Low (TIA V19 limitations) |
| **HMI Integration** | GVL variables, CoDeSys Visu | DB variables, WinCC Unified/TIA Portal |

---

## 5. Design Patterns Used

| Pattern | CoDeSys | TIA | Description |
|---------|---------|-----|-------------|
| **Schynemakers UDT** | ✅ Full | ✅ Partial (UDT_Machine_Status, UDT_Pallet_Data) | 5-part module structure |
| **State Machine** | ✅ CASE in ST | ✅ LAD Networks | Deterministic transitions |
| **Edge Detection** | ✅ Caller-passed | ✅ STAT arrays in FB | Rising/falling edge |
| **Fault Latching** | ✅ VAR_STAT in FB | ✅ STAT in FB | Persistent until Reset |
| **Circular Buffer** | ✅ FC_FIFO + typeFIFO | ✅ Array + indices in DB | FIFO for part tracking |
| **Mode Gating** | ✅ FB_Mode_Manager | ⚠️ Auto_Selected in DB | Auto/Manual arbitration |
| **Output Interlock** | ✅ FC_Output_Mapping | ✅ FC_Output_Mapping | Safety mask on outputs |

---

## 6. Retentive Data Strategy

| Data | CoDeSys | TIA |
|------|---------|-----|
| System status | GVL_System (RETAIN) | DB_System (Retentive) |
| Sequence state | GVL_Sequence (RETAIN) | DB_Sequence (Retentive) |
| I/O mapping | GVL_IO_Mapping (RETAIN) | DB_IO_Mapping (Retentive) |
| FB internal state | VAR_STAT (cycle-persistent) | STAT in FB (cycle-persistent) |
| Power-cycle survival | Requires RETAIN on GVL | DB Retentive = survives |

**Gap:** CoDeSys `VAR_STAT` does **not** survive power cycle/download. Fix: add critical state to GVL_RETAIN or use `VAR_GLOBAL RETAIN` mirror.

---

## 7. Testing & Verification

### 7.1 CoDeSys
- `codesys_sim_test` cases for each FB
- Simulation: Factory I/O / SoftPLC
- Compile: 0 errors, 0 warnings (except license)

### 7.2 TIA
- PLCSIM Advanced for simulation
- Trace/Watch table for state verification
- Compile: 0 errors

---

## 8. Future Architecture Evolution

| Phase | CoDeSys | TIA |
|-------|---------|-----|
| **v1.0** (current) | ST blocks, 6-layer scan, 68 DUTs | LAD blocks, PackML, 3 DBs |
| **v1.1** | Add `FB_ControlModuleBase` inheritance | Port PID/Motor/Axis to SCL |
| **v1.2** | Interfaces (`I_ControlModule`) | OPC UA server config |
| **v2.0** | Full OOP, `.library` package | TIA Portal V20+ features |

---

## 9. References

- **ISA-88 / S88.01** — Batch Control Models
- **ISA-TR88.00.02** — PackML Implementation Guide
- **Schynemakers, B.** — "Structured PLC Programming" (5-part UDT)
- **Siemens Automation Framework** — LPMLv2022, CPG Template, LGF, LPD
- **IEC 61131-3 3rd Edition** — Structured Text, Function Blocks, OOP
- **CoDeSys 3.5 SP22** — OOP Features, Simulation, Test Manager