TYPE typePID_Par :
STRUCT
    Kp : REAL := 1.0;
    Ti : REAL := 10.0;
    Td : REAL := 0.0;
    SP_High_Limit : REAL := 100.0;
    SP_Low_Limit : REAL := 0.0;
    MV_High_Limit : REAL := 100.0;
    MV_Low_Limit : REAL := -100.0;
END_STRUCT
END_TYPE