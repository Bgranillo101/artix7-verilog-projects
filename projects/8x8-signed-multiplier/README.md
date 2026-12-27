# 8×8 Signed Shift-and-Add Multiplier

[← Back to Repository Root](../../README.md)

8×8 two's-complement signed multiplier using a 16-bit accumulation adder (`ACC + M`), 16-bit sign-restore incrementer, 3-state ASM controller, and zero DSP slices on the Digilent Nexys A7-100T (`xc7a100tcsg324-1`).

## Architecture & Shared IP

- **`rtl/multiplier_datapath.v`**: Unsigned magnitude conversion (`-128` → `8'h80`), 16-bit `M` left-shifter, 8-bit `Q` right-shifter, 16-bit `ACC + M` accumulation adder, and two's-complement sign restoration.
- **`rtl/multiplier_controller.v`**: 3-state FSM (`IDLE`, `ITER`, `DONE`) with **9 busy cycles** (`10` rising edges start-to-done: `E0` load, `E1..E8` iterate, `E9` store `P` and assert sticky `done_flag`).
- **`rtl/signed_multiplier.v`**: Structural core wiring controller and datapath.
- **`rtl/multiplier_board_top.v`**: Board wrapper with 4-cycle power-on reset (`por_sr`), 2-FF `ASYNC_REG` switch synchronizers, and [`common/rtl/debouncer.v`](../../common/rtl/debouncer.v) + rising-edge pulse detector on `BTNC`.

## Post-Route FPGA Results (@ 10 ns Constraint)

| Metric | Value |
| :--- | :--- |
| **fMax** | **264.831 MHz** (`+6.224 ns` WNS) |
| **LUTs / Total FFs** | 71 LUTs / 148 FFs (core + I/O sync/debounce) |
| **Carry / DSPs** | 18 `CARRY4` / 0 DSPs |
| **Latency** | 9 busy cycles (10 rising edges start-to-done) |

## Pinout (`xdc/Nexys-A7-100T-Master.xdc`)

| Signal | Direction | Nexys A7 Resource |
| :--- | :--- | :--- |
| `CLK100MHZ` | Input | `E3` (100 MHz, `10.00 ns`) |
| `SW[15:8]` | Input | Multiplicand `A` (`SW[9:8]` use `LVCMOS18`) |
| `SW[7:0]` | Input | Multiplier `B` |
| `BTNC` | Input | Start (`N17`) |
| `BTNU` | Input | Synchronous Reset (`M18`) |
| `LED[15:0]` | Output | Signed 16-bit Product `P` |
| `LED16_R` / `LED16_G` / `LED16_B` | Output | `busy` (`N15`) / `done_flag` (`M16`) / unused `1'b0` (`R12`) |

## Simulation

```bash
# Run core (266 ops) and board-top (12 bouncing-button checks) testbenches
make test-multiplier
```

## Waveforms

![Multiplier Waveform](../../docs/assets/lab5_multiplier_waveform.png)
