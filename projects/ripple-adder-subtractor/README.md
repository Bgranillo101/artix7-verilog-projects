# Lab 2: 4-Bit Ripple-Carry Adder & Subtractor

Structural 4-bit ripple-carry adder (`rca_4bit`) and 4-bit ripple-borrow subtractor (`subtractor_4bit`) targeting the Digilent Nexys A7-100T (`xc7a100tcsg324-1`).

## Architecture & Shared IP

- `rca_4bit.v` instantiates four `full_adder` blocks from [`common/rtl/full_adder.v`](../../common/rtl/full_adder.v).
- `subtractor_4bit.v` instantiates four `full_subtractor` blocks (`rtl/full_subtractor.v`).

## Pinout (`xdc/rca_4bit.xdc`, `xdc/subtractor_4bit.xdc`)

| Signal | Direction | Nexys A7 Pins | Board Resource |
| :--- | :--- | :--- | :--- |
| `B[3:0]` | Input | `R15, M13, L16, J15` | `SW[3:0]` |
| `A[3:0]` | Input | `R13, U18, T18, R17` | `SW[7:4]` |
| `Cin` / `Bin` | Input | `T8` (`LVCMOS18`) | `SW[8]` |
| `Sum[3:0]` / `Diff[3:0]` | Output | `N14, J13, K15, H17` | `LED[3:0]` |
| `Cout` / `Bout` | Output | `R18` | `LED[4]` |

## Simulation

Both modules include exhaustive 512-vector self-checking testbenches (`16 × 16 × 2` combinations):

```bash
# 4-bit Ripple-Carry Adder
iverilog -o /tmp/tb_rca.vvp \
  common/rtl/full_adder.v \
  projects/ripple-adder-subtractor/rtl/rca_4bit.v \
  projects/ripple-adder-subtractor/tb/tb_rca_4bit.v && vvp /tmp/tb_rca.vvp

# 4-bit Subtractor
iverilog -o /tmp/tb_sub.vvp \
  projects/ripple-adder-subtractor/rtl/full_subtractor.v \
  projects/ripple-adder-subtractor/rtl/subtractor_4bit.v \
  projects/ripple-adder-subtractor/tb/tb_subtractor_4bit.v && vvp /tmp/tb_sub.vvp
```

Vivado TCL scripts (`tb/rca_4bit_sim.tcl`, `tb/subtractor_4bit_sim.tcl`) are also included.

## Waveforms & Board Demo

![Lab 2 RCA Waveform](../../docs/assets/lab2_rca_waveform.png)
![Lab 2 Board Demo](../../docs/assets/lab2_board_demo.png)
