TYPE typeAxis_Par :
STRUCT
    LimitPos          : LREAL := 10000.0;
    LimitNeg          : LREAL := -10000.0;
    LimitPosEn        : BOOL := TRUE;
    LimitNegEn        : BOOL := TRUE;
    PosTolerance      : LREAL := 0.1;
    VelocityMax       : LREAL := 1000.0;
    Acceleration      : LREAL := 500.0;
    Deceleration      : LREAL := 500.0;
    Jerk              : LREAL := 1000.0;
    HomingVelocity    : LREAL := 100.0;
    HomingAccel       : LREAL := 50.0;
END_STRUCT
END_TYPE