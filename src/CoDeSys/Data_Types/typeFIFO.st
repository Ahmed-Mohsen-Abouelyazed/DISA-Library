TYPE typeFIFO :
STRUCT
    FCfg : typeFIFO_FCfg;
    Sts  : typeFIFO_Sts;
    Cmd  : typeFIFO_Cmd;
    Par  : typeFIFO_Par;
    Flt  : typeFIFO_Flt;
    Data : ARRAY[0..99] OF BOOL; (* Generic BOOL buffer; adapt DataType per FCfg *)
END_STRUCT
END_TYPE