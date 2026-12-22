# Motor Conveyor Control Example

**Scenario:** Conveyor motor with feedback monitoring using `FB_Motor_Control`

---

## Hardware

| Signal | Type | Address | Description |
|--------|------|---------|-------------|
| `xDO_Conv_Motor` | DO | `%QX0.0` | Motor contactor |
| `xDI_Conv_Feedback` | DI | `%IX0.1` | Motor running feedback (aux contact) |
| `xDI_Conv_Overload` | DI | `%IX0.2` | Thermal overload (NC) |
| `xDI_Conv_EStop` | DI | `%IX0.3` | Local E-stop (NC) |
| `xDO_Conv_Fault` | DO | `%QX0.1` | Fault indicator |

---

## GVL_IO_Mapping

```st
VAR_GLOBAL RETAIN
    xDO_Conv_Motor : BOOL;
    xDI_Conv_Feedback : BOOL;
    xDI_Conv_Overload : BOOL;      (* NC: TRUE = OK *)
    xDI_Conv_EStop : BOOL;         (* NC: TRUE = OK *)
    xDO_Conv_Fault : BOOL;
END_VAR
```

---

## FC_Input_Mapping (Layer 1)

```st
(* Normalize NC signals to positive logic *)
GVL_System.xConv_Feedback_OK := GVL_IO_Mapping.xDI_Conv_Feedback;
GVL_System.xConv_Overload_OK := GVL_IO_Mapping.xDI_Conv_Overload;  (* TRUE = no overload *)
GVL_System.xConv_EStop_OK := GVL_IO_Mapping.xDI_Conv_EStop;        (* TRUE = not pressed *)
```

---

## Motor Instance (Layer 4)

```st
fbMotor_Conv(
    rCycleTime := GVL_System.tCycleTime,
    module := stMotor_Conv
);
```

---

## FC_Output_Mapping (Layer 5)

```st
(* Safety interlocked output *)
IF stMotor_Conv.Flt.FaultActive OR NOT GVL_System.xConv_EStop_OK THEN
    GVL_IO_Mapping.xDO_Conv_Motor := FALSE;
    GVL_IO_Mapping.xDO_Conv_Fault := TRUE;
ELSE
    GVL_IO_Mapping.xDO_Conv_Motor := stMotor_Conv.Sts.xRunning;
    GVL_IO_Mapping.xDO_Conv_Fault := FALSE;
END_IF;
```

---

## UDT Configuration

```st
(* typeMotor_FCfg *)
stMotor_Conv.FCfg.tFeedbackTimeout := T#2s;      (* Max time to reach running *)
stMotor_Conv.FCfg.tStopTimeout := T#3s;          (* Max time to stop *)
stMotor_Conv.FCfg.bFeedbackRequired := TRUE;     (* Require feedback *)
stMotor_Conv.FCfg.bOverloadRequired := TRUE;     (* Monitor overload *)
stMotor_Conv.FCfg.bJogEnabled := TRUE;           (* Allow jog *)

(* typeMotor_Par - typically not tuned *)
stMotor_Conv.Par.nRetryCount := 3;               (* Auto-restart attempts *)
stMotor_Conv.Par.tRetryDelay := T#10s;
```

---

## HMI Interface

| HMI Element | UDT Member | Access |
|-------------|------------|--------|
| Start | `stMotor_Conv.Cmd.xStart` | Write |
| Stop | `stMotor_Conv.Cmd.xStop` | Write |
| Jog | `stMotor_Conv.Cmd.xJog` | Write |
| Reset | `stMotor_Conv.Cmd.xReset` | Write |
| Running | `stMotor_Conv.Sts.xRunning` | Read |
| Ready | `stMotor_Conv.Sts.xReady` | Read |
| Feedback OK | `stMotor_Conv.Sts.xFeedbackOK` | Read |
| Fault Active | `stMotor_Conv.Flt.FaultActive` | Read |
| Fault Code | `stMotor_Conv.Flt.nFaultID` | Read |

---

## Fault Scenarios

| FaultID | Condition | Reaction |
|---------|-----------|----------|
| 3001 | Feedback timeout on start | Stop, FaultActive |
| 3002 | Feedback lost while running | Stop, FaultActive |
| 3003 | Overload triggered | Stop, FaultActive |
| 3004 | Stop timeout | FaultActive |
| 3005 | E-Stop pressed | Immediate stop |

---

## State Machine (Internal)

```
0: Idle/Reset
  → xStart & Ready → 10
10: Starting
  → Feedback OK → 20
  → Timeout → 99 (Fault 3001)
20: Running
  → xStop → 30
  → Feedback lost → 99 (Fault 3002)
  → Overload → 99 (Fault 3003)
30: Stopping
  → Feedback OFF → 0
  → Timeout → 99 (Fault 3004)
99: Fault
  → xReset & Safe → 0
```

---

## Auto-Restart Logic (Optional)

```st
(* In PRG_Main_Cycle, after fbMotor_Conv *)
IF stMotor_Conv.Flt.FaultActive AND 
   stMotor_Conv.Flt.nFaultID IN [3001, 3002] AND
   stMotor_Conv.Par.nRetryCount > 0 THEN
    (* Delayed restart *)
    stMotor_Conv.Cmd.xReset := TRUE;
    stMotor_Conv.Par.nRetryCount := stMotor_Conv.Par.nRetryCount - 1;
END_IF;
```