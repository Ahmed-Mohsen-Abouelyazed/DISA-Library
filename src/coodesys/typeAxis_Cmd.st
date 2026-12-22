TYPE typeAxis_Cmd :
STRUCT
    Home        : BOOL := FALSE;
    MoveAbs     : BOOL := FALSE;
    MoveRel     : BOOL := FALSE;
    JogPos      : BOOL := FALSE;
    JogNeg      : BOOL := FALSE;
    Reset       : BOOL := FALSE;
    TargetPos   : LREAL := 0.0;
END_STRUCT
END_TYPE