# Changelog

All notable changes to the DISA Library project.

---

## [1.0.0] — 2026-12-22

### Added
- **CoDeSys Library (src/coodesys/)**
  - 6 Function Blocks: FB_PID_Control, FB_Motor_Control, FB_Axis_Control, FB_Batch_Sequence, FB_Coordinator, FB_Mode_Manager
  - 5 Functions: FC_Safety_Logic, FC_Input_Mapping, FC_Output_Mapping, FC_FIFO_Push, FC_FIFO_Pop
  - 2 Programs: PLC_PRG, PRG_Main_Cycle (6-layer scan cycle)
  - 3 Global Variable Lists: GVL_System, GVL_Sequence, GVL_IO_Mapping (all RETAIN)
  - 68+ Data Types following Schynemakers 5-part UDT pattern (FCfg/Sts/Cmd/Par/Flt)
  - Folder organization: System, IO, Utilities, Data_Types, Control_FBs, Main_Programs, Test

- **TIA Portal Library (src/tia_portal/MyLibrary_V0/)**
  - Global Library: MyLibrary_V0.agls19 (TIA V19)
  - 3 Global DBs: DB_IO_Mapping, DB_Sequence, DB_System
  - 3 FCs: FC_Input_Mapping, FC_Output_Mapping, FC_Safety_Logic (LAD)
  - 1 FB: FB_State_Handler (PackML state machine, LAD)
  - 2 UDTs: UDT_Machine_Status, UDT_Pallet_Data
  - Full PDF documentation: MyLibrary_DISA-V0.pdf (739 pages)

### Fixed
- FC_Safety_Logic: Separate timers for 1Hz (500ms) and 5Hz (100ms) blink
- FC_Input_Mapping: Made pure function (removed VAR_STAT, added xPhysInput_Prev input)
- FC_Output_Mapping: Made pure function (removed VAR_STAT)
- FB_PID_Control: Added rCycleTime input (was hardcoded 0.1s)
- PRG_Main_Cycle: Added edge detection previous-state variables for pure FC calls

### Design Decisions
- Schynemakers 5-part UDT pattern for all control modules
- Fault-first execution in all FBs
- 6-layer deterministic scan cycle (L1-L6)
- Pure functions for I/O mapping (stateless, testable)
- Retentive GVLs for system/sequence/IO state

---

## [Unreleased]

### Planned
- CoDeSys: FB_ControlModuleBase (abstract base class for inheritance)
- CoDeSys: I_ControlModule interface for dependency inversion
- CoDeSys: codesys_sim_test cases for all FBs
- CoDeSys: Complete remaining ~50 DUTs (typeAxis, typeBatch, typeSide, etc.)
- CoDeSys: .library export package
- TIA: Port PID/Motor/Axis blocks to SCL for reusability
- Both: OPC UA server configuration
- Both: GitHub Actions CI for compile verification