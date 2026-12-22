FUNCTION FC_Output_Mapping : BOOL
{
  AUTHOR := 'DISA Library';
  FAMILY := 'IO';
  VERSION := '1.0.0';
  TITLE := 'Output safety masking - PURE FUNCTION';
}
VAR_INPUT
    xCmdOutput : BOOL;
    xSafetyHealthy : BOOL;
END_VAR

(*==============================================================================*)
(*  Logical -> Physical under safety mask - PURE FUNCTION *)
{******************************************************************************}
IF xSafetyHealthy THEN
    FC_Output_Mapping := xCmdOutput;
ELSE
    FC_Output_Mapping := FALSE;
END_IF;