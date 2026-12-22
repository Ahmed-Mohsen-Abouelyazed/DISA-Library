# Factory I/O Scenes & Reference PLC Software Plan

## Overview

Build a comprehensive reference implementation using **DISA Library components exclusively** across multiple Factory I/O scenes, demonstrating scalable templates for different process types.

---

## Scene 1: XYZ Pick & Place (Single Machine)

### Process Flow
```
Raw Parts → Feeder → Robot Pick → Inspection → Place → Output Conveyor
                    │
                    └─→ Reject Bin (if fail)
```

### DISA Components Used
| Component | Instance | Purpose |
|-----------|----------|---------|
| `FB_Motor_Control` | Feeder, Output Conv | Conveyor motors |
| `FB_Axis_Control` | Robot X/Y/Z | 3-axis positioning |
| `FB_PID_Control` | Gripper force | Force control loop |
| `FB_Batch_Sequence` | Main sequence | 8-state machine |
| `FB_Mode_Manager` | Auto/Manual | Mode gating |
| `FC_Safety_Logic` | E-stop, light curtain | Safety |

### I/O Mapping (GVL_IO_Mapping)
```st
VAR_GLOBAL RETAIN
    (* Robot *)
    rAI_Robot_X_Pos : REAL;
    rAI_Robot_Y_Pos : REAL;
    rAI_Robot_Z_Pos : REAL;
    rAO_Robot_X_Cmd : REAL;
    rAO_Robot_Y_Cmd : REAL;
    rAO_Robot_Z_Cmd : REAL;
    rAI_Gripper_Force : REAL;
    rAO_Gripper_Cmd : REAL;
    
    (* Conveyors *)
    xDO_Feeder_Motor : BOOL;
    xDI_Feeder_FB : BOOL;
    xDO_Output_Motor : BOOL;
    xDI_Output_FB : BOOL;
    
    (* Inspection *)
    xDI_Inspect_Pass : BOOL;
    xDI_Inspect_Fail : BOOL;
    xDO_Reject_Divert : BOOL;
    
    (* Safety *)
    xDI_EStop : BOOL;
    xDI_Light_Curtain : BOOL;
    xDO_Safe_Ready : BOOL;
END_VAR
```

### New Generic Functions (if needed)
- `FC_Robot_Kinematics` — Forward/inverse kinematics (pure FC)
- `FC_Trajectory_Generator` — S-curve motion profiles

---

## Scene 2: Palletizer (Batch Process)

### Process Flow
```
Boxes → Infeed → Row Forming → Layer Forming → Pallet Build → Stretch Wrap → AGV Pickup
                                    │
                                    └─→ Slip Sheet Insert (every N layers)
```

### DISA Components Used
| Component | Instance | Purpose |
|-----------|----------|---------|
| `FB_Motor_Control` | Infeed, Row, Layer, Wrapper | 4+ motors |
| `FB_Batch_Sequence` | Pallet recipe | Layer pattern recipe |
| `FB_Coordinator` | Row↔Layer sync | Handoff arbitration |
| `FB_Axis_Control` | Gantry X/Z | Pallet placement |
| `FB_PID_Control` | Wrapper tension | Film tension control |
| `FC_FIFO_Push/Pop` | Box tracking | Layer/pallet FIFO |

### I/O Mapping
```st
VAR_GLOBAL RETAIN
    (* Infeed *)
    xDO_Infeed_Motor : BOOL;
    xDI_Infeed_PE : BOOL;
    
    (* Row Forming *)
    xDO_Row_Motor : BOOL;
    xDI_Row_PE_1 : BOOL;
    xDI_Row_PE_2 : BOOL;
    xDI_Row_PE_3 : BOOL;
    xDI_Row_PE_4 : BOOL;
    
    (* Layer Forming *)
    xDO_Layer_Motor : BOOL;
    xDO_Layer_Pusher : BOOL;
    xDI_Layer_Pos : BOOL;
    
    (* Gantry *)
    rAI_Gantry_X : REAL;
    rAI_Gantry_Z : REAL;
    rAO_Gantry_X : REAL;
    rAO_Gantry_Z : REAL;
    
    (* Wrapper *)
    rAI_Film_Tension : REAL;
    rAO_Film_Drive : REAL;
    xDO_Wrap_Start : BOOL;
    
    (* Pallet Tracking *)
    xDI_Pallet_Present : BOOL;
    xDI_AGV_Ready : BOOL;
    xDO_AGV_Release : BOOL;
END_VAR
```

### Recipe Structure (typeSequenceMeta)
```st
stPalletRecipe.rStepParams[1] := 4;   (* Boxes per row *)
stPalletRecipe.rStepParams[2] := 3;   (* Rows per layer *)
stPalletRecipe.rStepParams[3] := 5;   (* Layers per pallet *)
stPalletRecipe.rStepParams[4] := 1;   (* Slip sheet every N layers *)
stPalletRecipe.tStepDurations[1] := T#5s;   (* Row form *)
stPalletRecipe.tStepDurations[2] := T#3s;   (* Layer form *)
stPalletRecipe.tStepDurations[3] := T#8s;   (* Gantry place *)
stPalletRecipe.tStepDurations[4] := T#30s;  (* Wrap *)
```

