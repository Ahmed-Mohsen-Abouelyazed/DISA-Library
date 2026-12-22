# Detailed Documentation — Block & Type Reference

Complete reference for all Function Blocks, Functions, Data Types, and Global Variables in both libraries.

---

## CoDeSys Library (src/coodesys/)

---

### Programs

#### PRG_Main_Cycle
**Purpose:** 6-layer deterministic scan cycle entry point  
**Cycle Time:** 50ms (configured in Task Configuration)  
**Layers:**
| Layer | Name | Key Blocks | Description |
|-------|------|------------|-------------|
| L1 | Input Conditioning | FC_Input_Mapping | Phys → Log, edge detection |
| L2 | Safety | FC_Safety_Logic | E-stop latch, system ready, blink |
| L3 | Mode Management | FB_Mode_Manager | Auto/Manual, step arbitration |
| L4 | Domain Control | FB_PID_Control, FB_Batch_Sequence, FB_Motor_Control, FB_Axis_Control, FB_Coordinator | Control modules |
| L5 | Output Interlocking | FC_Output_Mapping | Log → Phys, safety mask |
| L6 | Diagnostics | — | Fault latching, watchdog, cycle time |

**Variables:** Instantiates all 6 FBs; holds local data (stSide_1, stSide_2, stPID, stBatch, stMotor, stAxis, stSequenceMeta, etc.)

#### PLC_PRG
**Purpose:** Minimal boot program (required by CoDeSys)  
**Content:** Empty — all logic in PRG_Main_Cycle

---

### Function Blocks (Control_FBs/)

#### FB_PID_Control
**Purpose:** Parallel-form PID with anti-windup  
**Interface:**
```st
VAR_INPUT
    Execute    : BOOL;     (* Start PID computation *)
    Reset      : BOOL;     * Reset integral, state *)
    rCycleTime : REAL;     (* Actual cycle time in seconds, e.g. 0.05 *)
END_VAR
VAR_OUTPUT
    Done       : BOOL;     (* Computation complete *)
    Busy       : BOOL;     (* Running *)
    Error      : BOOL;     (* Fault occurred *)
    FaultID    : INT;      (* Fault code *)
END_VAR
VAR_IN_OUT
    pid        : typePID;  (* Schynemakers 5-part UDT *)
END_VAR
```

**States:** 0=Idle, 10=Init, 20=Compute, 99=Fault  
**Features:** Anti-windup (integral clamped to MV limits), derivative kick prevention, configurable Kp/Ti/Td, SP/MV limits

#### FB_Motor_Control
**Purpose:** Motor start/stop/jog with feedback monitoring  
**Interface:**
```st
VAR_INPUT
    fbkRun    : BOOL;      (* Run feedback from contactor *)
    fbkFault  : BOOL;      (* Motor fault feedback *)
END_VAR
VAR_IN_OUT
    motor     : typeMotor; (* Schynemakers UDT *)
END_VAR
```

**States:** 0=Idle, 10=Starting, 20=Running, 30=Stopping, 99=Fault  
**Jog Mode:** Independent of main state machine (Cmd.Jog → Sts.Jogging)  
**Faults:** 1=External fault, 2=Start timeout, 3=Run feedback lost

#### FB_Axis_Control
**Purpose:** Axis positioning, homing, jog with software limits  
**Interface:**
```st
VAR_INPUT
    fbkPosition : LREAL;   (* Actual position *)
    fbkVelocity : LREAL;   (* Actual velocity *)
    fbkHomed    : BOOL;    (* Homed status *)
    fbkMoving   : BOOL;    (* Moving status *)
END_VAR
VAR_IN_OUT
    axis        : typeAxis; (* Schynemakers UDT *)
END_VAR
```

**States:** 0=Idle, 10=Homing, 20=Positioning, 30=Jogging, 40=InPosition, 99=Fault  
**Modes:** Home, MoveAbs, MoveRel, JogPos, JogNeg  
**Limits:** Configurable positive/negative software limits (Par.LimitPos/Neg)  
**Faults:** 1=Limit exceeded / external fault

