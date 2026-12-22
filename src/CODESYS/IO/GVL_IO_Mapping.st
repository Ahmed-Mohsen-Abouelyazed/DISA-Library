VAR_GLOBAL RETAIN
    xPhysInput : BOOL;
    xPhysOutput : BOOL;
    xEStop : BOOL;
    xSystemReady : BOOL;
    xSafetyReset : BOOL;
    xMotorRunFeedback : BOOL;
    xMotorFaultFeedback : BOOL;
    lrexAxisPosition : LREAL;
    lrexAxisVelocity : LREAL;
    xAxisHomed : BOOL;
    xAxisMoving : BOOL;
    nSide1_Step : INT;
    xSide1_is_Deviant : BOOL;
    nSide2_Step : INT;
    xSide2_is_Deviant : BOOL;
    xSide1_Grant : BOOL;
    xSide2_Grant : BOOL;
    xBlink1Hz : BOOL;
    xBlink5Hz : BOOL;
END_VAR