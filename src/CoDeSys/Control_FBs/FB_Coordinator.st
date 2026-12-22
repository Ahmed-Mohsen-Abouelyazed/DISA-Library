FUNCTION_BLOCK FB_Coordinator
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Control_Modules';
  VERSION := '1.0.0';
  TITLE := 'Dual-side coordination with deviant detection and grant arbitration';
}
VAR_INPUT
    S1_Step : INT;
    S1_is_Deviant : BOOL;
    S2_Step : INT;
    S2_is_Deviant : BOOL;
END_VAR
VAR_OUTPUT
    S1_Grant : BOOL;
    S2_Grant : BOOL;
END_VAR
VAR_STAT
    stat_b_S1_Has_Grant : BOOL := FALSE;
    stat_b_S2_Has_Grant : BOOL := FALSE;
    stat_r_Arbitration_State : INT := 0;
END_VAR

(*==============================================================================*)
(*  Deviant detection and grant arbitration                                     *)
{******************************************************************************}
(* Side 1 deviant detection *)
IF S1_is_Deviant THEN
    stat_b_S1_Has_Grant := FALSE;
END_IF;

(* Side 2 deviant detection *)
IF S2_is_Deviant THEN
    stat_b_S2_Has_Grant := FALSE;
END_IF;

(*==============================================================================*)
(*  Grant arbitration - priority to lower step number (earlier in sequence)     *)
{******************************************************************************}
CASE stat_r_Arbitration_State OF
    0: (* Idle - evaluate grants *)
        IF S1_Step > 0 AND S1_Step < 100 AND NOT S1_is_Deviant THEN
            IF NOT stat_b_S2_Has_Grant OR (S1_Step < S2_Step) THEN
                stat_b_S1_Has_Grant := TRUE;
                stat_r_Arbitration_State := 1;
            END_IF;
        END_IF;

        IF S2_Step > 0 AND S2_Step < 100 AND NOT S2_is_Deviant THEN
            IF NOT stat_b_S1_Has_Grant OR (S2_Step < S1_Step) THEN
                stat_b_S2_Has_Grant := TRUE;
                stat_r_Arbitration_State := 2;
            END_IF;
        END_IF;

    1: (* Side 1 has grant *)
        S1_Grant := TRUE;
        S2_Grant := FALSE;
        IF S1_is_Deviant OR S1_Step >= 100 THEN
            stat_b_S1_Has_Grant := FALSE;
            stat_r_Arbitration_State := 0;
        END_IF;

    2: (* Side 2 has grant *)
        S1_Grant := FALSE;
        S2_Grant := TRUE;
        IF S2_is_Deviant OR S2_Step >= 100 THEN
            stat_b_S2_Has_Grant := FALSE;
            stat_r_Arbitration_State := 0;
        END_IF;

    ELSE
        stat_r_Arbitration_State := 0;
END_CASE;

(* Default outputs when no grant *)
IF NOT stat_b_S1_Has_Grant AND NOT stat_b_S2_Has_Grant THEN
    S1_Grant := FALSE;
    S2_Grant := FALSE;
END_IF;