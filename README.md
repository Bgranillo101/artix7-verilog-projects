# FPGA & Digital Logic Projects (Nexys A7-100T)

[![RTL Lint & Simulation](https://github.com/Bgranillo101/artix7-verilog-projects/actions/workflows/ci.yml/badge.svg)](https://github.com/Bgranillo101/artix7-verilog-projects/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Five synthesizable Verilog projects targeting the **Digilent Nexys A7-100T** (AMD Artix-7 `xc7a100tcsg324-1`, pin-compatible with the Nexys 4 DDR), built in **AMD Vivado 2025.1** and verified in CI with **15 self-checking `iverilog` testbenches**. Reusable peripheral IP (`debouncer`, `sevenseg`, `bin2bcd`, `full_adder`) lives in [`common/rtl/`](common/rtl).

```bash
make all   # Lint all RTL & all 15 testbenches (iverilog -Wall -g2005) + run all simulations
```

---

## Projects

### 1. [8×8 Signed Multiplier](projects/8x8-signed-multiplier/README.md)
Multiplies two 8-bit signed numbers (`-128` to `127`) in **9 busy cycles** (`10` rising edges start-to-done) using a 16-bit accumulation adder (`ACC + M`), 16-bit sign-restore incrementer, and zero DSP slices.

![8x8 Signed Multiplier Architecture](docs/assets/arch_multiplier.png)

* **Post-Route (10 ns target):** **264.831 MHz** fMax (`+6.224 ns` WNS), **71 LUTs**, **148 total FFs** (core + I/O sync/debounce), **18 `CARRY4`**, **0 DSPs**.
* **Verification:** `tb_signed_multiplier` (266 ops: corner cases like `-128 × -128`, 200 random pairs, reset/protocol checks) and `tb_board_top` (12 bouncing-button checks).

---

### 2. [60-Bit High-Speed Adders](projects/60bit-high-speed-adders/README.md)
Compares three 60-bit LUT-fabric adder topologies—Carry Bypass (CBA), Carry Select (CSA), and Variable-Width Carry Select (VWCSA)—in registered out-of-context (OOC) synthesis, alongside a `CARRY4` behavioral baseline (`behavioral_top60`) and an 8-bit board wrapper (`cba8_board`).

![60-Bit Adder Architectures](docs/assets/arch_60bit_adders.png)

* **Post-Route OOC (10 ns target, 0 `CARRY4`):** VWCSA reaches **145.307 MHz** (`+3.118 ns` WNS, 120 LUTs), CSA reaches **138.045 MHz** (`+2.756 ns` WNS, 115 LUTs), and CBA reaches **97.295 MHz** (`-0.278 ns` WNS, 148 LUTs; passes 11 ns constraint with `+0.161 ns` WNS).
* **Artifacts & Verification:** All 12 post-route `.rpt` files archived in [`reports/`](projects/60bit-high-speed-adders/reports); verified across widths `4..130` bits (`510` tests/width), `1,000` clocked 60-bit wrapper checks (`tb_top60`), and `tb_cba8_board`.

---

### 3. [Digital Parking Meter](projects/digital-parking-meter/README.md)
A real-time countdown timer (`0–999s`) with debounced coin buttons, a 15-second preset switch, overflow LED, and a multiplexed 3-digit 7-segment display.

![Digital Parking Meter Pipeline](docs/assets/arch_parking_meter.png)

* **Post-Route (100 MHz):** Parameterized `USE_CLA` datapath compares RCA (`33 LUTs`, `+4.131 ns` slack) vs. 16-bit CLA (`34 LUTs`, `+4.339 ns` slack).
* **Verification:** 5 self-checking testbenches (`tb_top` RCA/CLA parity, `tb_controller`, `tb_datapath`, `tb_input`, `tb_output`).

---

### 4. [4-Bit Ripple Adder & Subtractor](projects/ripple-adder-subtractor/README.md)
Structural 4-bit ripple-carry adder (`rca_4bit`, using `common/rtl/full_adder.v`) and ripple-borrow subtractor (`subtractor_4bit`).

![4-Bit Ripple Adder and Subtractor](docs/assets/arch_adder_subtractor.png)

* **Verification:** Exhaustive 512-vector self-checking testbenches (`tb_rca_4bit`, `tb_subtractor_4bit`) plus Vivado TCL simulation scripts.

---

### 5. [Combinational Logic (`FourFunctions`)](projects/combinational-logic/README.md)
Four-output Boolean logic circuit mapping 3 board switches (`SW[2:0]`) directly to 4 LEDs (`LED[3:0]`).

![FourFunctions Combinational Logic](docs/assets/arch_combinational_logic.png)

* **Verification:** Exhaustive 8-vector self-checking testbench (`tb_FourFunctions`, 8/8 pass).

---

## Benchmarks & Simulation Captures

<p align="center">
  <img src="docs/assets/benchmark_chart.png" alt="Post-Route FPGA Benchmarks" width="100%">
</p>

| Multiplier Simulation (`tb_signed_multiplier`) | 60-Bit Adders (`tb_top60`) |
| :---: | :---: |
| ![Multiplier Waveform](docs/assets/lab5_multiplier_waveform.png) | ![60-Bit Adders Waveform](docs/assets/lab4_top60_waveform.png) |

---

## Repository Layout & Vivado CLI

```text
artix7-verilog-projects/
├── Makefile                        # Unified lint + 15-TB simulation runner (make all)
├── .github/workflows/ci.yml        # GitHub Actions CI (iverilog -Wall + Verilator + vvp)
├── scripts/vivado_build.tcl        # Reproducible Vivado CLI build & .rpt generator (--ooc support)
├── common/
│   ├── rtl/                        # debouncer.v, sevenseg.v, bin2bcd.v, full_adder.v
│   └── constraints/                # Nexys-A7-100T-Master.xdc (clean master template)
├── projects/                       # 5 FPGA projects (rtl/, tb/, xdc/, reports/)
└── docs/assets/                    # Block diagrams, benchmark charts & simulation captures
```

<details>
<summary><b>Run a Vivado Batch Build & Team Attribution</b></summary>

```bash
# Board-targeted build (Nexys A7-100T)
vivado -mode batch -source scripts/vivado_build.tcl \
  -tclargs multiplier_board_top projects/8x8-signed-multiplier/xdc/Nexys-A7-100T-Master.xdc build/multiplier \
  common/rtl/debouncer.v projects/8x8-signed-multiplier/rtl/multiplier_controller.v \
  projects/8x8-signed-multiplier/rtl/multiplier_datapath.v projects/8x8-signed-multiplier/rtl/signed_multiplier.v \
  projects/8x8-signed-multiplier/rtl/multiplier_board_top.v

# Out-of-context (OOC) 60-bit adder timing build
vivado -mode batch -source scripts/vivado_build.tcl \
  -tclargs --ooc vwcsa_top60 projects/60bit-high-speed-adders/xdc/Nexys-A7-100T-Master-10ns.xdc build/vwcsa \
  common/rtl/full_adder.v projects/60bit-high-speed-adders/rtl/adder_lib.v \
  projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/rtl/vwcsa.v \
  projects/60bit-high-speed-adders/rtl/vwcsa_top60.v
```

**Team Attribution:** Originally developed as collaborative FPGA coursework (Brandon Granillo, Alexis Zarate, Ashton Grant) and subsequently refactored, bug-fixed, standardized, and equipped with automated CI/self-checking verification in this repository.

</details>
