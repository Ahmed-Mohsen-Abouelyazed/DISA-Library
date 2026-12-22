TYPE typeBatch_Par :
STRUCT
    TotalSteps      : INT := 10;
    StepDwellTime   : TIME := T#5000ms;
    PartTarget      : UDINT := 0;
END_STRUCT
END_TYPE