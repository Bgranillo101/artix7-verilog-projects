# Lab 4: 60-Bit High-Speed Adders (CBA, CSA, VWCSA)

Comparative RTL design and post-route timing/utilization study of three 60-bit adder architectures on the Digilent Nexys A7-100T (`xc7a100tcsg324-1`) in Vivado 2025.1.

## Architectures

- **Carry Bypass Adder (`rtl/cba.v`, `rtl/cba_top60.v`)**: 15 uniform 4-bit ripple stages with block propagate bypass muxes.
- **Carry Select Adder (`rtl/csa.v`, `rtl/csa_top60.v`)**: 15 uniform 4-bit stages computing `Cin=0` and `Cin=1` in parallel.
- **Variable-Width Carry Select Adder (`rtl/vwcsa.v`, `rtl/vwcsa_top60.v`)**: 8 stages with increasing widths (`4, 5, 6, 7, 8, 9, 10, 11` bits) to balance carry-chain delay against mux depth.
- **`rtl/adder_lib.v`**: Shared `full_adder`, `mux2`, and `rca` primitives for the 60-bit architectures.
- **`rtl/cba8_board.v`**: 8-bit board demonstration wrapper.

## Post-Route Benchmark Results (`xc7a100tcsg324-1`, 10 ns Constraint)

All 12 post-route timing, utilization, and worst-setup-path reports are archived in `reports/`.

| Design | Width | WNS @ 10 ns (ns) | Data Path Delay (ns) | Min Period (ns) | fMax (MHz) | LUTs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **CBA** | 60 | -0.278 *(+0.161 @ 11 ns)* | 10.223 | 10.278 | 97.295 | 148 |
| **CSA** | 60 | +2.756 | 7.189 | 7.244 | 138.045 | 115 |
| **VWCSA** | 60 | +3.118 | 6.736 | 6.882 | 145.307 | 120 |

## Simulation

```bash
# Registered 60-bit wrapper comparison (40 clocked checks)
iverilog -o /tmp/tb4_top60.vvp \
  projects/60bit-high-speed-adders/rtl/adder_lib.v \
  projects/60bit-high-speed-adders/rtl/cba.v \
  projects/60bit-high-speed-adders/rtl/csa.v \
  projects/60bit-high-speed-adders/rtl/vwcsa.v \
  projects/60bit-high-speed-adders/rtl/cba_top60.v \
  projects/60bit-high-speed-adders/rtl/csa_top60.v \
  projects/60bit-high-speed-adders/rtl/vwcsa_top60.v \
  projects/60bit-high-speed-adders/tb/tb_top60.v && vvp /tmp/tb4_top60.vvp
```

Individual width-sweeping testbenches `tb_cba.v`, `tb_csa.v`, and `tb_vwcsa.v` (510 tests per width across 6 widths) are also in `tb/`.

## Waveforms & Board Demo

![Lab 4 Top60 Waveform](../../docs/assets/lab4_top60_waveform.png)
![Lab 4 Board Demo](../../docs/assets/lab4_board_demo.png)
