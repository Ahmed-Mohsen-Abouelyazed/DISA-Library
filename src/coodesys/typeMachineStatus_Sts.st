TYPE typeMachineStatus_Sts :
STRUCT
    State           : INT := 0; (* 0=Off, 1=Idle, 2=Starting, 3=Running, 4=Stopping, 5=Fault *)
    Mode            : INT := 0; (* 0=Off, 1=Manual, 2=Auto, 3=Maintenance *)
    SafetyHealthy   : BOOL := FALSE;
    EmergencyStop   : BOOL := FALSE;
    FaultActive     : BOOL := FALSE;
    FaultID         : INT := 0;
    TotalParts      : UDINT := 0;
    GoodParts       : UDINT := 0;
    ScrapParts      : UDINT := 0;
    Uptime          : TIME := T#0ms;
    CycleTime       : TIME := T#0ms;
END_STRUCT
END_TYPE