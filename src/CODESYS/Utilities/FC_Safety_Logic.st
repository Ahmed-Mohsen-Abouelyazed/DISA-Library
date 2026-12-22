FUNCTION FC_Safety_Logic : BOOL
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Safety';
  VERSION := '1.0.0';
  TITLE := 'Safety master - E-stop, system-ready, blink lights';
}
VAR_INPUT
    xEStop : BOOL;
    xSystemReady : BOOL;
    xSafetyReset : BOOL;
END_VAR
VAR_OUTPUT
    xBlink1Hz : BOOL;
    xBlink5Hz : BOOL;
END_VAR
VAR_STAT
    stat_b_EStop_Latched : BOOL := FALSE;
    stat_b_SystemReady_Edge : BOOL := FALSE;
    stat_b_SystemReady_Prev : BOOL := FALSE;
    stat_r_BlinkTimer1Hz : TIME := T#0ms;
    stat_r_BlinkTimer5Hz : TIME := T#0ms;
    stat_b_Blink1Hz : BOOL := FALSE;
    stat_b_Blink5Hz : BOOL := FALSE;
END_VAR

(*==============================================================================*)
(*  E-stop latch                                                                *)
{******************************************************************************}
IF xEStop AND NOT stat_b_EStop_Latched THEN
    stat_b_EStop_Latched := TRUE;
END_IF;

IF xSafetyReset AND stat_b_EStop_Latched THEN
    stat_b_EStop_Latched := FALSE;
END_IF;

(*==============================================================================*)
(*  System-ready edge detection                                                 *)
{******************************************************************************}
IF xSystemReady AND NOT stat_b_SystemReady_Prev THEN
    stat_b_SystemReady_Edge := TRUE;
ELSE
    stat_b_SystemReady_Edge := FALSE;
END_IF;
stat_b_SystemReady_Prev := xSystemReady;

(*==============================================================================*)
(*  Blink lights (1 Hz and 5 Hz) - SEPARATE TIMERS FIXED *)
{******************************************************************************}
(* 1 Hz: toggle every 500ms *)
stat_r_BlinkTimer1Hz := stat_r_BlinkTimer1Hz + T#10ms;
IF stat_r_BlinkTimer1Hz >= T#500ms THEN
    stat_b_Blink1Hz := NOT stat_b_Blink1Hz;
    stat_r_BlinkTimer1Hz := T#0ms;
END_IF;

(* 5 Hz: toggle every 100ms - INDEPENDENT TIMER *)
stat_r_BlinkTimer5Hz := stat_r_BlinkTimer5Hz + T#10ms;
IF stat_r_BlinkTimer5Hz >= T#100ms THEN
    stat_b_Blink5Hz := NOT stat_b_Blink5Hz;
    stat_r_BlinkTimer5Hz := T#0ms;
END_IF;

(*==============================================================================*)
(*  Safety healthy output                                                       *)
{******************************************************************************}
FC_Safety_Logic := NOT stat_b_EStop_Latched AND xSystemReady;

xBlink1Hz := stat_b_Blink1Hz;
xBlink5Hz := stat_b_Blink5Hz;