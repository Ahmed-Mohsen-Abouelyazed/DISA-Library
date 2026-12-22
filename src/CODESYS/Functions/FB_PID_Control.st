FUNCTION_BLOCK FB_PID_Control
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Control_Modules';
  VERSION := '1.0.0';
  TITLE := 'PID Control - Parallel form with anti-windup';
}
VAR_INPUT
    Execute : BOOL;
    Reset : BOOL;
    rCycleTime : REAL;
END_VAR
VAR_OUTPUT
    Done : BOOL;
    Busy : BOOL;
    Error : BOOL;
    FaultID : INT;
END_VAR
VAR_IN_OUT
    pid : typePID;
END_VAR
VAR_STAT
    stat_r_state : INT := 0;
    stat_r_error : REAL := 0.0;
    stat_r_integral : REAL := 0.0;
    stat_r_prevPV : REAL := 0.0;
    stat_r_output : REAL := 0.0;
    stat_r_minMV : REAL := -100.0;
    stat_r_maxMV : REAL := 100.0;
    stat_b_first : BOOL := TRUE;
END_VAR

(*==============================================================================*)
(*  Fault priority                                                              *)
{******************************************************************************}
IF pid.Flt.FaultActive THEN
    Done := FALSE;
    Busy := FALSE;
    Error := TRUE;
    FaultID := pid.Flt.FaultID;
    pid.Sts.InAuto := FALSE;
    pid.Sts.State := 0;
    stat_r_state := 0;
    stat_b_first := TRUE;
ELSE
    (*==============================================================================*)
    (*  State machine                                                             *)
    {******************************************************************************}
    CASE stat_r_state OF
        0: (* Idle / Reset *)
            IF Reset THEN
                stat_r_state := 0;
                stat_r_integral := 0.0;
                stat_r_prevPV := 0.0;
                stat_b_first := TRUE;
                pid.Sts.State := 0;
                pid.Sts.InAuto := FALSE;
                Done := TRUE;
                Busy := FALSE;
            ELSIF Execute AND pid.Cmd.Auto THEN
                stat_r_state := 10;
                stat_b_first := TRUE;
                Done := FALSE;
                Busy := TRUE;
            END_IF;

        10: (* Initialize *)
            IF stat_b_first THEN
                stat_r_integral := 0.0;
                stat_r_prevPV := 0.0;
                stat_b_first := FALSE;
                stat_r_state := 20;
            END_IF;

        20: (* Compute PID *)
            stat_r_error := pid.Par.SP - pid.Sts.PV;

            stat_r_output := pid.Par.Kp * stat_r_error;

            IF pid.Par.Ti > 0.0 THEN
                stat_r_integral := stat_r_integral + stat_r_error * rCycleTime / pid.Par.Ti;
                IF stat_r_integral > stat_r_maxMV THEN stat_r_integral := stat_r_maxMV; END_IF;
                IF stat_r_integral < stat_r_minMV THEN stat_r_integral := stat_r_minMV; END_IF;
                stat_r_output := stat_r_output + stat_r_integral;
            END_IF;

            IF pid.Par.Td > 0.0 THEN
                stat_r_output := stat_r_output + pid.Par.Td * (stat_r_prevPV - pid.Sts.PV) / rCycleTime;
            END_IF;

            IF stat_r_output > stat_r_maxMV THEN stat_r_output := stat_r_maxMV; END_IF;
            IF stat_r_output < stat_r_minMV THEN stat_r_output := stat_r_minMV; END_IF;

            pid.Sts.MV := stat_r_output;
            pid.Sts.Output := stat_r_output;
            pid.Sts.Error := stat_r_error;
            stat_r_prevPV := pid.Sts.PV;
            pid.Sts.State := 20;
            Done := FALSE;
            Busy := TRUE;

        99: (* Fault *)
            pid.Flt.FaultActive := TRUE;
            pid.Flt.FaultID := 99;
            Done := FALSE;
            Busy := FALSE;
            Error := TRUE;
    END_CASE;

    (*==============================================================================*)
    (*  Outputs                                                                   *)
    {******************************************************************************}
END_IF;