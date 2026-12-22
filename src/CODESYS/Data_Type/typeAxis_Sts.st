TYPE typeAxis_Sts :
STRUCT
    Homing : BOOL := FALSE;
    Homed : BOOL := FALSE;
    Moving : BOOL := FALSE;
    Jogging : BOOL := FALSE;
    InPosition : BOOL := FALSE;
    Ready : BOOL := FALSE;
    State : INT := 0;
    Position : LREAL := 0.0;
    TargetPos : LREAL := 0.0;
END_STRUCT
END_TYPE