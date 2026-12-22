FUNCTION_BLOCK FB_Axis_Control
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Control_Modules';
  VERSION := '1.0.0';
  TITLE := 'Axis control - Positioning, homing, jog with limits';
}
VAR_INPUT
    fbkPosition : LREAL;
    fbkVelocity : LREAL;
    fbkHomed : BOOL;
    fbkMoving : BOOL;
END_VAR
VAR_IN_OUT
    axis : typeAxis;
END_VAR
VAR_STAT
    stat_r_state : INT := 0;
    stat_r_target_pos : LREAL := 0.0;
    stat_b_fault_latched : BOOL := FALSE;
    stat_b_homing_active : BOOL := FALSE;
    stat_b_first : BOOL := TRUE;
END_VAR

(*==============================================================================*)
(*  Fault priority                                                              *)
{******************************************************************************}
IF axis.Flt.FaultActive OR (axis.Par.LimitPosEn AND fbkPosition > axis.Par.LimitPos) OR (axis.Par.LimitNegEn AND fbkPosition < axis.Par.LimitNeg) THEN
    axis.Flt.FaultActive := TRUE;
    axis.Flt.FaultID := 1;
    axis.Cmd.MoveAbs := FALSE;
    axis.Cmd.MoveRel := FALSE;
    axis.Cmd.JogPos := FALSE;
    axis.Cmd.JogNeg := FALSE;
    axis.Cmd.Home := FALSE;
    stat_r_state := 99;
    stat_b_fault_latched := TRUE;
ELSE
    (*==============================================================================*)
    (*  State machine                                                             *)
    {******************************************************************************}
    CASE stat_r_state OF
        0: (* Idle / Reset *)
            IF axis.Cmd.Reset THEN
                axis.Flt.FaultActive := FALSE;
                axis.Flt.FaultID := 0;
                stat_b_fault_latched := FALSE;
                axis.Sts.State := 0;
                stat_r_state := 0;
                stat_b_first := TRUE;
            ELSIF axis.Cmd.Home THEN
                stat_r_state := 10;
                stat_b_homing_active := TRUE;
                stat_b_first := TRUE;
            ELSIF axis.Cmd.MoveAbs THEN
                stat_r_target_pos := axis.Cmd.TargetPos;
                stat_r_state := 20;
                stat_b_first := TRUE;
            ELSIF axis.Cmd.MoveRel THEN
                stat_r_target_pos := fbkPosition + axis.Cmd.TargetPos;
                stat_r_state := 20;
                stat_b_first := TRUE;
            ELSIF axis.Cmd.JogPos OR axis.Cmd.JogNeg THEN
                stat_r_state := 30;
            END_IF;

        10: (* Homing *)
            axis.Sts.Homing := stat_b_homing_active;
            IF fbkHomed THEN
                stat_b_homing_active := FALSE;
                stat_r_state := 20;
                stat_b_first := TRUE;
            END_IF;

        20: (* Positioning *)
            axis.Sts.TargetPos := stat_r_target_pos;
            axis.Sts.Moving := fbkMoving;
            axis.Sts.Position := fbkPosition;
            IF NOT fbkMoving AND ABS(fbkPosition - stat_r_target_pos) <= axis.Par.PosTolerance THEN
                stat_r_state := 40;
                stat_b_first := TRUE;
            END_IF;

        30: (* Jogging *)
            axis.Sts.Jogging := axis.Cmd.JogPos OR axis.Cmd.JogNeg;
            axis.Sts.Moving := fbkMoving;
            axis.Sts.Position := fbkPosition;
            IF NOT axis.Cmd.JogPos AND NOT axis.Cmd.JogNeg THEN
                stat_r_state := 40;
            END_IF;

        40: (* In Position / Done *)
            axis.Sts.InPosition := (ABS(fbkPosition - stat_r_target_pos) <= axis.Par.PosTolerance);
            axis.Sts.Moving := FALSE;
            IF NOT axis.Cmd.MoveAbs AND NOT axis.Cmd.MoveRel AND NOT axis.Cmd.JogPos AND NOT axis.Cmd.JogNeg THEN
                stat_r_state := 0;
            END_IF;

        99: (* Fault *)
            axis.Sts.Moving := FALSE;
            axis.Sts.Homing := FALSE;
            axis.Sts.Jogging := FALSE;

    END_CASE;

    axis.Sts.State := stat_r_state;
    axis.Sts.Ready := (stat_r_state = 40) AND NOT axis.Flt.FaultActive;
END_IF;