# DISA Library — Industrial Automation Control Libraries

> **DISA** = **D**eterministic **I**ndustrial **S**ystems **A**rchitecture

Two complementary IEC 61131-3 control libraries for industrial automation:

| Library | Platform | Language | Scope |
|---------|----------|----------|-------|
| **DISA Library (CoDeSys)** | CoDeSys 3.5 SP22+ | Structured Text (ST) | Reusable component toolkit (PID, Motor, Axis, Batch, Coordinator, Mode Manager) |
| **MyLibrary_V0 (TIA Portal)** | Siemens TIA Portal V19+ | LAD / SCL | Application-specific sorting machine (PackML state machine, FIFO pallet tracking) |

---

## Quick Start

### CoDeSys Library (`src/coodesys/`)
```bash
# 1. Open CoDeSys 3.5 SP22+
# 2. File → New Project → Standard Project
# 3. File → Import → Project Archive... (or copy .st files to your project)
# 4. Organize into folders: System, IO, Utilities, Data_Types, Control_FBs, Main_Programs, Test
# 5. Set PRG_Main_Cycle as boot application (50ms cyclic task)
# 6. Build → Compile (should be 0 errors)
```

### TIA Portal Library (`src/tia_portal/MyLibrary_V0/`)
```bash
# 1. Open TIA Portal V19+
# 2. Libraries → Global Libraries → "Open global library" → Select MyLibrary_V0.agls19
# 3. Drag & drop blocks into your project:
#    - DB_IO_Mapping, DB_Sequence, DB_System (Global DBs)
#    - FC_Input_Mapping, FC_Output_Mapping, FC_Safety_Logic (FCs)
#    - FB_State_Handler (FB - PackML state machine)
# 4. Instantiate FB_State_Handler in your cyclic OB
# 5. Map physical I/O to DB_IO_Mapping tags
# 6. Compile → Download to PLC
```

---

## Repository Structure

```
DISA-Library/
├── README.md                    # This file
├── ARCHITECTURE.md              # Technical architecture & design decisions
├── GETTING_STARTED.md           # Step-by-step setup for both platforms
├── DOCUMENTATION.md             # Detailed block & type documentation
├── CHANGELOG.md                 # Version history
├── LICENSE                      # MIT License
├── .gitignore
├── src/
│   ├── coodesys/                # CoDeSys 3.5 library (source .st files)
│   │   ├── System/              # GVL_System, GVL_Sequence
│   │   ├── IO/                  # GVL_IO_Mapping, FC_Input/Output_Mapping
│   │   ├── Utilities/           # FC_Safety_Logic, FC_FIFO_Push/Pop
│   │   ├── Data_Types/          # 68+ DUTs (Schynemakers FCfg/Sts/Cmd/Par/Flt)
│   │   ├── Control_FBs/         # FB_PID_Control, FB_Motor_Control, FB_Axis_Control,
│   │   │                         FB_Batch_Sequence, FB_Coordinator, FB_Mode_Manager
│   │   ├── Main_Programs/       # PLC_PRG, PRG_Main_Cycle (6-layer scan)
│   │   └── Test/                # TEST_MINIMAL
│   └── tia_portal/
│       └── MyLibrary_V0/        # Siemens TIA Portal V19 library
│           ├── MyLibrary_V0.agls19        # Compiled global library
│           ├── MyLibrary_DISA-V0.pdf      # Full documentation (739 pages)
│           └── BK/              # Source folders (PEData.plf, PEData.idx)
└── docs/
    ├── diagrams/                # Architecture diagrams (TikZ/PlantUML)
    └── examples/                # Usage examples
```

---

## Design Principles (Both Libraries)

| Principle | Implementation |
|-----------|----------------|
| **Schynemakers 5-Part UDT** | Every module: `FCfg` (config), `Sts` (status), `Cmd` (command), `Par` (parameter), `Flt` (fault) |
| **Deterministic Scan** | CoDeSys: 6-layer (L1 Input → L2 Safety → L3 Mode → L4 Control → L5 Output → L6 Diag) |
| **Fault-First Design** | Every FB checks `Flt.FaultActive` first; safe state on fault |
| **Pure Functions** | FCs are stateless; edge detection passed by caller |
| **ISA-88 / PackML** | State machines follow ISA-88 procedural model; TIA uses PackML 8-state |
| **Retentive State** | Critical data in `VAR_GLOBAL RETAIN` (GVL/DB) survives power cycle |

---

## CoDeSys Library — Key Components

| Block | Type | Purpose |
|-------|------|---------|
| `PRG_Main_Cycle` | Program | 6-layer deterministic scan cycle entry point |
| `FB_PID_Control` | FB | Parallel PID with anti-windup, auto-tune ready |
| `FB_Motor_Control` | FB | Start/Stop/Jog with feedback monitoring & timeout |
| `FB_Axis_Control` | FB | Positioning, homing, jog, software limits |
| `FB_Batch_Sequence` | FB | ISA-88 batch state machine (10 states) |
| `FB_Coordinator` | FB | Dual-side arbitration with deviant detection |
| `FB_Mode_Manager` | FB | Auto/Manual mode gating, step counter |
| `FC_Safety_Logic` | FC | E-stop latch, system ready, 1Hz/5Hz blink |
| `FC_FIFO_Push/Pop` | FC | Circular buffer for part tracking |

---

## TIA Library — Key Components

| Block | Type | Purpose |
|-------|------|---------|
| `DB_IO_Mapping` | Global DB | Physical → Logical I/O (NO/NC normalization) |
| `DB_Sequence` | Global DB | PackML state + FIFO pallet buffer (10 slots) |
| `DB_System` | Global DB | System status, box counter, safety flags |
| `FC_Input_Mapping` | FC (LAD) | NC sensor inversion, logical signal conditioning |
| `FC_Output_Mapping` | FC (LAD) | Safety interlocked outputs, counter to HMI |
| `FC_Safety_Logic` | FC (LAD) | E-stop latch/unlatch, auto mode, diagnostic lights |
| `FB_State_Handler` | FB (LAD) | Full PackML state machine (8 states + transitions) |

---

## Requirements

| Platform | Version | Notes |
|----------|---------|-------|
| CoDeSys | 3.5 SP22+ | IEC 61131-3 3rd Ed; OOP features used |
| TIA Portal | V19+ | LAD/SCL; Global Library format (.agls19) |
| PLC Hardware | Any IEC 61131-3 | Tested on Siemens S7-1500, CoDeSys SoftPLC |

---

## License

MIT License — see [LICENSE](LICENSE)

---

## Author

**Ahmed** — Industrial Automation Engineer  
AUTO-PLC (deterministic PLC codegen) + Triconex HMI  
Expertise: Siemens TIA, CoDeSys, IEC 61131-3/61511/ISA-88/ISA-18.2

---

## Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/new-block`)
3. Follow Schynemakers UDT pattern for new types
4. Add test cases in `Test/` folder
5. Submit PR with compile log (0 errors required)