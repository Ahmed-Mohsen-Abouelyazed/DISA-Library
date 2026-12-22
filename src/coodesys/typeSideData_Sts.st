TYPE typeSideData_Sts :
STRUCT
    Auto_Mode     : BOOL := FALSE;
    Manual_Mode   : BOOL := FALSE;
    Fault         : BOOL := FALSE;
    Step          : INT := 0;
    PartCount     : UDINT := 0;
END_STRUCT
END_TYPE