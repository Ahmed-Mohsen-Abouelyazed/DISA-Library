PROGRAM PRG_Main_Cycle
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Program_OB';
  VERSION := '1.0.0';
  TITLE := 'Deterministic 6-layer scan cycle entry point';
}
VAR
    (* Layer 3: Mode Management *)
    fbFB_Mode_Manager : FB_Mode_Manager;

    (* Layer 4: Control Modules *)
    fbFB_PID_Control : FB_PID_Control;
    fbFB_Batch_Sequence : FB_Batch_Sequence;
    fbFB_Motor_Control : FB_Motor_Control;
    fbFB_Axis_Control : FB_Axis_Control;
    fbFB_Coordinator : FB_Coordinator;

    (* Layer 2: Safety *)
    xSafetyHealthy : BOOL;
    xBlink1Hz : BOOL;
    xBlink5Hz : BOOL;
    xEStop : BOOL;
    xSystemReady : BOOL;
    xSafetyReset : BOOL;

    (* Layer 3/4: Mode & Control data *)
    xSystemExecuting : BOOL;
    xPID_Execute : BOOL;
    xPID_Reset : BOOL;
    xEquipmentStopped : BOOL;
    xMotorRunFeedback : BOOL;
    xMotorFaultFeedback : BOOL;
    lrexAxisPosition : LREAL;
    lrexAxisVelocity : LREAL;
    xAxisHomed : BOOL;
    xAxisMoving : BOOL;
    nSide1_Step : INT;
    xSide1_is_Deviant : BOOL;
    nSide2_Step : INT;
    xSide2_is_Deviant : BOOL;
    xSide1_Grant : BOOL;
    xSide2_Grant : BOOL;

    (* Edge detection state - moved from FCs to caller for pure functions *)
    xEStop_Prev : BOOL := FALSE;
    xStart_Prev : BOOL := FALSE;
    xStop_Prev : BOOL := FALSE;
    xReset_Prev : BOOL := FALSE;
    xHold_Prev : BOOL := FALSE;
    xModeAuto_Prev : BOOL := FALSE;
    xPartPresent_Prev : BOOL := FALSE;
    xMotorFdbk_Prev : BOOL := FALSE;
    xAxisFdbk_Prev : BOOL := FALSE;
    xAxisHome_Prev : BOOL := FALSE;
    xAxisLimitPos_Prev : BOOL := FALSE;
    xAxisLimitNeg_Prev : BOOL := FALSE;
    xSafetyReset_Prev : BOOL := FALSE;
    xSafetyOK_Prev : BOOL := FALSE;
    xSafetyInterlock_Prev : BOOL := FALSE;

    (* Local data *)
    xCycleComplete : BOOL;
    stSide_1 : typeSide;
    stSide_2 : typeSide;
    stSide1_Data : typeSideData;
    stSide2_Data : typeSideData;
    stSequenceMeta : typeSequenceMeta;
    stPID : typePID;
    stBatch : typeBatch;
    stMotor : typeMotor;
    stAxis : typeAxis;
END_VAR

(*==============================================================================*)
(*  DISA Library - Main Program Cycle                                           *)
(*  Deterministic 6-layer scan cycle                                            *)
{******************************************************************************}

(*-----------------------------------------------------------------------------*)
(*  L1: Input Conditioning                                                     *)
(*  Phys -> Log signal conditioning, edge detection                             *)
{******************************************************************************}
(* Example: xLogInput := FC_Input_Mapping(                                     *)
(*     xPhysInput := %IX0.0,                                                   *)
(*     bIsNormallyClosed := FALSE,                                             *)
(*     xPhysInput_Prev := xEStop_Prev,                                         *)
(*     xRising => xEStop_Rising,                                               *)
(*     xFalling => xEStop_Falling);                                            *)
(* Update previous state for next cycle: xEStop_Prev := %IX0.0;                *)

(*-----------------------------------------------------------------------------*)
(*  L2: Safety                                                                 *)
(*  Safety > Auto > Manual > HMI priority                                      *)
{******************************************************************************}
xSafetyHealthy := FC_Safety_Logic(
    xEStop := xEStop,
    xSystemReady := xSystemReady,
    xSafetyReset := xSafetyReset,
    xBlink1Hz => xBlink1Hz,
    xBlink5Hz => xBlink5Hz);

(*-----------------------------------------------------------------------------*)
(*  L3: Mode Management                                                        *)
(*  Equipment module mode gating                                               *)
{******************************************************************************}
fbFB_Mode_Manager(
    System_Ready := xSystemReady,
    Safety_Healthy := xSafetyHealthy,
    Side_1 := stSide_1,
    Side_2 := stSide_2,
    Side_1_Data := stSide1_Data,
    Side_2_Data := stSide2_Data,
    Sequence_Meta_Data := stSequenceMeta,
    System_Executing => xSystemExecuting);

(*-----------------------------------------------------------------------------*)
(*  L4: Domain Control (gated by module enable)                                *)
{******************************************************************************}
fbFB_PID_Control(
    Execute := xPID_Execute,
    Reset := xPID_Reset,
    rCycleTime := 0.05,
    pid := stPID);

fbFB_Batch_Sequence(
    fbkEquipmentStopped := xEquipmentStopped,
    batch := stBatch);

fbFB_Motor_Control(
    fbkRun := xMotorRunFeedback,
    fbkFault := xMotorFaultFeedback,
    motor := stMotor);

fbFB_Axis_Control(
    fbkPosition := lrexAxisPosition,
    fbkVelocity := lrexAxisVelocity,
    fbkHomed := xAxisHomed,
    fbkMoving := xAxisMoving,
    axis := stAxis);

fbFB_Coordinator(
    S1_Step := nSide1_Step,
    S1_is_Deviant := xSide1_is_Deviant,
    S2_Step := nSide2_Step,
    S2_is_Deviant := xSide2_is_Deviant,
    S1_Grant => xSide1_Grant,
    S2_Grant => xSide2_Grant);

(*-----------------------------------------------------------------------------*)
(*  L5: Output Interlocking                                                    *)
(*  Log -> Phys with safety masks                                               *)
{******************************************************************************}
(* Example: xPhysOutput := FC_Output_Mapping(                                  *)
(*     xCmdOutput := xCmdOutput,                                               *)
(*     xSafetyHealthy := xSafetyHealthy);                                      *)

(*-----------------------------------------------------------------------------*)
(*  L6: Diagnostics                                                            *)
(*  Fault latching, ack, watchdog, cycle time                                  *)
{******************************************************************************}
xCycleComplete := TRUE;