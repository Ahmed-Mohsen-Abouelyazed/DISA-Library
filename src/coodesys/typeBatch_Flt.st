TYPE typeBatch_Flt :
STRUCT
    FaultActive       : BOOL := FALSE;
    FaultID           : INT := 0;
    FaultTime         : DT := DT#1970-1-1-0:0:0;
    FaultStepTimeout  : BOOL := FALSE;
    FaultEquipment    : BOOL := FALSE;
    FaultFIFOOverflow : BOOL := FALSE;
END_STRUCT
END_TYPE