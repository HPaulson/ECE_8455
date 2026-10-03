transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vcom -93 -work work {C:/Users/Hunter/Documents/HW4/HW4.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW4/Counter26b.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW4/Counter3b.vhd}

