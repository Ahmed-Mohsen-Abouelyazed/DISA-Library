# DISA Library

**Deterministic Industrial Software Architecture** — A universal PLC programming library for TIA Portal and CoDeSys, compliant with IEC 61131-3, ISA-88, OMAC PackML, OOP, and SOLID principles. Designed for scalable, modular, reliable industrial software solutions.

[![CI](https://github.com/Ahmed-Mohsen-Abouelyazed/DISA-Library/actions/workflows/ci.yml/badge.svg)](https://github.com/Ahmed-Mohsen-Abouelyazed/DISA-Library/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform: CoDeSys 3.5+](https://img.shields.io/badge/CoDeSys-3.5%2B-blue.svg)](https://www.codesys.com/)
[![Platform: TIA Portal V19+](https://img.shields.io/badge/TIA%20Portal-V19%2B-blue.svg)](https://new.siemens.com/global/en/products/automation/systems/industrial/plc/tia-portal.html)
[![Standard: IEC 61131-3](https://img.shields.io/badge/IEC%2061131--3-ST%2FLAD%2FSCL-green.svg)](https://www.iec.ch/)
[![Standard: ISA-88](https://img.shields.io/badge/ISA--88-PackML-orange.svg)](https://www.isa.org/)
[![Standard: OMAC PackML](https://img.shields.io/badge/OMAC-PackML-orange.svg)](https://www.omac.org/)

---

## Overview

Two complementary IEC 61131-3 control libraries:

| Library | Platform | Language | Scope |
|---------|----------|----------|-------|
| **DISA Library (CoDeSys)** | CoDeSys 3.5 SP22+ | Structured Text (ST) | Reusable component toolkit: PID, Motor, Axis, Batch, Coordinator, Mode Manager |
| **MyLibrary_V0 (TIA Portal)** | Siemens TIA Portal V19+ | LAD / SCL | Application-specific sorting machine: PackML state machine, FIFO pallet tracking |

---

## Architecture

### 6-Layer Deterministic Scan Cycle (CoDeSys)

```mermaid
flowchart TB
    subgraph SCAN["Scan Cycle (50 ms cyclic)"]
        direction TB
        L1["L1: Input Conditioning\nFC_Input_Mapping\nGVL_IO_Mapping"]
        L2["L2: Safety\nFC_Safety_Logic\nE-Stop, System Ready"]
        L3["L3: Mode Management\nFB_Mode_Manager\nAuto/Manual Gating"]
        L4["L4: Domain Control\nFB_PID_Control\nFB_Motor_Control\nFB_Axis_Control\nFB_Batch_Sequence\nFB_Coordinator"]
        L5["L5: Output Interlocking\nFC_Output_Mapping"]
        L6["L6: Diagnostics\nCycle Time, Watchdog\nHeartbeat 1Hz/5Hz"]
    end

    L1 --> L2 --> L3 --> L4 --> L5 --> L6
    L6 -.->|RETENTIVE| L1

    style L1 fill:#e3f2fd,stroke:#1565c0
    style L2 fill:#ffebee,stroke:#c62828
    style L3 fill:#fff3e0,stroke:#ef6c00
    style L4 fill:#e8f5e9,stroke:#2e7d32
    style L5 fill:#f3e5f5,stroke:#6a1b9a
    style L6 fill:#eceff1,stroke:#37474f
```

### Schynemakers 5-Part UDT Pattern

```mermaid
classDiagram
    class typeModule {
        +typeModule_FCfg FCfg
        +typeModule_Sts Sts
        +typeModule_Cmd Cmd
        +typeModule_Par Par
        +typeModule_Flt Flt
    }
    class typeModule_FCfg {
        +Configuration parameters
        +Engineering-time only
        +Rarely changes at runtime
    }
    class typeModule_Sts {
        +Runtime status
        +Read-only for HMI
        +Current state, mode, alarms
    }
    class typeModule_Cmd {
        +Operator/sequence commands
        +Execute, Reset, Enable
        +Write-only from supervisor
    }
    class typeModule_Par {
        +Operator-tunable parameters
        +Gains, timeouts, limits
        +Persisted across cycles
    }
    class typeModule_Flt {
        +Fault information
        +FaultActive, FaultCode
        +Timestamp, severity
    }

    typeModule *-- typeModule_FCfg
    typeModule *-- typeModule_Sts
    typeModule *-- typeModule_Cmd
    typeModule *-- typeModule_Par
    typeModule *-- typeModule_Flt
```

### TIA Portal PackML State Machine

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Starting : StartCmd
    Starting --> Execute : AllConditionsMet
    Execute --> Stopping : StopCmd
    Execute --> Holding : HoldCmd
    Holding --> Execute : UnholdCmd
    Holding --> Stopping : StopCmd
    Stopping --> Idle : SequenceDone
    Execute --> Aborting : AbortCmd
    Aborting --> Aborted : AbortComplete
    Aborted --> Idle : ResetCmd
    Holding --> Aborting : AbortCmd
    Stopping --> Aborting : AbortCmd
    
    note right of Execute : Production running\nFIFO tracking active
    note right of Holding : Paused\nState retained
    note right of Aborted : Fault latched\nManual reset required
```

---

## Quick Start

### CoDeSys Library (`src/coodesys/`)

1. Open CoDeSys 3.5 SP22+
2. File → New Project → Standard Project
3. File → Import → Project Archive (or copy `.st` files)
4. Organize into folders: `System`, `IO`, `Utilities`, `Data_Types`, `Control_FBs`, `Main_Programs`, `Test`
5. Set `PRG_Main_Cycle` as boot application (50 ms cyclic task)
6. Build → Compile (0 errors expected)

### TIA Portal Library (`src/tia_portal/MyLibrary_V0/`)

1. Open TIA Portal V19+
2. Libraries → Global Libraries → "Open global library" → Select `MyLibrary_V0.agls19`
3. Drag blocks into project:
   - **Global DBs**: `DB_IO_Mapping`, `DB_Sequence`, `DB_System`
   - **FCs (LAD)**: `FC_Input_Mapping`, `FC_Output_Mapping`, `FC_Safety_Logic`
   - **FB (LAD)**: `FB_State_Handler` (PackML state machine)
4. Instantiate `FB_State_Handler` in cyclic OB
5. Map physical I/O to `DB_IO_Mapping` tags
6. Compile → Download to PLC

---

## Repository Structure

```
DISA-Library/
├── README.md                      # This file
├── ARCHITECTURE.md                # Technical architecture & design decisions
├── GETTING_STARTED.md             # Step-by-step setup for both platforms
├── DOCUMENTATION.md               # Detailed block & type documentation
├── CHANGELOG.md                   # Version history
├── CONTRIBUTING.md                # Contribution guide & coding standards
├── SECURITY.md                    # Security policy
├── LICENSE                        # MIT License
├── .gitignore
├── .pre-commit-config.yaml        # Pre-commit hooks
├── .github/
│   ├── workflows/ci.yml           # GitHub Actions CI
│   ├── ISSUE_TEMPLATE/            # Bug report & feature request templates
│   ├── PULL_REQUEST_TEMPLATE/     # PR template with compliance checklist
│   ├── CODEOWNERS                 # Code ownership rules
│   └── dependabot.yml             # Dependency updates
├── .vscode/
│   ├── settings.json              # VS Code workspace settings
│   └── extensions.json            # Recommended extensions
├── src/
│   ├── coodesys/                  # CoDeSys 3.5 library (source .st files)
│   │   ├── System/                # GVL_System, GVL_Sequence
│   │   ├── IO/                    # GVL_IO_Mapping, FC_Input/Output_Mapping
│   │   ├── Utilities/             # FC_Safety_Logic, FC_FIFO_Push/Pop
│   │   ├── Data_Types/            # 68+ DUTs (Schynemakers FCfg/Sts/Cmd/Par/Flt)
│   │   ├── Control_FBs/           # FB_PID_Control, FB_Motor_Control, FB_Axis_Control,
│   │   │                           FB_Batch_Sequence, FB_Coordinator, FB_Mode_Manager
│   │   ├── Main_Programs/         # PLC_PRG, PRG_Main_Cycle (6-layer scan)
│   │   └── Test/                  # TEST_MINIMAL
│   └── tia_portal/
│       └── MyLibrary_V0/          # Siemens TIA Portal V19 library
│           ├── MyLibrary_V0.agls19       # Compiled global library
│           ├── MyLibrary_DISA-V0.pdf     # Full documentation (739 pages)
│           └── BK/                       # Source folders (PEData.plf, PEData.idx)
└── docs/
    ├── diagrams/                  # Architecture diagrams (Mermaid/TikZ)
    └── examples/                  # Usage examples
```

---

## Design Principles

| Principle | Implementation |
|-----------|----------------|
| **Schynemakers 5-Part UDT** | Every module: `FCfg` (config), `Sts` (status), `Cmd` (command), `Par` (parameter), `Flt` (fault) |
| **Deterministic Scan** | CoDeSys: 6-layer (L1 Input → L2 Safety → L3 Mode → L4 Control → L5 Output → L6 Diag) |
| **Fault-First Design** | Every FB checks `Flt.FaultActive` first; safe state on fault |
| **Pure Functions** | FCs are stateless; edge detection passed by caller |
| **ISA-88 / PackML** | State machines follow ISA-88 procedural model; TIA uses PackML 8-state |
| **Retentive State** | Critical data in `VAR_GLOBAL RETAIN` (GVL/DB) survives power cycle |
| **OOP / SOLID** | Encapsulation via FB/DUT, interface segregation, dependency inversion via GVLs |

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

## TIA Portal Library — Key Components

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

**Ahmed Mohsen Abouelyazed** — Industrial Automation Engineer  
AUTO-PLC (deterministic PLC codegen) + Triconex HMI  
Expertise: Siemens TIA, CoDeSys, IEC 61131-3/61511/ISA-88/ISA-18.2  
[GitHub](https://github.com/Ahmed-Mohsen-Abouelyazed) · [LinkedIn](https://www.linkedin.com/in/ahmed-mohsen-abouelyazed/)

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for coding standards, design patterns, and PR process.

**Quick checklist for PRs:**

- [ ] Compiles in CoDeSys 3.5 SP22+ (0 errors, 0 warnings)
- [ ] Schynemakers 5-part UDT pattern followed
- [ ] Fault-first execution in FBs
- [ ] Pure functions for FCs
- [ ] TEST_MINIMAL updated
- [ ] Documentation updated
- [ ] CHANGELOG.md entry added

---

## Documentation

| Document | Description |
|----------|-------------|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Technical architecture, design decisions, patterns |
| [GETTING_STARTED.md](GETTING_STARTED.md) | Step-by-step setup for CoDeSys & TIA Portal |
| [DOCUMENTATION.md](DOCUMENTATION.md) | Complete block & type reference |
| [CHANGELOG.md](CHANGELOG.md) | Version history |

---

## Issues & Support

- **Bug Reports**: [Bug Report Template](.github/ISSUE_TEMPLATE/bug_report.yml)
- **Feature Requests**: [Feature Request Template](.github/ISSUE_TEMPLATE/feature_request.yml)
- **Discussions**: [GitHub Discussions](https://github.com/Ahmed-Mohsen-Abouelyazed/DISA-Library/discussions)
- **Security**: [SECURITY.md](SECURITY.md)

---

*Deterministic industrial automation — built to last.*