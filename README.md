<p align="center">
  <img src="docs/assets/hero_banner.png" alt="Artix-7 FPGA & Verilog Portfolio" width="100%">
</p>

<p align="center">
  <a href="https://github.com/Bgranillo101/artix7-verilog-projects/actions/workflows/ci.yml">
    <img src="https://github.com/Bgranillo101/artix7-verilog-projects/actions/workflows/ci.yml/badge.svg" alt="RTL Lint & Simulation">
  </a>
  <img src="https://img.shields.io/badge/FPGA-Artix--7%20(xc7a100tcsg324--1)-0ea5e9" alt="Artix-7">
  <img src="https://img.shields.io/badge/Toolchain-Vivado%202025.1%20%7C%20iverilog-10b981" alt="Toolchain">
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-6366f1" alt="MIT License">
  </a>
</p>

**Custom digital circuits written in Verilog that run directly on an AMD Artix-7 FPGA chip** — think designing actual hardware logic instead of writing software. Every project is tested on a physical **Digilent Nexys A7-100T** board and verified automatically on every push via **14 self-checking testbenches** in GitHub Actions CI.

---

## Performance at a Glance

<p align="center">
  <img src="docs/assets/benchmark_chart.png" alt="FPGA Post-Route Performance Benchmarks" width="100%">
</p>

<details>
<summary><b>Full Post-Route Timing & Utilization Table (Vivado 2025.1, xc7a100tcsg324-1)</b></summary>

| Project / Architecture | Target Clock | fMax (MHz) | WNS / Slack | LUTs | Notes |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **8×8 Signed Multiplier** | 100 MHz (10 ns) | **264.831** | **+6.224 ns** | 71 | 148 FFs, 18 `CARRY4`, **0 DSPs**, 9-cycle latency |
| **60-Bit VWCSA Adder** | 100 MHz (10 ns) | **145.307** | **+3.118 ns** | 120 | 8 variable-width stages (`4..11` bits) |
| **60-Bit CSA Adder** | 100 MHz (10 ns) | 138.045 | +2.756 ns | 115 | 15 uniform 4-bit stages |
| **60-Bit CBA Adder** | 100 MHz (10 ns) | 97.295 | -0.278 ns | 148 | Passes 11 ns constraint with **+0.161 ns WNS** |
| **Parking Meter (CLA)** | 100 MHz (10 ns) | >100 | +4.3389 ns | 34 | Parameterized `USE_CLA=1` (`cla16`) |
| **Parking Meter (RCA)** | 100 MHz (10 ns) | >100 | +4.131 ns | 33 | Parameterized `USE_CLA=0` (`CARRY4`) |

</details>

---

## Projects

| Project | What It Does (Plain English) | Key Engineering & Verification |
| :--- | :--- | :--- |
| **[8×8 Signed Multiplier](projects/8x8-signed-multiplier/README.md)** | Multiplies signed numbers (`-128..127`) in **9 clock cycles** using only basic logic gates—zero dedicated DSP math blocks. | 3-state ASM controller, shared 16-bit adder, 2-FF debounced inputs; **266 core ops + 12 board checks** (`0` errors). |
| **[60-Bit High-Speed Adders](projects/60bit-high-speed-adders/README.md)** | Benchmarks **3 hardware architectures** for adding huge 60-bit numbers to find which runs fastest on real silicon. | Registered CBA, CSA, and VWCSA wrappers; **40 clocked checks** + **12 post-route `.rpt` files** archived in [`reports/`](projects/60bit-high-speed-adders/reports). |
| **[Digital Parking Meter](projects/digital-parking-meter/README.md)** | Real-time countdown timer with debounced buttons, overflow LED, and a 4-digit 7-segment display. | `USE_CLA` parameterized datapath (`RCA` vs. `CLA`), double-dabble BCD, **5 self-checking testbenches**. |
| **[Foundational Blocks](projects/ripple-adder-subtractor/README.md)** | Core 4-bit structural arithmetic ([Adder/Subtractor](projects/ripple-adder-subtractor/README.md)) and [Combinational Logic](projects/combinational-logic/README.md) building blocks. | **1,032 exhaustive test vectors** (`512 + 512 + 8`) with zero-error self-checking assertions. |

---

## Hardware & Simulation Gallery

| 8×8 Multiplier Waveform | 60-Bit Adders (`tb_top60`) | Nexys A7-100T Hardware |
| :---: | :---: | :---: |
| ![Multiplier Waveform](docs/assets/lab5_multiplier_waveform.png) | ![60-Bit Adders Waveform](docs/assets/lab4_top60_waveform.png) | ![Board Demo](docs/assets/lab5_board_demo.png) |

---

## Run It Yourself

```bash
# Lint all RTL (iverilog -Wall, 0 warnings) + run all 14 self-checking testbenches
make all
```

<details>
<summary><b>Vivado CLI Build & Repository Map</b></summary>

```bash
# Non-project Vivado batch synthesis, place-and-route, and report generation
vivado -mode batch -source scripts/vivado_build.tcl \
  -tclargs multiplier_board_top projects/8x8-signed-multiplier/xdc/Nexys-A7-100T-Master.xdc build/lab5 \
  common/rtl/debouncer.v projects/8x8-signed-multiplier/rtl/*.v
```

```text
artix7-verilog-projects/
├── Makefile                        # One-command lint + simulation (make all)
├── .github/workflows/ci.yml        # Automated CI (iverilog -Wall + vvp)
├── scripts/vivado_build.tcl        # Reproducible Vivado CLI build & .rpt generator
├── common/
│   ├── rtl/                        # Reusable IP: debouncer, sevenseg, bin2bcd, full_adder
│   └── constraints/                # Nexys-A7-100T-Master.xdc
├── projects/                       # 5 self-contained FPGA projects (rtl/, tb/, xdc/, reports/)
└── docs/assets/                    # Custom banners, benchmark charts, waveforms & board photos
```

</details>
