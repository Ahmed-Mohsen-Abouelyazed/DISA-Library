# Getting Started Guide

Step-by-step setup for both libraries.

---

## Part 1: CoDeSys Library (DISA_Library)

### Prerequisites
- CoDeSys 3.5 SP22 or later
- IEC 61131-3 3rd Edition compiler
- (Optional) Factory I/O for simulation

### 1.1 Create New Project
```
File → New Project → Standard Project
Project name: DISA_Application
Location: <your workspace>
Device: CODESYS Control Win V3 (or your target PLC)
```

### 1.2 Import Source Files
**Option A: Copy .st files directly**
```
1. Copy /src/coodesys/ folder into your project directory
2. In CoDeSys: Project → Add → Existing Item → Select all .st files
3. Or: Right-click Application → Add → Folder → Create 7 folders:
   System, IO, Utilities, Data_Types, Control_FBs, Main_Programs, Test
4. Move imported objects into correct folders
```

**Option B: Project Archive (if available)**
```
File → Import → Project Archive → Select DISA_Library.projectarchive
```

### 1.3 Configure Cyclic Task
```
1. Double-click "Task Configuration"
2. Add Task: Name="MainTask", Type="Cyclic", Interval="t#50ms"
3. Assign PRG_Main_Cycle to MainTask
4. Set PRG_Main_Cycle as "Boot Application" (right-click → Set as Boot Application)
```

### 1.4 Configure Retentive Variables
```
1. Double-click each GVL (GVL_System, GVL_Sequence, GVL_IO_Mapping)
2. Verify "Retain" checkbox is enabled (should be from VAR_GLOBAL RETAIN)
3. For FB internal state (VAR_STAT): Add critical state to GVL if power-cycle survival needed
```

### 1.5 Map Physical I/O
```
1. Open GVL_IO_Mapping
2. Map variables to physical addresses:
   xEStop          → %IX0.0  (NC contact)
   xSystemReady    → %IX0.1
   xSafetyReset    → %IX0.2
   xMotorRunFeedback → %IX1.0
   xMotorFaultFeedback → %IX1.1
   lrexAxisPosition  → %IW100 (LREAL)
   lrexAxisVelocity  → %IW104 (LREAL)
   xAxisHomed      → %IX1.2
   xAxisMoving     → %IX1.3
   ... etc.

3. Outputs:
   xPhysOutput     → %QX0.0
   xBlink1Hz       → %QX0.1
   xBlink5Hz       → %QX0.2
```

### 1.6 Build & Verify
```
Build → Clean All
Build → Compile (or F11)
Expected: 0 Errors, 0 Warnings (except license warning)
```

### 1.7 Simulation (Optional)
```
1. Online → Simulation → Start
2. Online → Login
3. Debug → Write Values to test:
   - Set xSystemReady = TRUE
   - Set xEStop = FALSE
   - Set xSafetyReset = TRUE (momentary)
   - Verify xSafetyHealthy = TRUE
   - Set stMotor.Cmd.Run = TRUE
   - Verify stMotor.Sts.Running = TRUE
```

---

## Part 2: TIA Portal Library (MyLibrary_V0)

### Prerequisites
- TIA Portal V19 or later
- Siemens S7-1500 or compatible PLC
- (Optional) PLCSIM Advanced for simulation

### 2.1 Open Global Library
```
1. TIA Portal → Libraries → Global Libraries
2. Right-click "Global libraries" → "Open global library..."
3. Browse to: src/tia_portal/MyLibrary_V0/MyLibrary_V0.agls19
4. Library appears in "Global libraries" pane
```

### 2.2 Add Blocks to Project
```
Drag from Global Library → Project Library → "Master copies" or directly to PLC:
- DB_IO_Mapping [DB1]  → PLC_1 → Program blocks → System blocks
- DB_Sequence [DB2]    → PLC_1 → Program blocks → System blocks
- DB_System [DB3]      → PLC_1 → Program blocks → System blocks
- FC_Input_Mapping [FC1]  → PLC_1 → Program blocks
- FC_Output_Mapping [FC3] → PLC_1 → Program blocks
- FC_Safety_Logic [FC2]   → PLC_1 → Program blocks
- FB_State_Handler [FB1]  → PLC_1 → Program blocks
```