#### FB_Batch_Sequence
**Purpose:** ISA-88 / PackML batch state machine (10 states)  
**Interface:**
```st
VAR_INPUT
    fbkEquipmentStopped : BOOL; (* Equipment stopped confirmation *)
END_VAR
VAR_IN_OUT
    batch : typeBatch; (* Schynemakers UDT *)
END_VAR
```

**States (ISA-88 Procedural Model):**
| State | Name | Description |
|-------|------|-------------|
| 0 | Idle | Waiting for Start |
| 1 | Running | Executing steps |
| 2 | Holding | Stopping gracefully |
| 3 | Held | Paused, waiting for Restart |
| 4 | Stopping | Stop commanded |
| 5 | Stopped | Stopped, ready for Reset/Start |
| 6 | Aborting | Abort commanded |
| 7 | Aborted | Aborted, waiting for Reset |
| 8 | Complete | Sequence finished |
| 9 | Restart | Restart from Held |
| 10 | Reset | Reset to Idle |

**Commands:** Cmd.Start, Cmd.Stop, Cmd.Hold, Cmd.Abort, Cmd.Restart, Cmd.Reset  
**Parameters:** Par.TotalSteps, Par.StepDwellTime  
**Faults:** Equipment fault, step timeout

#### FB_Coordinator
**Purpose:** Dual-side coordination with deviant detection & grant arbitration  
**Interface:**
```st
VAR_INPUT
    S1_Step         : INT;
    S1_is_Deviant   : BOOL;
    S2_Step         : INT;
    S2_is_Deviant   : BOOL;
END_VAR
VAR_OUTPUT
    S1_Grant        : BOOL;
    S2_Grant        : BOOL;
END_VAR
```

**Logic:** Priority to lower step number (earlier in sequence); deviant side loses grant immediately

#### FB_Mode_Manager
**Purpose:** Equipment module mode gating (Auto/Manual) with step counter  
**Interface:**
```st
VAR_INPUT
    System_Ready     : BOOL;
    Safety_Healthy   : BOOL;
END_VAR
VAR_IN_OUT
    Side_1, Side_2         : typeSide;
    Side_1_Data, Side_2_Data : typeSideData;
    Sequence_Meta_Data      : typeSequenceMeta;
END_VAR
VAR_OUTPUT
    System_Executing : BOOL;
END_VAR
```

**Modes:** 0=Off, 1=Manual, 2=Auto  
**Auto Mode:** Step counter increments on System_Ready edge  
**Manual Mode:** HMI/operator controls individual side enable

---

### Functions (Utilities/ & IO/)

#### FC_Safety_Logic
**Purpose:** E-stop latch, system ready, 1Hz/5Hz blink lights  
**Interface:**
```st
VAR_INPUT
    xEStop         : BOOL;
    xSystemReady   : BOOL;
    xSafetyReset   : BOOL;
END_VAR
VAR_OUTPUT
    xBlink1Hz      : BOOL;
    xBlink5Hz      : BOOL;
END_VAR
VAR_STAT
    stat_b_EStop_Latched     : BOOL;
    stat_r_BlinkTimer1Hz     : TIME;
    stat_r_BlinkTimer5Hz     : TIME;
    stat_b_Blink1Hz          : BOOL;
    stat_b_Blink5Hz          : BOOL;
END_VAR
```

**Return:** `TRUE` = Safety healthy (no E-stop, system ready)  
**Fixed:** Separate timers for 1Hz (500ms) and 5Hz (100ms)

#### FC_Input_Mapping
**Purpose:** NO/NC normalization + edge detection (pure function)  
**Interface:**
```st
VAR_INPUT
    xPhysInput       : BOOL;
    bIsNormallyClosed : BOOL;
    xPhysInput_Prev  : BOOL;  (* Previous state from caller *)
END_VAR
VAR_OUTPUT
    xRising  : BOOL;  (* Rising edge *)
    xFalling : BOOL;  (* Falling edge *)
END_VAR
```

**Return:** Normalized logical input (TRUE = active)  
**Pure:** No VAR_STAT — edge detection state passed by caller

