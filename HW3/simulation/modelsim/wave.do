onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /main/Increment
add wave -noupdate /main/Reset
add wave -noupdate -radix decimal /main/Count_Binary
add wave -noupdate /main/Count_7Seg
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
configure wave -namecolwidth 156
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
WaveRestoreZoom {24364878 ps} {25033428 ps}
