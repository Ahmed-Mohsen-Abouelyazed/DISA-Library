TYPE typePIDLoop_Sts :
STRUCT
    Active      : ARRAY[1..4] OF BOOL := [4(FALSE)];
    PV          : ARRAY[1..4] OF REAL := [4(0.0)];
    SP          : ARRAY[1..4] OF REAL := [4(0.0)];
    MV          : ARRAY[1..4] OF REAL := [4(0.0)];
    Error       : ARRAY[1..4] OF REAL := [4(0.0)];
    InAuto      : ARRAY[1..4] OF BOOL := [4(FALSE)];
    Fault       : ARRAY[1..4] OF BOOL := [4(FALSE)];
END_STRUCT
END_TYPE