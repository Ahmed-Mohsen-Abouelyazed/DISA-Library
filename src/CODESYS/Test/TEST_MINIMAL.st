PROGRAM TEST_MINIMAL
{
  AUTHOR := 'DISA Library';
  FAMILY := 'Test';
  VERSION := '1.0.0';
  TITLE := 'Minimal compile test - verifies all DUTs resolve';
}
VAR
    (* Test instantiation of all Schynemakers 5-part DUTs *)
    test_PID      : typePID;
    test_Motor    : typeMotor;
    test_Axis     : typeAxis;
    test_Batch    : typeBatch;
    test_Side     : typeSide;
    test_SideData : typeSideData;
    test_SeqMeta  : typeSequenceMeta;
    test_MachSts  : typeMachineStatus;
    test_PartData : typePartData;
    test_Sensors  : typeSensorSignals;
    test_Actuators: typeActuatorCommands;
    test_PIDLoop  : typePIDLoop;
    test_FIFO     : typeFIFO;
END_VAR

(*==============================================================================*)
(*  Compile-time verification: if this compiles, all DUTs are valid             *)
{******************************************************************************}
(* No runtime logic - this program exists only to force DUT compilation       *)
(* Instantiate in a test task or add to PRG_Main_Cycle for verification       *)