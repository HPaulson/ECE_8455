transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -sv -work work +incdir+C:/Users/Hunter/Documents/lib {C:/Users/Hunter/Documents/lib/ModKCounter.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/lib {C:/Users/Hunter/Documents/lib/ClockDiv.sv}
vcom -93 -work work {C:/Users/Hunter/Documents/HW5/HW5.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW5/ShiftReg.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW5/Counter3b.vhd}

