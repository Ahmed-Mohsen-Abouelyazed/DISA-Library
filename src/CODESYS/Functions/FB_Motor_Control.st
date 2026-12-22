FUNCTION_BLOCK FB_Motor_Control
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Control_Modules';
  VERSION := '1.0.0';
  TITLE := 'Motor control - Start/Stop/Jog with feedback monitoring';
}
VAR_INPUT
    fbkRun : BOOL;
    fbkFault : BOOL;
END_VAR
VAR_IN_OUT
    motor : typeMotor;
END_VAR
VAR_STAT
    stat_r_state : INT := 0;
    stat_b_fault_latched : BOOL := FALSE;
    stat_t_start_timer : TIME := T#0ms;
    stat_b_first : BOOL := TRUE;
END_VAR

(*==============================================================================*)
(*  Fault priority                                                              *)
{******************************************************************************}
IF motor.Flt.FaultActive OR fbkFault THEN
    motor.Flt.FaultActive := TRUE;
    motor.Flt.FaultID := 1;
    motor.Cmd.Run := FALSE;
    motor.Cmd.Jog := FALSE;
    motor.Sts.Running := FALSE;
    stat_r_state := 99;
    stat_b_fault_latched := TRUE;
ELSE
    (*==============================================================================*)
    (*  State machine                                                             *)
    {******************************************************************************}
    CASE stat_r_state OF
        0: (* Idle / Reset *)
            IF motor.Cmd.Reset THEN
                motor.Flt.FaultActive := FALSE;
                motor.Flt.FaultID := 0;
                stat_b_fault_latched := FALSE;
                motor.Sts.State := 0;
                stat_r_state := 0;
                stat_b_first := TRUE;
            ELSIF motor.Cmd.Run THEN
                stat_r_state := 10;
                stat_b_first := TRUE;
            END_IF;

        10: (* Starting - wait for run feedback *)
            motor.Sts.Running := fbkRun;
            IF stat_b_first THEN
                stat_t_start_timer := T#0ms;
                stat_b_first := FALSE;
            ELSE
                stat_t_start_timer := stat_t_start_timer + T#50ms;
            END_IF;
            
            IF fbkRun THEN
                stat_r_state := 20;
                stat_b_first := TRUE;
            ELSIF stat_t_start_timer > motor.Par.StartTimeout THEN
                motor.Flt.FaultActive := TRUE;
                motor.Flt.FaultID := 2;
                stat_r_state := 99;
            END_IF;

        20: (* Running *)
            motor.Sts.Running := fbkRun;
            IF NOT fbkRun THEN
                motor.Flt.FaultActive := TRUE;
                motor.Flt.FaultID := 3;
                stat_r_state := 99;
            ELSIF NOT motor.Cmd.Run THEN
                stat_r_state := 30;
                stat_b_first := TRUE;
            END_IF;

        30: (* Stopping *)
            motor.Sts.Running := fbkRun;
            IF NOT fbkRun THEN
                stat_r_state := 0;
                stat_b_first := TRUE;
            END_IF;

        99: (* Fault *)
            motor.Sts.Running := FALSE;
            motor.Cmd.Run := FALSE;
            motor.Cmd.Jog := FALSE;

    END_CASE;

    (* Jog mode - independent of main state machine *)
    IF motor.Cmd.Jog AND NOT motor.Flt.FaultActive THEN
        motor.Sts.Jogging := TRUE;
    ELSE
        motor.Sts.Jogging := FALSE;
    END_IF;

    (* Outputs *)
    motor.Sts.State := stat_r_state;
    motor.Sts.Ready := (stat_r_state = 20) AND NOT motor.Flt.FaultActive;
END_IF;