transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vcom -93 -work work {C:/Users/Hunter/Documents/HW3/Main.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW3/seven_led.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW3/binary_to_bcd.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW3/Counter.vhd}

