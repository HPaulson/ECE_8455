transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Main/ip {C:/Users/Hunter/Documents/TrafficController/src/Main/ip/PLL.vo}
vlib PLL
vmap PLL PLL
vlog -vlog01compat -work PLL +incdir+C:/Users/Hunter/Documents/TrafficController/src/Main/ip {C:/Users/Hunter/Documents/TrafficController/src/Main/ip/PLL.v}
vlog -vlog01compat -work PLL +incdir+C:/Users/Hunter/Documents/TrafficController/src/Main/ip/PLL {C:/Users/Hunter/Documents/TrafficController/src/Main/ip/PLL/PLL_0002.v}
vlog -vlog01compat -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Renderer/ip {C:/Users/Hunter/Documents/TrafficController/src/Renderer/ip/VGA_ROM_0.v}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Renderer {C:/Users/Hunter/Documents/TrafficController/src/Renderer/BackgroundImage.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Types {C:/Users/Hunter/Documents/TrafficController/src/Types/types.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Simulator {C:/Users/Hunter/Documents/TrafficController/src/Simulator/Timer.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Generator {C:/Users/Hunter/Documents/TrafficController/src/Generator/TrafficGenerator.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Renderer {C:/Users/Hunter/Documents/TrafficController/src/Renderer/EntityOverlay.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Renderer {C:/Users/Hunter/Documents/TrafficController/src/Renderer/SignalOverlay.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Controller {C:/Users/Hunter/Documents/TrafficController/src/Controller/GreenMachine.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Simulator {C:/Users/Hunter/Documents/TrafficController/src/Simulator/Simulator.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Renderer {C:/Users/Hunter/Documents/TrafficController/src/Renderer/Renderer.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Controller {C:/Users/Hunter/Documents/TrafficController/src/Controller/Controller.sv}
vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/src/Main {C:/Users/Hunter/Documents/TrafficController/src/Main/Main.sv}

vlog -sv -work work +incdir+C:/Users/Hunter/Documents/TrafficController/tb {C:/Users/Hunter/Documents/TrafficController/tb/MainImageTB.sv}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cyclonev_ver -L cyclonev_hssi_ver -L cyclonev_pcie_hip_ver -L rtl_work -L work -L PLL -voptargs="+acc"  MainImageTB

add wave *
view structure
view signals
run -all
