# Commands were ran through TCL command line
restart

# Test 1: 9 - 3 - 1 = 5   -> Diff = 0101, Bout = 0
add_force A -radix bin {1001 0ns}
add_force B -radix bin {0011 0ns}
add_force Bin {1 0ns}
run 10 ns

# Test 2: 3 - 6 - 1 = -4  -> Diff = 1100, Bout = 1 (borrow out)
add_force A -radix bin {0011 0ns}
add_force B -radix bin {0110 0ns}
add_force Bin {1 0ns}
run 10 ns

# Test 3: 15 - 1 - 0 = 14 -> Diff = 1110, Bout = 0
add_force A -radix bin {1111 0ns}
add_force B -radix bin {0001 0ns}
add_force Bin {0 0ns}
run 10 ns