TYPE typeBatch_Sts :
STRUCT
    State           : INT := 0; (* 0=Idle, 1=Running, 2=Holding, 3=Held, 4=Stopping, 5=Stopped, 6=Aborting, 7=Aborted, 8=Complete, 9=Restart, 10=Reset *)
    Running         : BOOL := FALSE;
    Held            : BOOL := FALSE;
    Complete        : BOOL := FALSE;
    Fault           : BOOL := FALSE;
    CurrentStep     : INT := 0;
    TotalSteps      : INT := 0;
    StepElapsedTime : TIME := T#0ms;
    PartCount       : UDINT := 0;
END_STRUCT
END_TYPE