TYPE typeFIFO_FCfg :
STRUCT
    Enabled       : BOOL := TRUE;
    Capacity      : INT := 100;
    DataType      : INT := 0; (* 0=BOOL, 1=INT, 2=REAL, 3=UDINT *)
END_STRUCT
END_TYPE