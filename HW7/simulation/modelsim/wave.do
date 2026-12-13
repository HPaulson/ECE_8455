onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /circular_fifo/clk
add wave -noupdate /circular_fifo/reset
add wave -noupdate /circular_fifo/wr
add wave -noupdate /circular_fifo/rd
add wave -noupdate -radix hexadecimal /circular_fifo/data_in
add wave -noupdate -radix hexadecimal /circular_fifo/data_out
add wave -noupdate /circular_fifo/full
add wave -noupdate /circular_fifo/empty
add wave -noupdate -radix unsigned /circular_fifo/wr_ptr
add wave -noupdate -radix unsigned /circular_fifo/rd_ptr
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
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
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {1 ns}
