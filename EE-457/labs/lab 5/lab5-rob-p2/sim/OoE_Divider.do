
# OoE_Divider.do

vlib work
vlog +acc  "../src/des/Single_div.v"  
vlog +acc  "../src/des/OoE_Divider.v"  
vlog +acc  "../src/tb/OoE_Divider_tb.v" 

vsim -novopt -t 1ps -lib work OoE_Divider_tb
do {OoE_Divider_wave.do}
view wave
view structure
view signals
log -r *
run 3us
WaveRestoreZoom {0 ps} {500 ns}
