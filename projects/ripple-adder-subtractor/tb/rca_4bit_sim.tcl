# Commands were ran through TCL command line
restart

# Test 1: 0 + 0 + 0 = 0      -> Sum = 0000, Cout = 0
add_force A -radix bin {0000 0ns}
add_force B -radix bin {0000 0ns}
add_force Cin {0 0ns}
run 10 ns

# Test 2: 3 + 5 + 0 = 8      -> Sum = 1000, Cout = 0
add_force A -radix bin {0011 0ns}
add_force B -radix bin {0101 0ns}
add_force Cin {0 0ns}
run 10 ns

# Test 3: 15 + 1 + 0 = 16    -> Sum = 0000, Cout = 1 (overflow past 4 bits)
add_force A -radix bin {1111 0ns}
add_force B -radix bin {0001 0ns}
add_force Cin {0 0ns}
run 10 ns

# Test 4: 10 + 5 + 1 = 16    -> Sum = 0000, Cout = 1
add_force A -radix bin {1010 0ns}
add_force B -radix bin {0101 0ns}
add_force Cin {1 0ns}
run 10 ns

# Test 5: 15 + 15 + 1 = 31   -> Sum = 1111, Cout = 1
add_force A -radix bin {1111 0ns}
add_force B -radix bin {1111 0ns}
add_force Cin {1 0ns}
run 10 ns