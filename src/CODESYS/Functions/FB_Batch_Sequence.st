FUNCTION_BLOCK FB_Batch_Sequence
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Control_Modules';
  VERSION := '1.0.0';
  TITLE := 'Batch sequence - ISA-88 / PackML state machine';
}
VAR_INPUT
    fbkEquipmentStopped : BOOL;
END_VAR
VAR_IN_OUT
    batch : typeBatch;
END_VAR
VAR_STAT
    stat_r_state : INT := 0;
    stat_r_step : INT := 0;
    stat_t_dwell_timer : TIME := T#0ms;
    stat_b_transition : BOOL := FALSE;
    stat_b_first : BOOL := TRUE;
END_VAR

(*==============================================================================*)
(*  Fault priority                                                              *)
{******************************************************************************}
IF batch.Flt.FaultActive THEN
    batch.Flt.FaultActive := TRUE;
    batch.Sts.State := 99;
    batch.Sts.Fault := TRUE;
    stat_r_state := 99;
    batch.Cmd.Start := FALSE;
    batch.Cmd.Stop := FALSE;
    batch.Cmd.Hold := FALSE;
    batch.Cmd.Abort := FALSE;
ELSE
    (*==============================================================================*)
    (*  ISA-88 / PackML State Machine                                             *)
    (*  States: 0=Idle, 1=Running, 2=Holding, 3=Held, 4=Stopping,                *)
    (*          5=Stopped, 6=Aborting, 7=Aborted, 8=Complete, 9=Restart, 10=Reset *)
    {******************************************************************************}
    CASE stat_r_state OF
        0: (* Idle *)
            batch.Sts.State := 0;
            batch.Sts.Running := FALSE;
            batch.Sts.Held := FALSE;
            batch.Sts.Complete := FALSE;
            IF batch.Cmd.Reset THEN
                stat_r_state := 10;
                stat_b_first := TRUE;
            ELSIF batch.Cmd.Start THEN
                stat_r_state := 1;
                stat_r_step := 0;
                batch.Sts.CurrentStep := 0;
                batch.Sts.Running := TRUE;
                stat_b_first := TRUE;
            END_IF;

        1: (* Running *)
            batch.Sts.State := 1;
            batch.Sts.Running := TRUE;
            
            (* Step execution logic *)
            IF stat_b_first THEN
                stat_t_dwell_timer := T#0ms;
                stat_b_first := FALSE;
            ELSE
                stat_t_dwell_timer := stat_t_dwell_timer + T#50ms;
            END_IF;

            (* Check for hold command *)
            IF batch.Cmd.Hold THEN
                stat_r_state := 2;
                stat_b_first := TRUE;
            (* Check for stop command *)
            ELSIF batch.Cmd.Stop THEN
                stat_r_state := 4;
                stat_b_first := TRUE;
            (* Check for abort command *)
            ELSIF batch.Cmd.Abort THEN
                stat_r_state := 6;
                stat_b_first := TRUE;
            (* Normal step progression *)
            ELSIF stat_t_dwell_timer >= batch.Par.StepDwellTime THEN
                stat_r_step := stat_r_step + 1;
                batch.Sts.CurrentStep := stat_r_step;
                stat_t_dwell_timer := T#0ms;
                stat_b_transition := TRUE;
                
                (* Check if sequence complete *)
                IF stat_r_step >= batch.Par.TotalSteps THEN
                    stat_r_state := 8;
                    stat_b_first := TRUE;
                END_IF;
            END_IF;

        2: (* Holding *)
            batch.Sts.State := 2;
            batch.Sts.Running := FALSE;
            IF batch.Cmd.Abort THEN
                stat_r_state := 6;
                stat_b_first := TRUE;
            ELSIF fbkEquipmentStopped THEN
                stat_r_state := 3;
                stat_b_first := TRUE;
            END_IF;

        3: (* Held *)
            batch.Sts.State := 3;
            batch.Sts.Held := TRUE;
            IF batch.Cmd.Restart THEN
                stat_r_state := 9;
                stat_b_first := TRUE;
            ELSIF batch.Cmd.Abort THEN
                stat_r_state := 6;
                stat_b_first := TRUE;
            END_IF;

        4: (* Stopping *)
            batch.Sts.State := 4;
            batch.Sts.Running := FALSE;
            IF fbkEquipmentStopped THEN
                stat_r_state := 5;
                stat_b_first := TRUE;
            ELSIF batch.Cmd.Abort THEN
                stat_r_state := 6;
                stat_b_first := TRUE;
            END_IF;

        5: (* Stopped *)
            batch.Sts.State := 5;
            batch.Sts.Running := FALSE;
            IF batch.Cmd.Reset THEN
                stat_r_state := 10;
                stat_b_first := TRUE;
            ELSIF batch.Cmd.Start THEN
                stat_r_state := 1;
                stat_r_step := 0;
                batch.Sts.CurrentStep := 0;
                batch.Sts.Running := TRUE;
                stat_b_first := TRUE;
            END_IF;

        6: (* Aborting *)
            batch.Sts.State := 6;
            batch.Sts.Running := FALSE;
            IF fbkEquipmentStopped THEN
                stat_r_state := 7;
                stat_b_first := TRUE;
            END_IF;

        7: (* Aborted *)
            batch.Sts.State := 7;
            batch.Sts.Fault := TRUE;
            IF batch.Cmd.Reset THEN
                stat_r_state := 10;
                stat_b_first := TRUE;
            END_IF;

        8: (* Complete *)
            batch.Sts.State := 8;
            batch.Sts.Complete := TRUE;
            batch.Sts.Running := FALSE;
            IF batch.Cmd.Reset THEN
                stat_r_state := 10;
                stat_b_first := TRUE;
            END_IF;

        9: (* Restart *)
            batch.Sts.State := 9;
            IF batch.Cmd.Start THEN
                stat_r_state := 1;
                stat_r_step := 0;
                batch.Sts.CurrentStep := 0;
                batch.Sts.Running := TRUE;
                stat_b_first := TRUE;
            END_IF;

        10: (* Reset *)
            batch.Sts.State := 10;
            batch.Sts.Complete := FALSE;
            batch.Sts.Held := FALSE;
            batch.Sts.Fault := FALSE;
            batch.Sts.CurrentStep := 0;
            stat_r_step := 0;
            IF NOT batch.Cmd.Reset THEN
                stat_r_state := 0;
                stat_b_first := TRUE;
            END_IF;

        99: (* Fault *)
            batch.Sts.State := 99;
            batch.Sts.Fault := TRUE;
            IF batch.Cmd.Reset THEN
                batch.Flt.FaultActive := FALSE;
                batch.Flt.FaultID := 0;
                stat_r_state := 10;
                stat_b_first := TRUE;
            END_IF;
    END_CASE;
END_IF;