# Systolic Array MAC Accelerator — ASIC Design

A 4x4 systolic array-based Multiply-Accumulate (MAC) accelerator designed for matrix multiplication, implemented in Verilog and taken through the full RTL-to-GDSII flow using open-source EDA tools targeting the SkyWater 130nm PDK.

## Architecture

The design implements a weight-stationary 4x4 systolic array optimized for 8-bit integer matrix multiplication, producing 18-bit accumulated results.

```
                    ┌───────────────────────────────────┐
                    │              top.v                 │
                    │                                   │
                    │  ┌────────────┐  ┌─────────────┐  │
         start ───►│  │ controller │  │  systolic    │  │
           clk ───►│  │            │──│  array       │──│──► result[0:3]
         rst_n ───►│  │  (FSM)     │  │  (4x4 PEs)  │  │──► result_valid
                    │  └────────────┘  └─────────────┘  │──► done
    weight_in[0:3]──│                                   │
       act_in[0:3]──│                                   │
                    └───────────────────────────────────┘
```

### Module Hierarchy

| Module            | Description                                                  |
|-------------------|--------------------------------------------------------------|
| `top.v`           | Top-level wrapper integrating controller and systolic array  |
| `controller.v`    | FSM-based controller for weight loading and compute sequencing |
| `systolic_array.v`| 4x4 array of processing elements with data routing logic     |
| `pe.v`            | Processing Element — performs MAC: `psum_out = weight * act_in + psum_in` |

### Key Specifications

| Parameter           | Value          |
|---------------------|----------------|
| Array Dimension     | 4 x 4         |
| Data Width          | 8-bit (INT8)  |
| Accumulator Width   | 18-bit        |
| Dataflow            | Weight Stationary |
| Technology Node     | SkyWater 130nm |
| Target Clock Period | 20 ns (50 MHz) |
| Die Area            | 500 x 500 um  |
| Core Utilization    | 50%           |
| Total Cell Count    | 5,683         |
| Chip Area           | 55,561 um^2   |

## Project Structure

```
systolic-array-mac-accelerator-asic/
├── rtl/
│   └── src/
│       ├── pe.v                    # Processing Element (MAC unit)
│       ├── systolic_array.v        # 4x4 systolic array
│       ├── controller.v            # FSM controller
│       ├── top.v                   # Top-level module
│       ├── pe_tb.v                 # PE testbench
│       ├── systolic_array_tb.v     # Systolic array testbench
│       └── top_tb.v                # Top-level testbench
├── openlane/
│   └── config.json                 # OpenLane flow configuration
├── layouts/
│   ├── top.gds                     # Final GDSII layout
│   ├── top.def                     # Design Exchange Format
│   └── top.lef                     # Library Exchange Format
├── reports/
│   ├── synth_stat.rpt              # Yosys synthesis statistics
│   ├── metrics.csv                 # OpenLane run metrics
│   └── manufacturability.rpt       # DRC/manufacturability report
├── waveforms/
│   ├── pe_tb.jpeg                  # PE simulation waveform
│   ├── systolic_array_tb.jpeg      # Systolic array simulation waveform
│   └── top_tb.v.jpeg               # Top-level simulation waveform
└── screenshots/
    ├── gds_layout_klayout.jpeg     # GDS layout viewed in KLayout
    ├── gds_layout_klayout_zoomed.jpeg  # Zoomed GDS layout showing std cells & routing
    ├── layout_magic_full_view.jpeg # Full chip layout in Magic
    ├── layout_magic_zoomed_cells.jpeg  # Zoomed view of standard cells
    ├── drc_check_magic.jpeg        # DRC verification in Magic
    └── waveform_pe_testbench.jpeg  # PE testbench waveform (GTKWave)
```

## Tools Used

| Stage                | Tool                          |
|----------------------|-------------------------------|
| RTL Design           | Verilog (hand-written)        |
| Simulation           | Icarus Verilog + GTKWave      |
| Synthesis            | Yosys 0.52                    |
| Place & Route        | OpenLane (OpenROAD-based)     |
| DRC / LVS            | Magic                         |
| Layout Visualization | KLayout, Magic                |
| PDK                  | SkyWater SKY130 (sky130_fd_sc_hd) |

## RTL-to-GDSII Flow

```
RTL Design (Verilog)
       │
       ▼
Functional Simulation (Icarus Verilog + GTKWave)
       │
       ▼
Synthesis (Yosys) ──► Gate-level netlist mapped to sky130 std cells
       │
       ▼
Floorplanning & Placement (OpenLane/OpenROAD)
       │
       ▼
Clock Tree Synthesis
       │
       ▼
Routing (TritonRoute)
       │
       ▼
DRC & LVS Verification (Magic)
       │
       ▼
GDSII Generation
```

## Simulation Results

Functional verification was performed at three levels:

1. **Processing Element (PE):** Verified MAC operation (`weight * activation + partial_sum`) with correct accumulation behavior.
2. **Systolic Array:** Validated weight loading across all 4 rows and correct data propagation through the 4x4 PE grid.
3. **Top-level:** End-to-end verification of matrix multiplication with controller-driven sequencing, confirming `result_valid` and `done` signaling.

## Physical Design Results

| Metric                 | Value                |
|------------------------|----------------------|
| Flow Status            | Completed            |
| Total Runtime          | 12 min 29 sec        |
| Routing Violations     | 0                    |
| LVS Errors             | 0                    |
| Wire Length            | 236,897 um           |
| Vias                   | 56,890               |
| Worst Negative Slack   | 0.0 ns (timing met)  |
| Antenna Violations     | 4 (pin), 4 (net)     |

## Screenshots

### GDS Layout (KLayout)
![GDS Layout in KLayout](screenshots/gds_layout_klayout.jpeg)

### GDS Layout (KLayout) — Zoomed View
![Zoomed GDS layout showing standard cells and routing](screenshots/gds_layout_klayout_zoomed.jpeg)

### Physical Layout (Magic) — Full View
![Full chip layout in Magic](screenshots/layout_magic_full_view.jpeg)

### Physical Layout (Magic) — Standard Cells
![Zoomed view of placed standard cells](screenshots/layout_magic_zoomed_cells.jpeg)

### DRC Verification (Magic)
![DRC check output showing no errors](screenshots/drc_check_magic.jpeg)

### Simulation Waveform — Processing Element
![PE testbench waveform in GTKWave](screenshots/waveform_pe_testbench.jpeg)

## How to Reproduce

### Prerequisites
- [Icarus Verilog](http://iverilog.icarus.com/) for simulation
- [GTKWave](http://gtkwave.sourceforge.net/) for waveform viewing
- [OpenLane](https://github.com/The-OpenROAD-Project/OpenLane) for the PnR flow
- SkyWater 130nm PDK

### Run Simulation
```bash
cd rtl/src
iverilog -o pe_tb pe.v pe_tb.v && vvp pe_tb
iverilog -o systolic_array_tb pe.v systolic_array.v systolic_array_tb.v && vvp systolic_array_tb
iverilog -o top_tb pe.v systolic_array.v controller.v top.v top_tb.v && vvp top_tb
```

### Run OpenLane Flow
```bash
cd openlane
flow.tcl -design . -config config.json
```

## References

- [SkyWater 130nm PDK](https://github.com/google/skywater-pdk)
- [OpenLane](https://github.com/The-OpenROAD-Project/OpenLane)
- [Yosys Open Synthesis Suite](https://github.com/YosysHQ/yosys)
- H. Kung and C. Leiserson, "Systolic Arrays for VLSI," 1979