#### FC_Output_Mapping
**Purpose:** Safety-masked logical → physical output (pure function)  
**Interface:**
```st
VAR_INPUT
    xCmdOutput     : BOOL;
    xSafetyHealthy : BOOL;
END_VAR
```

**Return:** `xCmdOutput` if safety healthy, else FALSE  
**Pure:** No VAR_STAT

#### FC_FIFO_Push
**Purpose:** Circular buffer push  
**Interface:**
```st
VAR_INPUT
    xExecute : BOOL;
    xData    : BOOL;
END_VAR
VAR_IN_OUT
    fifo : typeFIFO;
END_VAR
```

**Return:** TRUE if pushed, FALSE if full

#### FC_FIFO_Pop
**Purpose:** Circular buffer pop  
**Interface:**
```st
VAR_INPUT
    xExecute : BOOL;
END_VAR
VAR_OUTPUT
    xData : BOOL;
END_VAR
VAR_IN_OUT
    fifo : typeFIFO;
END_VAR
```

**Return:** TRUE if popped, FALSE if empty

---

### Global Variable Lists (System/, IO/)

#### GVL_System (RETAIN)
| Variable | Type | Description |
|----------|------|-------------|
| xSystem_Ready | BOOL | Master system ready |
| xSystem_Executing | BOOL | System executing (from Mode_Manager) |
| xEmergency_Stop_Active | BOOL | E-stop active |
| xSafety_Healthy | BOOL | Safety healthy (from FC_Safety_Logic) |

#### GVL_Sequence (RETAIN)
| Variable | Type | Description |
|----------|------|-------------|
| nCurrent_Step | INT | Active sequence step |
| nNext_Step | INT | Next step |
| nLast_Step | INT | Previous step |
| tStep_Timer_ET | TIME | Step elapsed time |

#### GVL_IO_Mapping (RETAIN)
| Variable | Type | Description |
|----------|------|-------------|
| xEStop | BOOL | E-stop input |
| xSystemReady | BOOL | System ready input |
| xSafetyReset | BOOL | Safety reset input |
| xMotorRunFeedback | BOOL | Motor run feedback |
| xMotorFaultFeedback | BOOL | Motor fault feedback |
| lrexAxisPosition | LREAL | Axis position |
| lrexAxisVelocity | LREAL | Axis velocity |
| xAxisHomed | BOOL | Axis homed |
| xAxisMoving | BOOL | Axis moving |
| nSide1_Step | INT | Side 1 step |
| xSide1_is_Deviant | BOOL | Side 1 deviant |
| nSide2_Step | INT | Side 2 step |
| xSide2_is_Deviant | BOOL | Side 2 deviant |
| xSide1_Grant | BOOL | Side 1 grant |
| xSide2_Grant | BOOL | Side 2 grant |
| xBlink1Hz | BOOL | 1Hz blink |
| xBlink5Hz | BOOL | 5Hz blink |

---

### Data Types (Data_Types/) — Schynemakers 5-Part Pattern

Each module type combines 5 parts:
```
typeModule
├── FCfg : typeModule_FCfg  (Configuration)
├── Sts  : typeModule_Sts   (Status)
├── Cmd  : typeModule_Cmd   (Command)
├── Par  : typeModule_Par   (Parameter)
└── Flt  : typeModule_Flt   (Fault)
```

#### typePID
| Part | Key Members |
|------|-------------|
| FCfg | Enabled, Mode |
| Sts  | PV, SP, MV, Output, Error, InAuto, State |
| Cmd  | Auto, Reset, Track |
| Par  | Kp, Ti, Td, SP_High/Low_Limit, MV_High/Low_Limit |
| Flt  | FaultActive, FaultID, FaultTime |

#### typeMotor
| Part | Key Members |
|------|-------------|
| FCfg | Enabled, Has_Jog, Has_Feedback |
| Sts  | Running, Jogging, Ready, State |
| Cmd  | Run, Jog, Reset |
| Par  | StartTimeout |
| Flt  | FaultActive, FaultID, FaultTime |

