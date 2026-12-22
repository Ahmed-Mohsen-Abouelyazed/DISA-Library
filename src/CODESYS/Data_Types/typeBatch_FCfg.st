TYPE typeBatch_FCfg :
STRUCT
    Enabled       : BOOL := TRUE;
    Mode          : INT := 0; (* 0=Single, 1=Continuous *)
    HasFIFO       : BOOL := FALSE;
END_STRUCT
END_TYPE