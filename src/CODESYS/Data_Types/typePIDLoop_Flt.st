TYPE typePIDLoop_Flt :
STRUCT
    FaultActive   : ARRAY[1..4] OF BOOL := [4(FALSE)];
    FaultID       : ARRAY[1..4] OF INT := [4(0)];
    FaultTime     : ARRAY[1..4] OF DT := [4(DT#1970-1-1-0:0:0)];
END_STRUCT
END_TYPE