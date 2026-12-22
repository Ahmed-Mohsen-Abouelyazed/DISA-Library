TYPE typeMotor_Sts :
STRUCT
    Running : BOOL := FALSE;
    Jogging : BOOL := FALSE;
    Ready : BOOL := FALSE;
    State : INT := 0;
END_STRUCT
END_TYPE