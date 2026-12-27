# Artix-7 Verilog Projects (`xc7a100tcsg324-1`)

A collection of five RTL digital design and FPGA implementation projects targeting the **Digilent Nexys A7-100T** (AMD/Xilinx Artix-7 `xc7a100tcsg324-1`), built and verified in **AMD Vivado 2025.1** and **Icarus Verilog (`iverilog` / `vvp`)**.

Organized using an **IP-first monorepo** layout: reusable RTL building blocks (`debouncer`, `sevenseg`, `bin2bcd`, `full_adder`) and the master board constraint template live in `common/`, while each project under `projects/` contains its own RTL, self-checking testbenches, XDC constraints, and post-route reports.

---

## Repository Structure

```text
artix7-verilog-projects/
├── README.md
├── .gitignore
├── common/
│   ├── rtl/                  # debouncer.v, sevenseg.v, bin2bcd.v, full_adder.v
│   └── constraints/          # Nexys-A7-100T-Master.xdc
├── projects/
│   ├── combinational-logic/      # Lab 1: FourFunctions combinational logic
│   ├── ripple-adder-subtractor/  # Lab 2: 4-bit RCA & 4-bit ripple subtractor
│   ├── digital-parking-meter/    # Lab 3: FSM + datapath parking meter (RCA vs CLA)
│   ├── 60bit-high-speed-adders/  # Lab 4: 60-bit CBA, CSA, and VWCSA adders
│   └── 8x8-signed-multiplier/    # Lab 5: 8×8 shift-and-add signed multiplier
└── docs/
    ├── assets/               # Extracted waveform & board photo PNGs
    └── reports/              # Original Lab 1–5 PDF reports
```

---

## Project Matrix

| Lab | Project | Top Module(s) | Shared IP Used | Simulation |
| :--- | :--- | :--- | :--- | :--- |
| 1 | [Combinational Logic](projects/combinational-logic/README.md) | `FourFunctions` | — | `tb_FourFunctions` (8/8 vectors) |
| 2 | [Ripple Adder & Subtractor](projects/ripple-adder-subtractor/README.md) | `rca_4bit`, `subtractor_4bit` | `full_adder.v` | `tb_rca_4bit` (512/512), `tb_subtractor_4bit` (512/512) |
| 3 | [Digital Parking Meter](projects/digital-parking-meter/README.md) | `parking_meter_top` | `debouncer.v`, `bin2bcd.v`, `sevenseg.v` | 5 testbenches (`tb_top`, `tb_controller`, `tb_datapath`, `tb_input`, `tb_output`) |
| 4 | [60-Bit High-Speed Adders](projects/60bit-high-speed-adders/README.md) | `cba_top60`, `csa_top60`, `vwcsa_top60` | — | `tb_cba`, `tb_csa`, `tb_vwcsa`, `tb_top60` (40 clocked checks) |
| 5 | [8×8 Signed Multiplier](projects/8x8-signed-multiplier/README.md) | `multiplier_board_top`, `signed_multiplier` | `debouncer.v` | `tb_signed_multiplier` (266 ops), `tb_board_top` (12 checks) |

---

## Post-Route FPGA Benchmark Summary (`xc7a100tcsg324-1`, Vivado 2025.1)

### Lab 3 — Digital Parking Meter (RCA vs. CLA @ 100 MHz / 10 ns)

| Variant | LUTs | Slack (ns) | Notes |
| :--- | :---: | :---: | :--- |
| **RCA** (`+` operator -> `CARRY4`) | 33 | 4.131 | Maps directly to Artix-7 dedicated carry chain |
| **CLA** (`cla4` lookahead) | 34 | 4.3389 | General-purpose LUT routing for 10-bit width |

### Lab 4 — 60-Bit High-Speed Adders (@ 10 ns Constraint)

| Architecture | fMax (MHz) | LUTs | WNS @ 10 ns (ns) | Notes |
| :--- | :---: | :---: | :---: | :--- |
| **Carry Bypass Adder (CBA)** | 97.295 | 148 | -0.278 | Passes at 11 ns with **+0.161 ns WNS** |
| **Carry Select Adder (CSA)** | 138.045 | 115 | +2.756 | 15 uniform 4-bit stages |
| **Variable-Width CSA (VWCSA)** | 145.307 | 120 | +3.118 | 8 stages (widths 4..11), fastest architecture |

### Lab 5 — 8×8 Signed Multiplier (@ 10 ns Constraint)

| Metric | Value |
| :--- | :--- |
| **fMax** | **264.831 MHz** (+6.224 ns WNS) |
| **LUTs / FFs** | 71 LUTs / 148 FFs |
| **Carry / DSPs** | 18 `CARRY4` / 0 DSPs |
| **Latency** | 9 clock cycles (`IDLE` -> 8× `ITER` -> `DONE`) |

---

## Visual Highlights

| Lab 1 Board & Vivado | Lab 4 60-Bit Adder Waveforms | Lab 5 Signed Multiplier |
| :---: | :---: | :---: |
| ![Lab 1 Board](docs/assets/lab1_board_and_vivado.png) | ![Lab 4 Waveforms](docs/assets/lab4_top60_waveform.png) | ![Lab 5 Waveform](docs/assets/lab5_multiplier_waveform.png) |

---

## Running Simulations Locally (`iverilog`)

All projects can be compiled and simulated from the repository root with Icarus Verilog:

```bash
# Example: Lab 5 Signed Multiplier (core + board top)
iverilog -o /tmp/tb5_core.vvp \
  projects/8x8-signed-multiplier/rtl/multiplier_controller.v \
  projects/8x8-signed-multiplier/rtl/multiplier_datapath.v \
  projects/8x8-signed-multiplier/rtl/signed_multiplier.v \
  projects/8x8-signed-multiplier/tb/tb_signed_multiplier.v && vvp /tmp/tb5_core.vvp
```

See each project's `README.md` for full simulation commands, pinouts, and architectural notes.
