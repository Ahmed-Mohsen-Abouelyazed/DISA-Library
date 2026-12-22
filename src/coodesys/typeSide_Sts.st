TYPE typeSide_Sts :
STRUCT
    State       : INT := 0; (* 0=Off, 1=Idle, 2=Running, 3=Fault *)
    Active      : BOOL := FALSE;
    Fault       : BOOL := FALSE;
    Deviation   : BOOL := FALSE;
    StepCount   : INT := 0;
END_STRUCT
END_TYPE