### New Generic Functions
- `FC_Pattern_Generator` — Row/layer pattern from recipe
- `FC_Pallet_Coordinates` — X/Z position from layer/row index

---

## Scene 3: Automated Warehouse (Continuous Process)

### Process Flow
```
AS/RS Crane ←→ Storage Racks
    │
    ├──→ Inbound Station (Receive → Identify → Store)
    │
    └──→ Outbound Station (Retrieve → Verify → Ship)
```

### DISA Components Used
| Component | Instance | Purpose |
|-----------|----------|---------|
| `FB_Axis_Control` | Crane X/Y/Z | 3-axis crane |
| `FB_Motor_Control` | Shuttle, Conveyor | Transfer motors |
| `FB_Coordinator` | Inbound/Outbound | Station arbitration |
| `FB_Batch_Sequence` | Put-away/Pick | Storage sequences |
| `FC_FIFO_Push/Pop` | Order queue | FIFO order buffer |
| `FB_Mode_Manager` | Auto/Manual/Maintenance | Mode control |

### I/O Mapping
```st
VAR_GLOBAL RETAIN
    (* Crane *)
    rAI_Crane_X : REAL;      (* Aisle position *)
    rAI_Crane_Y : REAL;      (* Height *)
    rAI_Crane_Z : REAL;      (* Depth *)
    rAO_Crane_X : REAL;
    rAO_Crane_Y : REAL;
    rAO_Crane_Z : REAL;
    xDI_Crane_Home_X : BOOL;
    xDI_Crane_Home_Y : BOOL;
    xDI_Crane_Home_Z : BOOL;
    xDO_Crane_Gripper : BOOL;
    xDI_Crane_Grip_FB : BOOL;
    
    (* Shuttle *)
    xDO_Shuttle_Motor : BOOL;
    xDI_Shuttle_FB : BOOL;
    xDI_Shuttle_Pos_Load : BOOL;
    xDI_Shuttle_Pos_Unload : BOOL;
    
    (* Rack Addressing *)
    nDI_Rack_Aisle : INT;    (* 1..20 *)
    nDI_Rack_Level : INT;    (* 1..10 *)
    nDI_Rack_Position : INT; (* 1..5 *)
    
    (* Stations *)
    xDI_Inbound_PE : BOOL;
    xDI_Outbound_PE : BOOL;
    xDO_Inbound_Ready : BOOL;
    xDO_Outbound_Ready : BOOL;
    
    (* Safety *)
    xDI_Aisle_EStop : ARRAY[1..20] OF BOOL;
END_VAR
```

### New Generic Functions
- `FC_Crane_Path_Planner` — Collision-free path (pure FC)
- `FC_Storage_Address_Decode` — Aisle/Level/Pos from slot ID

---

## Scene 4: Combined Production Line (Custom Scene)

### Process Flow — Full Factory
```
┌─────────────────────────────────────────────────────────────────┐
│                    RAW MATERIAL INFEED                          │
└──────────────────────────┬──────────────────────────────────────┘
                           ▼
┌─────────────────────────────────────────────────────────────────┐
│  SCENE 1: XYZ P&P — Kitting (Robot picks parts into trays)     │
│  Output: Kit trays on conveyor                                  │
└──────────────────────────┬──────────────────────────────────────┘
                           ▼ (FIFO buffer)
┌─────────────────────────────────────────────────────────────────┐
│  SCENE 2: PALLETIZER — Tray stacking into pallets              │
│  Recipe-driven layer patterns                                   │
└──────────────────────────┬──────────────────────────────────────┘
                           ▼ (AGV transfer)
┌─────────────────────────────────────────────────────────────────┐
│  SCENE 3: WAREHOUSE — Pallet storage/retrieval                 │
│  AS/RS crane with order queue                                   │
└─────────────────────────────────────────────────────────────────┘
                           ▼
┌─────────────────────────────────────────────────────────────────┐
│  SHIPPING — Stretch wrap → Label → Truck loading               │
└─────────────────────────────────────────────────────────────────┘
```

### Central Coordinator (PRG_Main_Cycle)
```st
(* Layer 4: Domain Control — Central orchestration *)

(* Kitting cell *)
fbPnP_Cell(rCycleTime := GVL_System.tCycleTime, module := stPnP);

(* Palletizer cell *)
fbPallet_Cell(rCycleTime := GVL_System.tCycleTime, module := stPallet);

(* Warehouse cell *)
fbWarehouse_Cell(rCycleTime := GVL_System.tCycleTime, module := stWH);

(* Cross-cell coordination *)
fbLine_Coordinator(rCycleTime := GVL_System.tCycleTime, module := stLineCoord);
```

