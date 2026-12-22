TYPE typeActuatorCommands_Flt :
STRUCT
    FaultActive       : BOOL := FALSE;
    FaultID           : INT := 0;
    FaultTime         : DT := DT#1970-1-1-0:0:0;
    FaultOutput       : ARRAY[1..16] OF BOOL := [16(FALSE)];
    FaultOverload     : ARRAY[1..16] OF BOOL := [16(FALSE)];
END_STRUCT
END_TYPE