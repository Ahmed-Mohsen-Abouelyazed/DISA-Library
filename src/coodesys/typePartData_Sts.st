TYPE typePartData_Sts :
STRUCT
    Measured        : BOOL := FALSE;
    is_Tall         : BOOL := FALSE;
    is_Short        : BOOL := FALSE;
    ID              : INT := 0;
    Timestamp       : DT := DT#1970-1-1-0:0:0;
    Height_mm       : REAL := 0.0;
    Weight_g        : REAL := 0.0;
    Quality         : INT := 0; (* 0=Unknown, 1=Good, 2=Scrap *)
END_STRUCT
END_TYPE