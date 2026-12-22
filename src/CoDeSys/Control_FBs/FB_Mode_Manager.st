FUNCTION_BLOCK FB_Mode_Manager
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Control_Modules';
  VERSION := '1.0.0';
  TITLE := 'Equipment module mode gating - Auto/Manual with step arbitration';
}
VAR_INPUT
    System_Ready : BOOL;
    Safety_Healthy : BOOL;
END_VAR
VAR_IN_OUT
    Side_1 : typeSide;
    Side_2 : typeSide;
    Side_1_Data : typeSideData;
    Side_2_Data : typeSideData;
    Sequence_Meta_Data : typeSequenceMeta;
END_VAR
VAR_OUTPUT
    System_Executing : BOOL;
END_VAR
VAR_STAT
    stat_b_System_Ready_Prev : BOOL := FALSE;
    stat_b_System_Ready_Edge : BOOL := FALSE;
    stat_n_Mode_State : INT := 0;
    stat_b_Auto_Mode : BOOL := FALSE;
    stat_b_Manual_Mode : BOOL := FALSE;
    stat_r_Step_Counter : INT := 0;
    stat_b_S1_Active : BOOL := FALSE;
    stat_b_S2_Active : BOOL := FALSE;
END_VAR

(*==============================================================================*)
(*  System-ready edge detection                                                 *)
{******************************************************************************}
IF System_Ready AND NOT stat_b_System_Ready_Prev THEN
    stat_b_System_Ready_Edge := TRUE;
ELSE
    stat_b_System_Ready_Edge := FALSE;
END_IF;
stat_b_System_Ready_Prev := System_Ready;

(*==============================================================================*)
(*  Mode state machine: 0=Off, 1=Manual, 2=Auto                                *)
{******************************************************************************}
CASE stat_n_Mode_State OF
    0: (* Off *)
        stat_b_Auto_Mode := FALSE;
        stat_b_Manual_Mode := FALSE;
        System_Executing := FALSE;
        IF Safety_Healthy AND System_Ready THEN
            IF stat_b_System_Ready_Edge THEN
                stat_n_Mode_State := 1;
            END_IF;
        END_IF;

    1: (* Manual *)
        stat_b_Manual_Mode := TRUE;
        stat_b_Auto_Mode := FALSE;
        System_Executing := FALSE;
        (* Manual mode: HMI/operator controls individual sides *)
        IF Side_1_Data.Cmd.Enable AND NOT Side_1_Data.Sts.Fault THEN
            stat_b_S1_Active := TRUE;
        END_IF;
        IF Side_2_Data.Cmd.Enable AND NOT Side_2_Data.Sts.Fault THEN
            stat_b_S2_Active := TRUE;
        END_IF;
        
        IF Side_1_Data.Cmd.Auto_Request THEN
            stat_n_Mode_State := 2;
        END_IF;

    2: (* Auto *)
        stat_b_Auto_Mode := TRUE;
        stat_b_Manual_Mode := FALSE;
        System_Executing := TRUE;
        (* Auto mode: sequence controller manages steps *)
        
        (* Step counter logic *)
        IF stat_b_System_Ready_Edge THEN
            stat_r_Step_Counter := stat_r_Step_Counter + 1;
        END_IF;
        
        (* Wrap step counter *)
        IF stat_r_Step_Counter > Sequence_Meta_Data.Par.Max_Steps THEN
            stat_r_Step_Counter := 0;
        END_IF;
        
        IF Side_1_Data.Cmd.Manual_Request THEN
            stat_n_Mode_State := 1;
        END_IF;

    ELSE
        stat_n_Mode_State := 0;
END_CASE;

(*==============================================================================*)
(*  Output mode status to side data *)
{******************************************************************************}
Side_1_Data.Sts.Auto_Mode := stat_b_Auto_Mode;
Side_1_Data.Sts.Manual_Mode := stat_b_Manual_Mode;
Side_2_Data.Sts.Auto_Mode := stat_b_Auto_Mode;
Side_2_Data.Sts.Manual_Mode := stat_b_Manual_Mode;