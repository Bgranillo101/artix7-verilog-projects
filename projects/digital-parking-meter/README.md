# Lab 3: Digital Parking Meter

FSM + datapath digital parking meter with debounced button/switch inputs, 1-second countdown timer, overflow detection (`999` cap), and multiplexed 7-segment BCD display on the Digilent Nexys A7-100T (`xc7a100tcsg324-1`).

## Architecture & Shared IP

- **`rtl/parking_meter_top.v`**: Top-level integration (`ONE_SEC`, `REFRESH`, `DB` parameters).
- **`rtl/input_module.v`**: Uses [`common/rtl/debouncer.v`](../../common/rtl/debouncer.v) (`clk` port) and rising-edge pulse generators.
- **`rtl/controller.v`**: FSM handling idle flashing, 1-second decrement, button add, and 15-second preset load.
- **`rtl/datapath.v`** & **`rtl/cla4.v`**: 10-bit time counter (`0..999`) with `OFLOW` saturation flag and `parameter USE_CLA = 0` (`0` = RCA, `1` = `cla16`).
- **Display**: Uses [`common/rtl/bin2bcd.v`](../../common/rtl/bin2bcd.v) (double-dabble) and [`common/rtl/sevenseg.v`](../../common/rtl/sevenseg.v) (active-low 7-segment driver).

## Post-Route Area-Delay Tradeoff (@ 100 MHz)

| Adder Variant | LUTs | Slack (ns) |
| :--- | :---: | :---: |
| **RCA** | 33 | 4.131 |
| **CLA** | 34 | 4.3389 |

![Lab 3 Area Delay Tradeoff](../../docs/assets/lab3_area_delay_tradeoff.png)

## Pinout (`xdc/parking_meter_top.xdc`)

| Signal | Direction | Nexys A7 Pin(s) | Board Resource |
| :--- | :--- | :--- | :--- |
| `clk100Mhz` | Input | `E3` | 100 MHz Oscillator (`10.00 ns`) |
| `rst` | Input | `J15` | `SW[0]` |
| `sw` | Input | `L16` | `SW[1]` (15s preset) |
| `btn[0:3]` | Input | `P18, P17, M17, M18` | `BTND, BTNL, BTNR, BTNU` |
| `OFLOW` | Output | `H17` | `LED[0]` |
| `anode[7:0]` | Output | `J17, J18, T9, J14, P14, T14, K2, U13` | 7-seg anodes (active-low) |
| `cathode[7:1]` | Output | `L18, T11, P15, K13, K16, R10, T10` | `CG..CA` (active-low) |
| `DP` | Output | `H15` | Decimal point (active-low) |

## Simulation

```bash
# Full top-level testbench
iverilog -o /tmp/tb3_top.vvp \
  common/rtl/debouncer.v common/rtl/bin2bcd.v common/rtl/sevenseg.v \
  projects/digital-parking-meter/rtl/*.v \
  projects/digital-parking-meter/tb/tb_top.v && vvp /tmp/tb3_top.vvp
```

Unit testbenches `tb_controller.v`, `tb_datapath.v`, `tb_input.v`, and `tb_output.v` are also in `tb/`.
