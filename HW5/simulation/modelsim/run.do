restart -f
delete wave *
do wave.do

force CLOCK_50 0 0ns, 1 10ns -repeat 20ns
force SW 000 0ns, 111 6300ns
force KEY 11 0ns, 10 100ns, 11 200ns, 01 300ns, 11 1300ns, 10 6400ns, 11 6500ns, 01 6600ns, 11 7600ns
run 13000ns
