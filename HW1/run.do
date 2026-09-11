restart -f
delete wave *
add wave -position insertpoint sim:/HQ1/CLK
add wave -position insertpoint sim:/HQ1/CLR
add wave -position insertpoint sim:/HQ1/Q
force -freeze sim:/HQ1/CLK 0 0ns, 1 10ns -r 20ns
force -freeze sim:/HQ1/CLR 0 0ns, 1 40ns
run 500 ns
wave zoom full
