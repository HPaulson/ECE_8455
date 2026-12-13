transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vcom -93 -work work {C:/Users/Hunter/Documents/HW7/AudioPLL.vho}
vlib AudioPLL
vmap AudioPLL AudioPLL
vlog -vlog01compat -work AudioPLL +incdir+C:/Users/Hunter/Documents/HW7/AudioPLL {C:/Users/Hunter/Documents/HW7/AudioPLL/AudioPLL_0002.v}
vcom -93 -work work {C:/Users/Hunter/Documents/HW7/i2c.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW7/BlockMemory.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW7/Counter17b.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW7/Audio.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW7/circular_FIFO.vhd}
vcom -93 -work work {C:/Users/Hunter/Documents/HW7/Echo_Test.vhd}

