# PID Temperature Control Example

**Scenario:** Temperature control loop for injection molding barrel zone using `FB_PID_Control`

---

## Hardware

| Signal | Type | Address | Description |
|--------|------|---------|-------------|
| `rAI_Temp_Zone1` | AI | `%IW64` | Thermocouple input (0–400°C) |
| `rAO_Heater_Zone1` | AO | `%QW64` | SSR drive (0–100%) |
| `xDI_Zone1_Enable` | DI | `%IX0.0` | Operator enable |
| `xDO_Zone1_Fault` | DO | `%QX0.0` | Fault indicator |

---

## GVL_IO_Mapping Configuration

```st
(* GVL_IO_Mapping *)
VAR_GLOBAL RETAIN
    rAI_Temp : ARRAY[1..4] OF REAL;        (* Zone 1–4 *)
    rAO_Heater : ARRAY[1..4] OF REAL;
    xDI_Enable : ARRAY[1..4] OF BOOL;
    xDO_Fault : ARRAY[1..4] OF BOOL;
END_VAR
```

---

## PID Instance (PRG_Main_Cycle)

```st
(* Layer 4: Domain Control *)
fbPID_Zone1(
    rCycleTime := GVL_System.tCycleTime,
    module := stPID_Zone1
);

(* Layer 5: Output Interlocking *)
IF stPID_Zone1.Flt.FaultActive THEN
    GVL_IO_Mapping.rAO_Heater[1] := 0.0;
    GVL_IO_Mapping.xDO_Fault[1] := TRUE;
ELSE
    GVL_IO_Mapping.rAO_Heater[1] := stPID_Zone1.Sts.rOut;
    GVL_IO_Mapping.xDO_Fault[1] := FALSE;
END_IF;
```

---

## UDT Configuration (Engineering-time)

```st
(* typePID_FCfg - set once during commissioning *)
stPID_Zone1.FCfg.rKp := 2.5;
stPID_Zone1.FCfg.rKi := 0.15;
stPID_Zone1.FCfg.rKd := 0.0;
stPID_Zone1.FCfg.tSample := T#50ms;
stPID_Zone1.FCfg.bDirectActing := TRUE;
stPID_Zone1.FCfg.rOutMin := 0.0;
stPID_Zone1.FCfg.rOutMax := 100.0;
```

---

## Operator Parameters (Runtime)

```st
(* typePID_Par - tuned by operator *)
stPID_Zone1.Par.rGain := 2.5;          (* Kp *)
stPID_Zone1.Par.rIntegralTime := 120.0; (* Ti [s] *)
stPID_Zone1.Par.rDerivativeTime := 10.0; (* Td [s] *)
stPID_Zone1.Par.rDeadband := 0.5;       (* °C *)
stPID_Zone1.Par.rRateLimit := 5.0;      (* %/s *)
```

---

## HMI Interface

| HMI Element | UDT Member | Access |
|-------------|------------|--------|
| SP Setpoint | `stPID_Zone1.Cmd.rSP` | Write |
| Process Value | `stPID_Zone1.Sts.rPV` | Read |
| Output % | `stPID_Zone1.Sts.rOut` | Read |
| Error | `stPID_Zone1.Sts.rError` | Read |
| Auto/Manual | `stPID_Zone1.Cmd.xEnable` | Write |
| Fault Reset | `stPID_Zone1.Cmd.xReset` | Write |
| Fault Active | `stPID_Zone1.Flt.FaultActive` | Read |
| Fault Code | `stPID_Zone1.Flt.nFaultID` | Read |

---

## Fault Scenarios Handled

| FaultID | Condition | Reaction |
|---------|-----------|----------|
| 2001 | Sensor break (PV < -50 or > 450) | Output = 0, FaultActive |
| 2002 | Output saturated > 99% for 60s | Warning only |
| 2003 | Integral windup detected | Anti-windup active |

---

## Tuning Procedure

1. Set `Par.rIntegralTime := 0`, `Par.rDerivativeTime := 0` (P-only)
2. Increase `Par.rGain` until oscillation
3. Set `Par.rGain := 0.5 * oscillation_gain`
4. Add integral: `Par.rIntegralTime := oscillation_period / 1.2`
5. Add derivative if needed: `Par.rDerivativeTime := oscillation_period / 8`
6. Enable `Cmd.xTrack` for bumpless auto/manual transfer