#### typeAxis
| Part | Key Members |
|------|-------------|
| FCfg | Enabled, Has_Homing, Has_Jog, Has_Limits |
| Sts  | Homing, Homed, Moving, Jogging, InPosition, Ready, State, Position, TargetPos |
| Cmd  | Home, MoveAbs, MoveRel, JogPos, JogNeg, Reset, TargetPos |
| Par  | LimitPos, LimitNeg, LimitPosEn, LimitNegEn, PosTolerance |
| Flt  | FaultActive, FaultID, FaultTime |

#### typeBatch
| Part | Key Members |
|------|-------------|
| FCfg | Enabled |
| Sts  | State, Running, Held, Complete, Fault, CurrentStep |
| Cmd  | Start, Stop, Hold, Abort, Restart, Reset |
| Par  | TotalSteps, StepDwellTime |
| Flt  | FaultActive, FaultID, FaultTime |

#### typeSide
| Part | Key Members |
|------|-------------|
| FCfg | Enabled |
| Sts  | State, Active, Fault |
| Cmd  | Enable, Auto_Request, Manual_Request |
| Par  | — |
| Flt  | FaultActive, FaultID, FaultTime |

#### typeSideData
| Part | Key Members |
|------|-------------|
| FCfg | — |
| Sts  | Auto_Mode, Manual_Mode, Fault |
| Cmd  | Enable, Auto_Request, Manual_Request |
| Par  | — |
| Flt  | FaultActive, FaultID, FaultTime |

#### typeSequenceMeta
| Part | Key Members |
|------|-------------|
| FCfg | — |
| Sts  | — |
| Cmd  | — |
| Par  | Max_Steps |
| Flt  | — |

#### typeFIFO
| Part | Key Members |
|------|-------------|
| FCfg | Capacity |
| Sts  | Head, Tail, Count |
| Cmd  | — |
| Par  | — |
| Flt  | Overflow, Underflow |

*(Remaining DUTs follow same pattern: typeMachineStatus, typePartData, typeSensorSignals, typeActuatorCommands, typePIDLoop, etc.)*

---

## TIA Portal Library (src/tia_portal/MyLibrary_V0/)

---

### Global Data Blocks

#### DB_IO_Mapping [DB1]
**Purpose:** Physical I/O → Logical signals (NO/NC normalization)  
**Inputs (16 BOOL):** L_High_Sensor, L_Low_Sensor, L_Pallet_Sensor, L_Loaded, L_At_Left_Entry, L_At_Right_Entry, L_At_Left_Exit, L_At_Right_Exit, L_Start, L_Stop, L_Reset, L_E_Stop, L_Auto_Mode, L_Scene_Running  
**Outputs (11 BOOL):** CMD_Conv_Entry, CMD_Load_Rollers, CMD_Unload_Rollers, CMD_Transf_Left, CMD_Transf_Right, CMD_Conv_Left, CMD_Conv_Right, CMD_Start_Light, CMD_Reset_Light, CMD_Stop_Light, ACC_Counter_Value (INT)

#### DB_Sequence [DB2]
**Purpose:** PackML state + FIFO pallet buffer  
**State Variables:** Current_Step (INT), Box_Tall, Box_Short, Transfer_Complete, New_Pallet_Entering, Step_Timer_ET (TIME), Last_Step (INT)  
**FIFO Pipeline:** Height_Buffer[0..9] of UDT_Pallet_Data, Write_Index, Read_Index, Items_In_Pipe

#### DB_System [DB3]
**Purpose:** System status, box counter, safety flags  
**Variables:** System_Ready, Box_Counter_ACC, Auto_Selected, Emergency_Stop_Active, Safety_Reset_Req, Safety_Healthy

---

### Functions

#### FC_Input_Mapping [FC1] (LAD)
**Purpose:** NO/NC sensor normalization  
**Inputs:** 14 physical BOOL inputs (Phys_High_Sensor, Phys_Low_Sensor, ..., Phys_Auto_Selector, Phys_Scene_Running)  
**Outputs:** 14 logical BOOL outputs (Log_High_Sensor, Log_Low_Sensor, ..., Log_Auto_Selector, Log_Scene_Running)  
**Networks:** 14 networks — Networks 1-8 direct pass (NO), Networks 9-14 inverted (NC)

