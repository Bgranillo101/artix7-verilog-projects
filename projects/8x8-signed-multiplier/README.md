# Lab 5: 8×8 Signed Shift-and-Add Multiplier

8×8 two's-complement signed multiplier using a single shared 16-bit accumulation adder, 3-state ASM controller, and zero DSP slices on the Digilent Nexys A7-100T (`xc7a100tcsg324-1`).

## Architecture & Shared IP

- **`rtl/multiplier_datapath.v`**: Magnitude conversion (`-128` -> `+128` via 9-bit sign-extended negation), 16-bit `M` left-shifter, 8-bit `Q` right-shifter, shared `ACC + M` adder, and final two's-complement sign restoration.
- **`rtl/multiplier_controller.v`**: 3-state FSM (`IDLE`, `ITER`, `DONE`) with 9-cycle latency (`E0` load, `E1..E8` iterate, `E9` store `P` and assert sticky `done_flag`).
- **`rtl/signed_multiplier.v`**: Structural core wiring controller and datapath.
- **`rtl/multiplier_board_top.v`**: Board wrapper with 4-cycle power-on reset (`por_sr`), 2-FF switch synchronizers, and [`common/rtl/debouncer.v`](../../common/rtl/debouncer.v) (`clk` port) + rising-edge pulse detector on `BTNC`.

## Post-Route FPGA Results (@ 10 ns Constraint)

| Metric | Value |
| :--- | :--- |
| **fMax** | **264.831 MHz** (+6.224 ns WNS) |
| **LUTs / FFs** | 71 LUTs / 148 FFs |
| **Carry / DSPs** | 18 `CARRY4` / 0 DSPs |
| **Latency** | 9 clock cycles |

## Pinout (`xdc/Nexys-A7-100T-Master.xdc`)

| Signal | Direction | Nexys A7 Resource |
| :--- | :--- | :--- |
| `CLK100MHZ` | Input | `E3` (100 MHz, `10.00 ns`) |
| `SW[15:8]` | Input | Multiplicand `A` (`SW[9:8]` use `LVCMOS18`) |
| `SW[7:0]` | Input | Multiplier `B` |
| `BTNC` | Input | Start (`N17`) |
| `BTNU` | Input | Synchronous Reset (`M18`) |
| `LED[15:0]` | Output | Signed 16-bit Product `P` |
| `LED16_R` / `LED16_G` | Output | `busy` (`N15`) / `done_flag` (`M16`) |

## Simulation

```bash
# Core testbench (266 operations: directed, set pairs, 200 random, protocol & reset)
iverilog -o /tmp/tb5_core.vvp \
  projects/8x8-signed-multiplier/rtl/multiplier_controller.v \
  projects/8x8-signed-multiplier/rtl/multiplier_datapath.v \
  projects/8x8-signed-multiplier/rtl/signed_multiplier.v \
  projects/8x8-signed-multiplier/tb/tb_signed_multiplier.v && vvp /tmp/tb5_core.vvp

# Board-top testbench (12 checks with bouncing buttons & POR)
iverilog -o /tmp/tb5_top.vvp \
  common/rtl/debouncer.v \
  projects/8x8-signed-multiplier/rtl/multiplier_controller.v \
  projects/8x8-signed-multiplier/rtl/multiplier_datapath.v \
  projects/8x8-signed-multiplier/rtl/signed_multiplier.v \
  projects/8x8-signed-multiplier/rtl/multiplier_board_top.v \
  projects/8x8-signed-multiplier/tb/tb_board_top.v && vvp /tmp/tb5_top.vvp
```

## Waveforms & Board Verification

![Lab 5 Multiplier Waveform](../../docs/assets/lab5_multiplier_waveform.png)
![Lab 5 Board Demo](../../docs/assets/lab5_board_demo.png)
