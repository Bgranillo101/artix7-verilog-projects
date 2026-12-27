## Out-of-Context (OOC) 10 ns Clock Constraint for 60-bit Adder Benchmarks
## Target: cba_top60, csa_top60, vwcsa_top60, behavioral_top60 (xc7a100tcsg324-1)

create_clock -name sys_clk_pin -period 10.000 -waveform {0.000 5.000} [get_ports { clk }]
