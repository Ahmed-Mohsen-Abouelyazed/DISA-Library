TYPE typePIDLoop_Par :
STRUCT
    Kp            : ARRAY[1..4] OF REAL := [4(1.0)];
    Ti            : ARRAY[1..4] OF REAL := [4(10.0)];
    Td            : ARRAY[1..4] OF REAL := [4(0.0)];
    SP_High_Limit : ARRAY[1..4] OF REAL := [4(100.0)];
    SP_Low_Limit  : ARRAY[1..4] OF REAL := [4(0.0)];
    MV_High_Limit : ARRAY[1..4] OF REAL := [4(100.0)];
    MV_Low_Limit  : ARRAY[1..4] OF REAL := [4(-100.0)];
END_STRUCT
END_TYPE