# FPGA & Digital Logic Projects (Nexys A7-100T)

[![RTL Lint & Simulation](https://github.com/Bgranillo101/artix7-verilog-projects/actions/workflows/ci.yml/badge.svg)](https://github.com/Bgranillo101/artix7-verilog-projects/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Five synthesizable Verilog projects targeting the **Digilent Nexys A7-100T** (AMD Artix-7 `xc7a100tcsg324-1`), built in **AMD Vivado 2025.1** and verified in CI with **14 self-checking `iverilog` testbenches**. Each project builds on reusable hardware modules in [`common/rtl/`](common/rtl) and runs on physical FPGA hardware.

```bash
make all   # Lint all RTL (iverilog -Wall, 0 warnings) + run all 14 testbenches
```

---

## Projects

### 1. [8×8 Signed Multiplier](projects/8x8-signed-multiplier/README.md)
Multiplies two 8-bit signed numbers (`-128` to `127`) in **9 clock cycles** using a single shared 16-bit adder and zero DSP math blocks.

![8x8 Signed Multiplier Architecture](docs/assets/arch_multiplier.png)

* **Post-Route (10 ns target):** **264.831 MHz** fMax (`+6.224 ns` WNS), **71 LUTs**, **148 FFs**, **18 `CARRY4`**, **0 DSPs**.
* **Verification:** `tb_signed_multiplier` (266 ops: corner cases like `-128 × -128`, 200 random pairs, reset/protocol checks) and `tb_board_top` (12 bouncing-button checks).

---

### 2. [60-Bit High-Speed Adders](projects/60bit-high-speed-adders/README.md)
Compares three 60-bit adder architectures—Carry Bypass (CBA), Carry Select (CSA), and Variable-Width Carry Select (VWCSA)—to measure how stage sizing affects clock speed on FPGA silicon.

![60-Bit Adder Architectures](docs/assets/arch_60bit_adders.png)

* **Post-Route (10 ns target):** VWCSA reaches **145.307 MHz** (`+3.118 ns` WNS, 120 LUTs), CSA reaches **138.045 MHz** (`+2.756 ns` WNS, 115 LUTs), and CBA reaches **97.295 MHz** (`-0.278 ns` WNS, 148 LUTs; passes at 11 ns with `+0.161 ns` WNS).
* **Artifacts & Verification:** All 12 post-route `.rpt` files archived in [`reports/`](projects/60bit-high-speed-adders/reports); verified across widths `4..130` bits (`510` tests/width) plus `40` clocked wrapper checks.

---

### 3. [Digital Parking Meter](projects/digital-parking-meter/README.md)
A real-time countdown timer (`0–999s`) with debounced coin buttons, a 15-second preset switch, overflow LED, and a multiplexed 4-digit 7-segment display.

![Digital Parking Meter Pipeline](docs/assets/arch_parking_meter.png)

* **Post-Route (100 MHz):** Parameterized `USE_CLA` datapath compares RCA (`33 LUTs`, `+4.131 ns` slack) vs. 16-bit CLA (`34 LUTs`, `+4.3389 ns` slack).
* **Verification:** 5 self-checking testbenches (`tb_top`, `tb_controller`, `tb_datapath` RCA/CLA parity, `tb_input`, `tb_output`).

---

### 4. [4-Bit Ripple Adder & Subtractor](projects/ripple-adder-subtractor/README.md)
Structural 4-bit ripple-carry adder (`rca_4bit`) and ripple-borrow subtractor (`subtractor_4bit`) built from 1-bit full-adder and full-subtractor cells.

![4-Bit Ripple Adder and Subtractor](docs/assets/arch_adder_subtractor.png)

* **Verification:** Exhaustive 512-vector self-checking testbenches (`tb_rca_4bit`, `tb_subtractor_4bit`) plus Vivado TCL simulation scripts.

---

### 5. [Combinational Logic (`FourFunctions`)](projects/combinational-logic/README.md)
Four-output Boolean logic circuit mapping 3 board switches (`SW[2:0]`) directly to 4 LEDs (`LED[3:0]`).

![FourFunctions Combinational Logic](docs/assets/arch_combinational_logic.png)

* **Verification:** Exhaustive 8-vector self-checking testbench (`tb_FourFunctions`, 8/8 pass).

---

## Hardware & Simulation Captures

<p align="center">
  <img src="docs/assets/benchmark_chart.png" alt="Post-Route FPGA Benchmarks" width="100%">
</p>

| Multiplier Simulation | 60-Bit Adders (`tb_top60`) | Nexys A7-100T Board |
| :---: | :---: | :---: |
| ![Multiplier Waveform](docs/assets/lab5_multiplier_waveform.png) | ![60-Bit Adders Waveform](docs/assets/lab4_top60_waveform.png) | ![Board Demo](docs/assets/lab5_board_demo.png) |

---

## Repository Layout & Vivado CLI

```text
artix7-verilog-projects/
├── Makefile                        # Unified lint + simulation runner (make all)
├── .github/workflows/ci.yml        # GitHub Actions CI (iverilog -Wall + vvp)
├── scripts/vivado_build.tcl        # Non-project Vivado CLI build & .rpt generator
├── common/
│   ├── rtl/                        # debouncer.v, sevenseg.v, bin2bcd.v, full_adder.v
│   └── constraints/                # Nexys-A7-100T-Master.xdc
├── projects/                       # 5 FPGA projects (rtl/, tb/, xdc/, reports/)
└── docs/assets/                    # Block diagrams, benchmark charts, waveforms & photos
```

<details>
<summary><b>Run a Vivado Batch Build</b></summary>

```bash
vivado -mode batch -source scripts/vivado_build.tcl \
  -tclargs multiplier_board_top projects/8x8-signed-multiplier/xdc/Nexys-A7-100T-Master.xdc build/lab5 \
  common/rtl/debouncer.v projects/8x8-signed-multiplier/rtl/*.v
```

</details>
