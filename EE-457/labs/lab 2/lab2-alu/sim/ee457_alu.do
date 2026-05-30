
# min_max_finder_part1.do

vlib work
vlog +acc  "../src/des/ee457_alu.v"
vlog +acc  "../src/tb/ee457_alu_tb.v"
vsim -novopt -t 1ps -lib work ee457_alu_tb
do {wave.do}
view wave
view structure
view signals
log -r *
run 1000ns
WaveRestoreZoom {0 ps} {200 ns}
