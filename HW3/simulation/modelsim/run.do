add wave -ports /main/*

force Increment 0 0ns, 1 20ns -repeat 40ns
force Reset 0 0ns, 1 1000ns, 0 1010ns

run 5000ns