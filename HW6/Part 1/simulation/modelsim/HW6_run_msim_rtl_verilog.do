transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -sv -work work +incdir+C:/Users/Hunter/Documents/HW6 {C:/Users/Hunter/Documents/HW6/HW6.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/HW6 {C:/Users/Hunter/Documents/HW6/ModKCounter.sv}

