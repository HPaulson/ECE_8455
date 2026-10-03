onerror {resume}
quietly virtual signal -install /HW6 { (context /HW6 )&{LEDR[0] , LEDR[1] , LEDR[2] , LEDR[3] , LEDR[4] , LEDR[5] , LEDR[6] , LEDR[7] }} Count
quietly virtual signal -install /HW6 { (concat_range (0 to 7) )( (context /HW6 )&{LEDR[0] , LEDR[1] , LEDR[2] , LEDR[3] , LEDR[4] , LEDR[5] , LEDR[6] , LEDR[7] } )} Count001
quietly virtual signal -install /HW6 { /HW6/LEDR[7:0]} Count002
quietly WaveActivateNextPane {} 0
add wave -noupdate {/HW6/KEY[0]}
add wave -noupdate {/HW6/KEY[1]}
add wave -noupdate -radix decimal /HW6/Count002
add wave -noupdate {/HW6/LEDR[9]}
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {305120 ps} 1} {{Cursor 2} {404695 ps} 1}
quietly wave cursor active 2
configure wave -namecolwidth 121
configure wave -valuecolwidth 40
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
WaveRestoreZoom {244982 ps} {507482 ps}
