# Digital Parking Meter

[← Back to Repository Root](../../README.md)

FSM + datapath digital parking meter with 2-FF synchronized reset, debounced button/switch inputs, 1-second countdown timer, overflow saturation (`999` cap), and multiplexed 3-digit 7-segment BCD display on the Digilent Nexys A7-100T (`xc7a100tcsg324-1`).

## Architecture & Shared IP

- **`rtl/parking_meter_top.v`**: Top-level integration (`ONE_SEC`, `REFRESH`, `DB`, `USE_CLA` parameters) with 2-FF `rst_sync` bridge.
- **`rtl/input_module.v`**: Uses [`common/rtl/debouncer.v`](../../common/rtl/debouncer.v) (`clk` port) and rising-edge pulse generators.
- **`rtl/controller.v`**: FSM (`EXPIRED` / `RUN`) handling idle flashing, 1-second decrement, button add, and 15-second preset load (`add_en` > `load15` > `dec_en`).
- **`rtl/datapath.v`** & **`rtl/cla4.v`**: 10-bit time counter (`0..999`) with `OFLOW` saturation flag (clears on next `dec_en` or `load15`) and `parameter USE_CLA = 0` (`0` = RCA, `1` = `cla16`). Priority-encodes simultaneous buttons (`btn[3]` > `btn[2]` > `btn[1]` > `btn[0]`).
- **Display**: Uses [`common/rtl/bin2bcd.v`](../../common/rtl/bin2bcd.v) (double-dabble) and [`common/rtl/sevenseg.v`](../../common/rtl/sevenseg.v) (active-low 7-segment driver; `anode[7:3]` remain off).

## Post-Route Area-Delay Tradeoff (@ 100 MHz)

| Adder Variant | LUTs | Slack (ns) |
| :--- | :---: | :---: |
| **RCA (`USE_CLA=0`)** | 33 | 4.131 |
| **CLA (`USE_CLA=1`)** | 34 | 4.339 |

## Pinout (`xdc/parking_meter_top.xdc`)

| Signal | Direction | Nexys A7 Pin(s) | Board Resource |
| :--- | :--- | :--- | :--- |
| `clk100Mhz` | Input | `E3` | 100 MHz Oscillator (`10.00 ns`) |
| `rst` | Input | `J15` | `SW[0]` |
| `sw` | Input | `L16` | `SW[1]` (15s preset) |
| `btn[0:3]` | Input | `P18, P17, M17, M18` | `BTND (+30s), BTNL (+120s), BTNR (+180s), BTNU (+300s)` |
| `OFLOW` | Output | `H17` | `LED[0]` |
| `anode[7:0]` | Output | `J17, J18, T9, J14, P14, T14, K2, U13` | 7-seg anodes (active-low) |
| `cathode[7:1]` | Output | `L18, T11, P15, K13, K16, R10, T10` | `CG..CA` (active-low) |
| `DP` | Output | `H15` | Decimal point (active-low) |

## Simulation

```bash
# Run all 5 self-checking testbenches (including RCA & CLA top-level parity)
make test-parking-meter
```
