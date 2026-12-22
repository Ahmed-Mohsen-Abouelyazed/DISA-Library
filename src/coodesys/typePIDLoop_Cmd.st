TYPE typePIDLoop_Cmd :
STRUCT
    Auto        : ARRAY[1..4] OF BOOL := [4(FALSE)];
    Reset       : ARRAY[1..4] OF BOOL := [4(FALSE)];
    Track       : ARRAY[1..4] OF BOOL := [4(FALSE)];
END_STRUCT
END_TYPE