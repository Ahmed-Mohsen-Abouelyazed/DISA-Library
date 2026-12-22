TYPE typeSensorSignals_Par :
STRUCT
    DebounceTime    : TIME := T#10ms;
    NC_Sensors      : ARRAY[1..16] OF BOOL := [16(FALSE)];
END_STRUCT
END_TYPE