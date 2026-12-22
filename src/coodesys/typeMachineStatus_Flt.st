TYPE typeMachineStatus_Flt :
STRUCT
    FaultActive       : BOOL := FALSE;
    FaultID           : INT := 0;
    FaultTime         : DT := DT#1970-1-1-0:0:0;
    FaultSafety       : BOOL := FALSE;
    FaultEmergency    : BOOL := FALSE;
    FaultWatchdog     : BOOL := FALSE;
    FaultComm         : BOOL := FALSE;
END_STRUCT
END_TYPE