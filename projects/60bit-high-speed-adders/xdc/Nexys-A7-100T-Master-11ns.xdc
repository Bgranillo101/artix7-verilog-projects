## Out-of-Context (OOC) 11 ns Clock Constraint (50% duty cycle) for 60-bit Adder Benchmarks
## Target: cba_top60, csa_top60, vwcsa_top60, behavioral_top60 (xc7a100tcsg324-1)

create_clock -name sys_clk_pin -period 11.000 -waveform {0.000 5.500} [get_ports { clk }]