### 2.3 Instantiate in Cyclic OB
```
1. Open Main [OB1] (or your cyclic OB)
2. Network 1: Call FC_Input_Mapping
   - Connect physical inputs to FC inputs
   - Outputs → DB_IO_Mapping tags
3. Network 2: Call FC_Safety_Logic
   - Inputs from DB_IO_Mapping, DB_System
   - Outputs → DB_System tags
4. Network 3: Call FB_State_Handler (instance DB auto-created)
   - Inputs: E_Stop_OK, External_Fault, i_Load_Position, i_Start, i_Stop, i_Reset, i_Process_Running
   - InOut: packML → DB_Sequence (or DB_System)
   - Output: CMD_Turn
5. Network 4: Call FC_Output_Mapping
   - Inputs from DB_IO_Mapping, DB_System
   - Outputs → Physical outputs
```

### 2.4 Configure Hardware
```
1. Device Configuration → PLC_1 → DI/DO modules
2. Map physical addresses to symbolic names matching GVL/DB tags
3. E-Stop: NC contact → %I0.0 (wired so TRUE = healthy)
4. Sensors: Configure NO/NC per FC_Input_Mapping networks
```

### 2.5 Compile & Download
```
1. Compile → Software (rebuild all)
2. Expected: 0 Errors
3. Online → Download to device
4. Online → Watch table → Monitor DB_Sequence.Pipeline, DB_System
```

### 2.6 Test Sequence
```
1. Set DB_System.System_Ready = TRUE
2. Set DB_System.Emergency_Stop_Active = FALSE
3. Momentary: DB_System.Safety_Reset_Req = TRUE
4. Verify DB_System.System_Ready = TRUE
5. Set DB_System.Auto_Selected = TRUE
6. Momentary: FB_State_Handler instance → i_Start = TRUE
7. Verify state transitions: Idle(1) → Starting(2) → Executing(3)
8. Monitor DB_Sequence.Pipeline.Height_Buffer for FIFO tracking
```

---

## Part 3: Common Workflows

### 3.1 Adding a New Control Module (CoDeSys)
```
1. Create DUT in Data_Types/:
   typeNewModule_FCfg, _Sts, _Cmd, _Par, _Flt
   typeNewModule (combines 5 parts)
2. Create FB in Control_FBs/:
   FB_NewModule (follows fault-first pattern, uses typeNewModule as VAR_IN_OUT)
3. Instantiate in PRG_Main_Cycle (Layer 4)
4. Add to GVL_System if system-wide status needed
5. Write test case in Test/
```

### 3.2 Adding a New UDT (TIA)
```
1. In Global Library → Types → Add new type
2. Create UDT with Schynemakers structure
3. Add to DB_Sequence or new Global DB
4. Update FC_Input/Output_Mapping if I/O involved
```

### 3.3 Version Control
```
git init
git add .
git commit -m "Initial commit: DISA Library v1.0.0"
git remote add origin <your-github-repo>
git push -u origin main
```

### 3.4 Releasing
```
# CoDeSys: Export as .library
Tools → Library Manager → Export Library → DISA_Library_v1.0.0.library

# TIA: Library already compiled as .agls19
# Version bump: Edit MyLibrary_V0.agls19 properties → Version
```

---

## Part 4: Troubleshooting

| Issue | CoDeSys Solution | TIA Solution |
|-------|------------------|--------------|
| Compile error: "Unknown type" | Check DUT spelling, folder placement | Check UDT name in Global Library |
| State machine stuck | Verify CASE covers all states, check transition conditions | Check LAD network enable logic (EN/ENO) |
| Safety not releasing | Check xEStop wiring (NC = TRUE when healthy) | Check L_E_Stop_Active inversion |
| FIFO overflow | Increase typeFIFO.Par.Capacity | Increase Height_Buffer array size |
| Retentive data lost | Verify VAR_GLOBAL RETAIN on GVLs | Verify DB "Retentive" property |
| Blink rates wrong | Verify task cycle = 50ms, FC_Safety_Logic timers | Check Clock_Bit (%M5.5) configuration |

---

## Part 5: Next Steps

1. **Read ARCHITECTURE.md** for design rationale
2. **Read DOCUMENTATION.md** for block-by-block reference
3. **Run simulation** to verify behavior
4. **Customize** for your application (add modules, adjust parameters)
5. **Contribute** improvements via PR

---

## Support

- **Issues**: GitHub Issues tab
- **Documentation**: This repository `/docs` folder
- **Author**: Ahmed (Industrial Automation Engineer)