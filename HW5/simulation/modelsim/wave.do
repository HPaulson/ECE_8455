onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /hw5/CLOCK_50
add wave -noupdate /hw5/clk_2Hz
add wave -noupdate /hw5/KEY
add wave -noupdate /hw5/SW
add wave -noupdate /hw5/morse_signals
add wave -noupdate /hw5/morse_length
add wave -noupdate /hw5/flashes_left
add wave -noupdate /hw5/next_signal
add wave -noupdate /hw5/load_en
add wave -noupdate /hw5/morse_reg_q
add wave -noupdate /hw5/state
add wave -noupdate /hw5/LEDR(0)
add wave -noupdate /hw5/next_signal
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 7} {15405827 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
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
WaveRestoreZoom {0 ps} {21 us}
