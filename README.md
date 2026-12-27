# Artix-7 Verilog Projects (`xc7a100tcsg324-1`)

[![RTL Lint & Simulation](https://github.com/Bgranillo101/artix7-verilog-projects/actions/workflows/ci.yml/badge.svg)](https://github.com/Bgranillo101/artix7-verilog-projects/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Synthesizable Verilog RTL designs and self-checking verification suites targeting the **Digilent Nexys A7-100T** (AMD Artix-7 `xc7a100tcsg324-1`), implemented in **AMD Vivado 2025.1** and verified in CI with **Icarus Verilog (`iverilog -Wall` / `vvp`)**.

---

## Quick Start

```bash
# Lint all RTL & testbenches (zero-warning policy) and run all 14 self-checking testbenches
make all

# Or run individual project suites
make test-lab5   # 8x8 Signed Multiplier (266 core ops + 12 board-top checks)
make test-lab4   # 60-bit High-Speed Adders (CBA, CSA, VWCSA + 60-bit registered wrappers)
make test-lab3   # Digital Parking Meter (RCA & CLA parity + FSM + debounce + 7-seg)
```

For reproducible non-project Vivado CLI synthesis, place-and-route, and report generation:

```bash
vivado -mode batch -source scripts/vivado_build.tcl \
  -tclargs multiplier_board_top projects/8x8-signed-multiplier/xdc/Nexys-A7-100T-Master.xdc build/lab5 \
  common/rtl/debouncer.v projects/8x8-signed-multiplier/rtl/*.v
```

---

## Post-Route FPGA Benchmark Summary (`xc7a100tcsg324-1`, Vivado 2025.1)

### 1. [8×8 Signed Shift-and-Add Multiplier](projects/8x8-signed-multiplier/README.md) (@ 10 ns Constraint)
*Single shared 16-bit accumulation adder, 3-state ASM controller, 0 DSP slices, 9-cycle latency.*

| Metric | Post-Route Result |
| :--- | :--- |
| **fMax** | **264.831 MHz** (+6.224 ns WNS) |
| **Utilization** | 71 LUTs / 148 FFs / 18 `CARRY4` / 0 DSPs |
| **Verification** | `tb_signed_multiplier` (266 ops: directed, corner `-128 × -128`, 200 random, protocol/reset) + `tb_board_top` (12 bouncing-button checks) |

### 2. [60-Bit High-Speed Adders](projects/60bit-high-speed-adders/README.md) (@ 10 ns Constraint)
*Registered 60-bit architecture comparison; all 12 post-route `.rpt` files archived in [`projects/60bit-high-speed-adders/reports/`](projects/60bit-high-speed-adders/reports).*

| Architecture | fMax (MHz) | LUTs | WNS @ 10 ns (ns) | Notes |
| :--- | :---: | :---: | :---: | :--- |
| **Carry Bypass Adder (CBA)** | 97.295 | 148 | -0.278 | Passes at 11 ns with **+0.161 ns WNS** |
| **Carry Select Adder (CSA)** | 138.045 | 115 | +2.756 | 15 uniform 4-bit stages |
| **Variable-Width CSA (VWCSA)** | 145.307 | 120 | +3.118 | 8 stages (widths `4..11`), fastest architecture |

### 3. [Digital Parking Meter](projects/digital-parking-meter/README.md) (@ 100 MHz / 10 ns)
*Parameterized `USE_CLA` datapath (`0` = RCA via `CARRY4`, `1` = 16-bit hierarchical CLA), 2-FF debounced inputs, 1s timer, multiplexed 7-segment display.*

| Variant | LUTs | Slack (ns) | Notes |
| :--- | :---: | :---: | :--- |
| **RCA (`USE_CLA=0`)** | 33 | 4.131 | Maps directly to Artix-7 dedicated `CARRY4` chain |
| **CLA (`USE_CLA=1`)** | 34 | 4.3389 | General-purpose LUT routing for 10-bit width |

---

## Foundational Building Blocks

| Project | Top Module(s) | Shared IP Used | Verification |
| :--- | :--- | :--- | :--- |
| [Ripple Adder & Subtractor](projects/ripple-adder-subtractor/README.md) | `rca_4bit`, `subtractor_4bit` | `common/rtl/full_adder.v` | `tb_rca_4bit` (512/512), `tb_subtractor_4bit` (512/512) |
| [Combinational Logic](projects/combinational-logic/README.md) | `FourFunctions` | — | `tb_FourFunctions` (8/8 vectors) |

---

## Repository Structure

```text
artix7-verilog-projects/
├── Makefile                        # Unified lint + simulation runner (make all)
├── LICENSE                         # MIT License
├── .github/workflows/ci.yml        # GitHub Actions CI (iverilog -Wall + vvp)
├── scripts/vivado_build.tcl        # Non-project Vivado CLI build & report script
├── common/
│   ├── rtl/                        # debouncer.v, sevenseg.v, bin2bcd.v, full_adder.v
│   └── constraints/                # Nexys-A7-100T-Master.xdc
├── projects/
│   ├── 8x8-signed-multiplier/      # Flagship: 264.8 MHz signed shift-add multiplier
│   ├── 60bit-high-speed-adders/    # Flagship: CBA, CSA, VWCSA + 12 post-route .rpt
│   ├── digital-parking-meter/      # Flagship: FSM + datapath (USE_CLA parameterized)
│   ├── ripple-adder-subtractor/    # 4-bit structural adder & subtractor
│   └── combinational-logic/        # 4-function combinational logic
└── docs/assets/                    # Cropped waveform & board verification PNGs
```

---

## Visual Verification

| 8×8 Signed Multiplier | 60-Bit Adders (`tb_top60`) | Nexys A7-100T Board |
| :---: | :---: | :---: |
| ![Multiplier Waveform](docs/assets/lab5_multiplier_waveform.png) | ![60-Bit Adders Waveform](docs/assets/lab4_top60_waveform.png) | ![Board Demo](docs/assets/lab5_board_demo.png) |
