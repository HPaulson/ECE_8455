onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /hw4/CLOCK_50
add wave -noupdate -radix hexadecimal /hw4/HEX0
add wave -noupdate -radix hexadecimal /hw4/HEX1
add wave -noupdate -radix hexadecimal /hw4/HEX2
add wave -noupdate -radix hexadecimal /hw4/HEX3
add wave -noupdate -radix hexadecimal /hw4/HEX4
add wave -noupdate -radix hexadecimal /hw4/HEX5
add wave -noupdate /hw4/clk_1Hz
add wave -noupdate -radix unsigned /hw4/clock_cycle_count
add wave -noupdate /hw4/clock_cycle_reset
add wave -noupdate /hw4/pause
add wave -noupdate /hw4/state
add wave -noupdate /hw4/state_reset
add wave -noupdate /hw4/KEY(3)
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{No 1Hz clock because KEY3 pressed} {189384 ps} 1}
quietly wave cursor active 1
configure wave -namecolwidth 307
configure wave -valuecolwidth 107
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ps} {1050016 ps}
