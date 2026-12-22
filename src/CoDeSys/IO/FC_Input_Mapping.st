FUNCTION FC_Input_Mapping : BOOL
{
  AUTHOR := 'DISA Library';
  FAMILY := 'IO';
  VERSION := '1.0.0';
  TITLE := 'Input NO/NC normalization with edge detection - PURE FUNCTION';
}
VAR_INPUT
    xPhysInput : BOOL;
    bIsNormallyClosed : BOOL;
    xPhysInput_Prev : BOOL;
END_VAR
VAR_OUTPUT
    xRising : BOOL;
    xFalling : BOOL;
END_VAR

(*==============================================================================*)
(*  NO/NC normalization: active-low contact -> active-high logic                 *)
{******************************************************************************}
IF bIsNormallyClosed THEN
    FC_Input_Mapping := NOT xPhysInput;
ELSE
    FC_Input_Mapping := xPhysInput;
END_IF;

(*==============================================================================*)
(*  Edge detection - PURE FUNCTION, NO STATIC STATE *)
{******************************************************************************}
xRising  := FC_Input_Mapping AND NOT xPhysInput_Prev;
xFalling := NOT FC_Input_Mapping AND xPhysInput_Prev;