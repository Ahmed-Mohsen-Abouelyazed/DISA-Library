TYPE typeMachineStatus_Cmd :
STRUCT
    PowerOn         : BOOL := FALSE;
    PowerOff        : BOOL := FALSE;
    Start           : BOOL := FALSE;
    Stop            : BOOL := FALSE;
    Reset           : BOOL := FALSE;
    ModeAuto        : BOOL := FALSE;
    ModeManual      : BOOL := FALSE;
    ModeMaintenance : BOOL := FALSE;
END_STRUCT
END_TYPE