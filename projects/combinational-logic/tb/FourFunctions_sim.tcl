# Vivado simulation TCL script for FourFunctions (exhaustive 8-vector sweep)
restart

add_force A {0 0ns}
add_force B {0 0ns}
add_force C {0 0ns}
run 10 ns

add_force C {1 0ns}
run 10 ns

add_force B {1 0ns}
add_force C {0 0ns}
run 10 ns

add_force C {1 0ns}
run 10 ns

add_force A {1 0ns}
add_force B {0 0ns}
add_force C {0 0ns}
run 10 ns

add_force C {1 0ns}
run 10 ns

add_force B {1 0ns}
add_force C {0 0ns}
run 10 ns

add_force C {1 0ns}
run 10 ns
