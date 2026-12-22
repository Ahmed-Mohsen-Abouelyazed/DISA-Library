TYPE typeSensorSignals_Sts :
STRUCT
    High_Sensor         : BOOL := FALSE;
    Low_Sensor          : BOOL := FALSE;
    Pallet_Sensor       : BOOL := FALSE;
    Loaded              : BOOL := FALSE;
    At_Left_Entry       : BOOL := FALSE;
    At_Left_Exit        : BOOL := FALSE;
    At_Right_Entry      : BOOL := FALSE;
    At_Right_Exit       : BOOL := FALSE;
    Start_PBtn          : BOOL := FALSE;
    Reset_PBtn          : BOOL := FALSE;
    Stop_PBtn           : BOOL := FALSE;
    E_Stop_Btn          : BOOL := FALSE;
    Auto_Selector       : BOOL := FALSE;
    Scene_Running       : BOOL := FALSE;
    MotorRunFeedback    : BOOL := FALSE;
    MotorFaultFeedback  : BOOL := FALSE;
    AxisHomed           : BOOL := FALSE;
    AxisMoving          : BOOL := FALSE;
END_STRUCT
END_TYPE