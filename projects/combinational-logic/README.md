# Lab 1: Combinational Logic (`FourFunctions`)

Four-output combinational logic circuit implemented on the Digilent Nexys A7-100T (`xc7a100tcsg324-1`).

## Boolean Equations

- `O1 = (A & C) | (~A & B)`
- `O2 = (A & ~B) | (A & C)`
- `O3 = ~(A & B) | C`
- `O4 = ~B & ~C`

## Pinout (`xdc/FourFunctions.xdc`)

| Signal | Direction | Nexys A7 Pin | Board Resource |
| :--- | :--- | :--- | :--- |
| `A` | Input | `J15` | `SW[0]` |
| `B` | Input | `L16` | `SW[1]` |
| `C` | Input | `M13` | `SW[2]` |
| `O1` | Output | `H17` | `LED[0]` |
| `O2` | Output | `K15` | `LED[1]` |
| `O3` | Output | `J13` | `LED[2]` |
| `O4` | Output | `N14` | `LED[3]` |

## Simulation

Run the exhaustive 8-vector self-checking testbench with `iverilog`:

```bash
iverilog -o /tmp/tb_ff.vvp \
  projects/combinational-logic/rtl/FourFunctions.v \
  projects/combinational-logic/tb/tb_FourFunctions.v && vvp /tmp/tb_ff.vvp
```

For Vivado simulator, source `tb/FourFunctions_sim.tcl`.

## Hardware Verification

![Lab 1 Board and Vivado](../../docs/assets/lab1_board_and_vivado.png)
