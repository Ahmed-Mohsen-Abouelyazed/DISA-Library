TYPE typeActuatorCommands_Sts :
STRUCT
    Conveyor_Entry    : BOOL := FALSE;
    Load_Rollers      : BOOL := FALSE;
    Unload_Rollers    : BOOL := FALSE;
    Transfer_Left     : BOOL := FALSE;
    Transfer_Right    : BOOL := FALSE;
    Conveyor_Left     : BOOL := FALSE;
    Conveyor_Right    : BOOL := FALSE;
    Start_Light       : BOOL := FALSE;
    Reset_Light       : BOOL := FALSE;
    Stop_Light        : BOOL := FALSE;
    Counter_Out       : INT := 0;
    Spare1            : BOOL := FALSE;
    Spare2            : BOOL := FALSE;
    Spare3            : BOOL := FALSE;
    Spare4            : BOOL := FALSE;
    Spare5            : BOOL := FALSE;
    Spare6            : BOOL := FALSE;
END_STRUCT
END_TYPE