# Contributing to DISA Library

Thank you for contributing! This guide ensures consistency across the library.

---

## Design Principles (Non-Negotiable)

### 1. Schynemakers 5-Part UDT Pattern
Every control module **must** use this structure:

```st
TYPE typeModule :
STRUCT
    FCfg : typeModule_FCfg;  (* Configuration - engineering-time, rarely changes *)
    Sts  : typeModule_Sts;   (* Status - runtime, read-only for HMI *)
    Cmd  : typeModule_Cmd;   (* Command - operator/sequence writes *)
    Par  : typeModule_Par;   (* Parameter - operator tunable *)
    Flt  : typeModule_Flt;   (* Fault - fault info, always present *)
END_STRUCT
END_TYPE
```

### 2. Fault-First Execution (All FBs)
```st
IF module.Flt.FaultActive THEN
    (* Safe state: disable outputs, reset internal state *)
    module.Cmd.Enable := FALSE;
    module.Sts.Ready := FALSE;
    stat_r_state := 99;  (* Fault state *)
ELSE
    (* Normal state machine *)
    CASE stat_r_state OF ...
END_CASE;
END_IF;
```

### 3. Pure Functions (All FCs)
- **No `VAR_STAT`** — no persistent state
- **No `VAR`** — no local variables that persist
- Edge detection state passed by caller via `_Prev` inputs
- Same inputs → same outputs every call

### 4. 6-Layer Scan Cycle Compatibility
New blocks must fit into one layer without cross-layer dependencies:

| Layer | Purpose | Typical Blocks |
|-------|---------|----------------|
| L1 | Input Conditioning | FC_Input_Mapping |
| L2 | Safety | FC_Safety_Logic |
| L3 | Mode Management | FB_Mode_Manager |
| L4 | Domain Control | Your new FB here |
| L5 | Output Interlocking | FC_Output_Mapping |
| L6 | Diagnostics | Watchdog, cycle time |

### 5. Retentive Strategy
- **GVLs**: Use `VAR_GLOBAL RETAIN` for system state
- **FBs**: `VAR_STAT` persists cycle-to-cycle only; add critical state to GVL for power-cycle survival
- **Document** retentive requirements in block header

---

## Code Style

### Naming Conventions
| Element | Convention | Example |
|---------|------------|---------|
| Function Blocks | `FB_PascalCase` | `FB_PID_Control` |
| Functions | `FC_PascalCase` | `FC_Safety_Logic` |
| Programs | `PRG_PascalCase` | `PRG_Main_Cycle` |
| GVLs | `GVL_PascalCase` | `GVL_System` |
| DUTs | `typePascalCase` | `typePID`, `typeMotor` |
| DUT Parts | `typeModule_Part` | `typePID_Sts`, `typeMotor_Cmd` |
| Variables | `lowerCamelCase` | `xEStop`, `rCycleTime` |
| Constants | `UPPER_SNAKE_CASE` | `MAX_STEPS` |
| State Constants | `StateName_State` | `Idle_State`, `Running_State` |

### Variable Prefixes (Hungarian-ish)
| Prefix | Type | Example |
|--------|------|---------|
| `x` | BOOL | `xEStop`, `xStart_Rising` |
| `b` | BOOL (internal) | `bIsNormallyClosed` |
| `n` | INT/DINT | `nCurrent_Step` |
| `r` | REAL/LREAL | `rCycleTime`, `lrexPosition` |
| `t` | TIME | `tStep_DwellTime` |
| `st` | STRUCT/DUT | `stPID`, `stMotor` |
| `fb` | FB Instance | `fbFB_PID_Control` |
| `stat_` | VAR_STAT | `stat_r_integral`, `stat_b_first` |

### State Machine Pattern
```st
CASE stat_r_state OF
    0:   (* Idle / Reset *)
        IF Reset THEN ... END_IF;
        IF Execute AND Condition THEN
            stat_r_state := 10;
            stat_b_first := TRUE;
        END_IF;

    10:  (* Initialize *)
        IF stat_b_first THEN
            (* One-time init *)
            stat_b_first := FALSE;
            stat_r_state := 20;
        END_IF;

    20:  (* Normal Operation *)
        (* Main logic *)
        IF FaultCondition THEN
            stat_r_state := 99;
        END_IF;

    99:  (* Fault *)
        (* Safe state *)
        IF Reset THEN
            stat_r_state := 0;
        END_IF;

    ELSE
        stat_r_state := 99;  (* Unknown state = fault *)
END_CASE;
```

---

## Adding a New Control Module

### 1. Create DUT Parts (5 files)
```
src/coodesys/typeModule_FCfg.st
src/coodesys/typeModule_Sts.st
src/coodesys/typeModule_Cmd.st
src/coodesys/typeModule_Par.st
src/coodesys/typeModule_Flt.st
```

### 2. Create Combined DUT (1 file)
```
src/coodesys/typeModule.st
TYPE typeModule :
STRUCT
    FCfg : typeModule_FCfg;
    Sts  : typeModule_Sts;
    Cmd  : typeModule_Cmd;
    Par  : typeModule_Par;
    Flt  : typeModule_Flt;
END_STRUCT
END_TYPE
```

### 3. Create FB (1 file)
```
src/coodesys/FB_ModuleName.st
(* Fault-first, state machine, VAR_STAT for internal state *)
```

### 4. Instantiate in PRG_Main_Cycle (Layer 4)
```st
fbFB_ModuleName(
    (* inputs/outputs *)
    module := stModule);
```

### 5. Add Test Case
- Update `TEST_MINIMAL.st` to include new DUT
- Or add `codesys_sim_test` case in `Test/` folder

---

## Documentation Updates

Every PR **must** update:
- `CHANGELOG.md` — Add entry under `[Unreleased]`
- `DOCUMENTATION.md` — Add block reference if new FB/FC/DUT
- `ARCHITECTURE.md` — Update if architectural change
- `README.md` — Update badges/feature list if major

---

## Commit Message Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

| Type | Description |
|------|-------------|
| `feat` | New block, DUT, feature |
| `fix` | Bug fix |
| `docs` | Documentation only |
| `refactor` | Code restructure, no behavior change |
| `test` | Test additions |
| `chore` | Build, CI, tooling |
| `style` | Formatting, no logic change |

**Example:**
```
feat(pid): add anti-windup tracking mode

- Add Cmd.Track input for bumpless transfer
- Update typePID_Cmd and FB_PID_Control
- Add tracking logic in state 20

Closes #42
```

---

## Pull Request Process

1. **Fork** → create feature branch
2. **Develop** → follow patterns above
3. **Test** → compile in CoDeSys, run simulation
4. **Document** → update all relevant `.md` files
5. **Changelog** → add entry to `CHANGELOG.md`
6. **PR** → fill template completely
7. **Review** → maintainer reviews for pattern compliance
8. **Merge** → squash merge to `main`

---

## Questions?

Open a [Discussion](https://github.com/Ahmed-Mohsen-Abouelyazed/DISA-Library/discussions) or [Issue](https://github.com/Ahmed-Mohsen-Abouelyazed/DISA-Library/issues/new/choose).