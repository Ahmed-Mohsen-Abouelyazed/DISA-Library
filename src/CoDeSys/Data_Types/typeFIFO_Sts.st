TYPE typeFIFO_Sts :
STRUCT
    Head        : INT := 0;
    Tail        : INT := 0;
    Count       : INT := 0;
    Overflow    : BOOL := FALSE;
    Underflow   : BOOL := FALSE;
END_STRUCT
END_TYPE