#### FC_Output_Mapping [FC3] (LAD)
**Purpose:** Safety-interlocked outputs + counter to HMI  
**Inputs:** Stat_System_Ready, 10 CMD_* BOOLs, Counter_Value (INT)  
**Outputs:** 10 Phys_* BOOLs, Phys_Counter_Out (INT)  
**Network 1:** All outputs ANDed with Stat_System_Ready  
**Network 2:** MOVE Counter_Value → Phys_Counter_Out

#### FC_Safety_Logic [FC2] (LAD)
**Purpose:** E-stop latch/unlatch, auto mode, diagnostic lights  
**Inputs:** L_Start_Active, L_Reset_Active, L_Stop_Active, L_E_Stop_Active, L_Auto_Mode, Process_Running, Clock_Bit  
**InOut:** Stat_System_Ready, Safety_Reset_Request, Emergency_Stop_Active  
**Outputs:** Safety_Healthy, Auto_Mode_Selected, Start_Light, Stop_Light, Reset_Light  
**Networks:** 10 networks covering safety health, latch/unlatch, auto mode, reset request, E-stop, diagnostic lights

---

### Function Block

#### FB_State_Handler [FB1] (LAD)
**Purpose:** Full PackML state machine with FIFO pallet tracking  
**Inputs:** E_Stop_OK, External_Fault, i_Load_Position, i_Start, i_Stop, i_Reset, i_Process_Running  
**InOut:** packML (UDT_Machine_Status) — contains Current_State, Previous_State, CMD_Start/Stop/Reset, STS_Running/Ready/Error, Error_ID, Current_Mode, Pipeline (FIFO)  
**Output:** CMD_Turn  

**State Constants:**
- Clearing_State = 0
- Idle_State = 1
- Starting_State = 2
- Executing_State = 3
- Paused_State = 4
- Aborted_State = 9
- E_Stop = 1
- Simulation_Stopped = 5

**Key Networks:**
- Net 1-3: Button edge detection (Start/Stop/Reset)
- Net 4: E-Stop → Aborted (highest priority)
- Net 5: Fault watchdog → Aborted
- Net 6: Reset in Aborted → Clearing
- Net 8: Clearing → Idle (FIFO pointer reset)
- Net 9: Idle + Start → Starting
- Net 10: Starting + Load_Position → Executing
- Net 11: Executing + Stop → Paused
- Net 12: Paused + Start (Auto) → Executing
- Net 13: Executing → STS_Running
- Net 14: Idle → STS_Ready
- Net 15: Scene Running check

---

### User-Defined Types

#### UDT_Machine_Status
PackML status + FIFO pipeline + mode/error tracking

#### UDT_Pallet_Data
| Member | Type | Description |
|--------|------|-------------|
| is_Tall | BOOL | Tall box detected |
| is_Short | BOOL | Short box detected |
| Measured | BOOL | Measurement complete |
| ID | INT | Pallet ID |
| Timestamp | DATE_AND_TIME | Measurement timestamp |

---

## Fault Code Reference

### CoDeSys Library
| Block | FaultID | Meaning |
|-------|---------|---------|
| FB_PID_Control | 99 | Internal fault |
| FB_Motor_Control | 1 | External fault (fbkFault) |
| FB_Motor_Control | 2 | Start timeout |
| FB_Motor_Control | 3 | Run feedback lost |
| FB_Axis_Control | 1 | Limit exceeded / external fault |
| FB_Batch_Sequence | — | Via batch.Flt.FaultID |

### TIA Library
| Block | FaultID | Meaning |
|-------|---------|---------|
| FB_State_Handler | Via packML.Error_ID | Set by watchdog/external fault |

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2026-12-22 | Initial release: CoDeSys library (18 blocks, 68 DUTs), TIA library (MyLibrary_V0) |
| — | — | — |