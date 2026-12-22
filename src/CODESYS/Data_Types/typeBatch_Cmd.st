TYPE typeBatch_Cmd :
STRUCT
    Start   : BOOL := FALSE;
    Stop    : BOOL := FALSE;
    Hold    : BOOL := FALSE;
    Abort   : BOOL := FALSE;
    Restart : BOOL := FALSE;
    Reset   : BOOL := FALSE;
END_STRUCT
END_TYPE