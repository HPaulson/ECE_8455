restart -f
delete wave *
do wave.do

force {KEY(1)} 1 0ns, 0 10ns -repeat 20ns
force {KEY(0)} 0 0ns, 1 305ns, 0 405ns, 1 505ns
run 1.5us