### Line Coordinator Logic
```st
(* FB_Coordinator extended for multi-cell *)
CASE stat_r_state OF
    0: (* Idle *)
    
    10: (* Monitor kitting output *)
        IF stPnP.Sts.xKitReady THEN
            FC_FIFO_Push(GVL_Sequence.stKitFIFO, stPnP.Sts.stKitData);
            stat_r_state := 20;
        END_IF;
    
    20: (* Trigger palletizer when tray available *)
        IF GVL_Sequence.stKitFIFO.Sts.nCount >= stPallet.FCfg.nTraysPerPallet THEN
            stPallet.Cmd.xStart := TRUE;
            stat_r_state := 30;
        END_IF;
    
    30: (* Monitor palletizer complete *)
        IF stPallet.Sts.nState = 6 THEN  (* Complete *)
            FC_FIFO_Push(GVL_Sequence.stPalletFIFO, stPallet.Sts.stPalletData);
            stat_r_state := 40;
        END_IF;
    
    40: (* Trigger warehouse put-away *)
        IF GVL_Sequence.stPalletFIFO.Sts.nCount > 0 AND 
           stWH.Sts.xCraneAvailable THEN
            stWH.Cmd.xStore := TRUE;
            stat_r_state := 10;
        END_IF;
    
    99: (* Fault *)
END_CASE;
```

### Shared GVL_Sequence (Cross-cell)
```st
VAR_GLOBAL RETAIN
    (* Kitting → Palletizer *)
    stKitFIFO : typeFIFO;           (* Capacity: 20 trays *)
    
    (* Palletizer → Warehouse *)
    stPalletFIFO : typeFIFO;        (* Capacity: 10 pallets *)
    
    (* Warehouse → Shipping *)
    stShipFIFO : typeFIFO;          (* Capacity: 5 pallets *)
    
    (* Order management *)
    stOrderQueue : typeFIFO;        (* Customer orders *)
    nActiveOrders : UDINT;
    
    (* Line status *)
    xLineRunning : BOOL;
    rLineOEE : REAL;                (* Overall Equipment Effectiveness *)
    nTotalKits : UDINT;
    nTotalPallets : UDINT;
    nTotalShipped : UDINT;
END_VAR
```

---

## Template Matrix

| Template | Process Type | Key DISA Blocks | Scenes |
|----------|--------------|-----------------|--------|
| **Single Machine** | Discrete | Motor, Axis, PID, Batch, Mode, Safety | 1 |
| **Production Line** | Discrete/Continuous | Multiple Motors, Coordinator, FIFO, Batch | 1+2 |
| **Batch Process** | Batch | Batch, PID, Motor, Coordinator, SequenceMeta | 2 |
| **Continuous Process** | Continuous | PID, Motor, Axis, Mode, Safety | 3 |
| **Robotic Cell** | Discrete | Axis, PID, Motor, Batch, Safety | 1 |
| **Warehouse/Logistics** | Continuous | Axis, Motor, Coordinator, FIFO, Batch | 3 |
| **Full Factory** | Hybrid | All blocks, Line Coordinator | 1+2+3+4 |

---

## Implementation Priority

| Phase | Scope | Deliverable |
|-------|-------|-------------|
| **1** | Scene 1 (XYZ P&P) | Complete `.st` project, Factory I/O scene file |
| **2** | Scene 2 (Palletizer) | Complete `.st` project, recipe examples |
| **3** | Scene 3 (Warehouse) | Complete `.st` project, order management |
| **4** | Scene 4 (Combined) | Integrated line, OEE dashboard data |
| **5** | Templates | Parameterized project templates per type |

---

## New Generic Functions to Add to Library

| Function | Category | Used In |
|----------|----------|---------|
| `FC_Robot_Kinematics` | Motion | Scene 1, 4 |
| `FC_Trajectory_Generator` | Motion | Scene 1, 3, 4 |
| `FC_Pattern_Generator` | Batch | Scene 2, 4 |
| `FC_Pallet_Coordinates` | Batch | Scene 2, 4 |
| `FC_Crane_Path_Planner` | Motion | Scene 3, 4 |
| `FC_Storage_Address_Decode` | Utility | Scene 3, 4 |
| `FC_OEE_Calculator` | Diagnostics | Scene 4 |
| `FC_Order_Manager` | Utility | Scene 3, 4 |

Each follows **pure FC pattern**: no `VAR_STAT`, edge detection via `_Prev` inputs, Schynemakers UDT for config if needed.

---

## Factory I/O Scene Files

Store in repo:
```
factory_io/
├── scenes/
│   ├── xyz_pickplace.scene
│   ├── palletizer.scene
│   ├── warehouse.scene
│   └── combined_production_line.scene
├── configs/
│   ├── io_mapping_xyz.csv
│   ├── io_mapping_palletizer.csv
│   ├── io_mapping_warehouse.csv
│   └── io_mapping_combined.csv
└── README.md
```

---

## Acceptance Criteria per Scene

| Scene | Must Compile | Factory I/O Run | All Faults Handled | OEE Data |
|-------|--------------|-----------------|-------------------|----------|
| 1 | ✅ | ✅ | ✅ | Cycle time, yield |
| 2 | ✅ | ✅ | ✅ | Pallet count, recipe adherence |
| 3 | ✅ | ✅ | ✅ | Order throughput, crane utilization |
| 4 | ✅ | ✅ | ✅ | Line OEE, bottleneck analysis |

---

*This plan ensures every new generic function is added to the DISA Library core, keeping scene projects clean and reusable.*