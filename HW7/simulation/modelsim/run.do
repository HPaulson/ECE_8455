restart -f
delete wave *
do wave.do

force {clk} 0 0ns, 1 10ns -repeat 20ns
force {reset} 1 0ns, 0 45ns
force {data_in} 16#00AA 0ns
force {wr} 0 0ns, 1 100ns, 0 2000us, 1 4300us, 0 4300100ns
force {rd} 0 0ns, 1 2100us, 0 4200us, 1 4400us, 0 4400100ns

run 4500us