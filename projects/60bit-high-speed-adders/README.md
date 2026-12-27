# 60-Bit High-Speed Adders (CBA, CSA, VWCSA)

[← Back to Repository Root](../../README.md)

Comparative RTL design and post-route timing/utilization study of three 60-bit LUT-fabric adder architectures on the AMD Artix-7 (`xc7a100tcsg324-1`) in Vivado 2025.1, plus a `CARRY4` behavioral baseline (`behavioral_top60`) and an 8-bit board demo (`cba8_board`).

## Architectures

- **Carry Bypass Adder (`rtl/cba.v`, `rtl/cba_top60.v`)**: 15 uniform 4-bit ripple stages with block-propagate bypass muxes (tail-safe for any `N`).
- **Carry Select Adder (`rtl/csa.v`, `rtl/csa_top60.v`)**: 15 uniform 4-bit stages computing `Cin=0` and `Cin=1` in parallel.
- **Variable-Width Carry Select Adder (`rtl/vwcsa.v`, `rtl/vwcsa_top60.v`)**: 8 stages with increasing widths (`4, 5, 6, 7, 8, 9, 10, 11` bits) clamped to `N`.
- **Behavioral Baseline (`rtl/behavioral_top60.v`)**: Registered `A + B + Cin` mapped to Artix-7 hard `CARRY4` carry chains.
- **Shared Adder Primitives (`rtl/adder_lib.v` + [`../../common/rtl/full_adder.v`](../../common/rtl/full_adder.v))**: `mux2`, `rca`, and `full_adder`.
- **8-Bit Board Demo (`rtl/cba8_board.v`, `xdc/cba8_board.xdc`)**: Maps `SW[15:8]` + `SW[7:0]` to `LED[8:0]` (`LED[15:9]` tied `0`).

> **Note on OOC Benchmarking:** The 60-bit wrappers (`183` I/O pins) were synthesized out-of-context (`Bonded IOB = 0`, `CARRY4 = 0`, `182 FFs`) to isolate pure LUT-fabric carry topology tradeoffs without IOB routing bottlenecks.

## Post-Route Benchmark Results (`xc7a100tcsg324-1`, 10 ns Constraint)

All 12 post-route timing, utilization, and worst-setup-path reports are archived in `reports/`.

| Design | Width | WNS @ 10 ns (ns) | Data Path Delay (ns) | Min Period (ns) | fMax (MHz) | LUTs | FFs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **CBA (`cba60`)** | 60 | -0.278 *(+0.161 @ 11 ns)* | 10.223 | 10.278 | 97.295 | 148 | 182 |
| **CSA (`csa60`)** | 60 | +2.756 | 7.189 | 7.244 | 138.045 | 115 | 182 |
| **VWCSA (`vwcsa60`)** | 60 | +3.118 | 6.736 | 6.882 | 145.307 | 120 | 182 |

*(Note: `cba60_revised` reports `132 LUTs`, `10.784 ns` data path delay, `92.259 MHz` fMax under the 11 ns constraint due to relaxed router effort.)*

## Simulation

```bash
# Run all 5 self-checking testbenches (tb_cba, tb_csa, tb_vwcsa, tb_top60, tb_cba8_board)
make test-adders60
```

Or run `tb_top60` directly:

```bash
iverilog -Wall -g2005 -s tb_top60 -o /tmp/tb4_top60.vvp \
  common/rtl/full_adder.v \
  projects/60bit-high-speed-adders/rtl/adder_lib.v \
  projects/60bit-high-speed-adders/rtl/cba.v \
  projects/60bit-high-speed-adders/rtl/csa.v \
  projects/60bit-high-speed-adders/rtl/vwcsa.v \
  projects/60bit-high-speed-adders/rtl/cba_top60.v \
  projects/60bit-high-speed-adders/rtl/csa_top60.v \
  projects/60bit-high-speed-adders/rtl/vwcsa_top60.v \
  projects/60bit-high-speed-adders/rtl/behavioral_top60.v \
  projects/60bit-high-speed-adders/tb/tb_top60.v && vvp /tmp/tb4_top60.vvp
```

## Waveforms

![60-Bit Top60 Waveform](../../docs/assets/lab4_top60_waveform.png)
