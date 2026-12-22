# Fault Propagation Flow — DISA Library

```mermaid
flowchart TD
    subgraph FAULT["FAULT DETECTION LAYER"]
        direction TB
        F1[FC_Safety_Logic\nE-Stop pressed] --> F2{Any Fault?}
        F3[FB_PID_Control\nSensor break] --> F2
        F4[FB_Motor_Control\nFeedback timeout] --> F2
        F5[FB_Axis_Control\nFollowing error] --> F2
        F6[FB_Batch_Sequence\nStep timeout] --> F2
        F7[FB_Coordinator\nDeviant detected] --> F2
    end

    subgraph LATCH["FAULT LATCHING (per UDT)"]
        direction TB
        L1[Flt.FaultActive := TRUE]
        L2[Flt.nFaultID := Code]
        L3[Flt.tFaultTime := NOW]
        L4[Flt.sFaultMsg := Description]
        L5[Flt.nSeverity := Level]
    end

    subgraph PROPAGATION["FAULT PROPAGATION"]
        direction TB
        P1[GVL_System.xSystemFault := TRUE]
        P2[GVL_System.xEStopActive := TRUE]
        P3[PRG_Main_Cycle\nLayer 2 Safety]
    end

    subgraph REACTION["FAULT-FIRST REACTION (each FB)"]
        direction TB
        R1[IF Flt.FaultActive THEN]
        R2[Cmd.Enable := FALSE]
        R3[Outputs := SafeState]
        R4[State := 99 (Fault)]
        R5[ELSE NormalLogic]
    end

    subgraph RECOVERY["RECOVERY"]
        direction TB
        RC1[Cmd.Reset := TRUE]
        RC2[Flt.FaultActive := FALSE]
        RC3[Flt.nFaultID := 0]
        RC4[State := 0 (Idle)]
        RC5[GVL_System.xSystemFault := FALSE]
    end

    F2 -->|YES| L1 --> L2 --> L3 --> L4 --> L5
    L1 --> P1 --> P2 --> P3
    P3 --> R1
    R1 --> R2 --> R3 --> R4
    R1 -.->|NO| R5
    RC1 --> RC2 --> RC3 --> RC4 --> RC5

    style F1 fill:#ffebee,stroke:#c62828
    style F2 fill:#ffebee,stroke:#c62828
    style L1 fill:#fff3e0,stroke:#ef6c00
    style P1 fill:#fff3e0,stroke:#ef6c00
    style R1 fill:#e3f2fd,stroke:#1565c0
    style RC1 fill:#e8f5e9,stroke:#2e7d32
```

---

## Fault ID Allocation (per library)

| Range | Module | Example Faults |
|-------|--------|----------------|
| 1000–1999 | `FC_Safety_Logic` | 1001 E-Stop, 1002 Safety Relay |
| 2000–2999 | `FB_PID_Control` | 2001 Sensor Break, 2002 Output Saturation |
| 3000–3999 | `FB_Motor_Control` | 3001 Feedback Timeout, 3002 Overload |
| 4000–4999 | `FB_Axis_Control` | 4001 Following Error, 4002 Homing Failed |
| 5000–5999 | `FB_Batch_Sequence` | 5001 Step Timeout, 5002 Recipe Invalid |
| 6000–6999 | `FB_Coordinator` | 6001 Deviant Detected, 6002 Handoff Failed |
| 7000–7999 | `FB_Mode_Manager` | 7001 Mode Transition Failed |
| 9000–9999 | System/GVL | 9001 Cycle Time Overrun, 9002 Retentive Loss |

---

## Severity Levels

| Level | Name | Reaction |
|-------|------|----------|
| 1 | **Warning** | Log only, continue |
| 2 | **Minor** | Disable function, keep running |
| 3 | **Major** | Stop sequence, hold position |
| 4 | **Critical** | E-Stop equivalent, all outputs off |
| 5 | **Catastrophic** | Immediate power removal required |