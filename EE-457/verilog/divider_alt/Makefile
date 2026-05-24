# Makefile to build and run the div example with Icarus Verilog and Verilator (Linux)

SHELL := /bin/bash

IVERILOG ?= iverilog
VVP      ?= vvp
VERILATOR?= verilator

SIM_IVER = tb_div
SIM_VLT  = sim_verilator

VERILOG_SRCS = div.v tb_div.sv

.PHONY: all iverilog run-iverilog verilator run-verilator clean

all: sim

#########################
# Icarus Verilog target
#########################
$(SIM_IVER): $(VERILOG_SRCS)
	$(IVERILOG) -g2012 -o $(SIM_IVER) $(VERILOG_SRCS)

iverilog: $(SIM_IVER)

sim: iverilog
	$(VVP) $(SIM_IVER)

# Headless GTKWave export (requires Xvfb + gtkwave + imagemagick/xwd)
view-headless: run-iverilog
	bash scripts/headless_gtkwave.sh tb_div.vcd tb_div.png

view-headless-verilator: run-verilator
	bash scripts/headless_gtkwave.sh verilator.vcd verilator.png

# SVG export (fully headless, no gtkwave required)
view-svg: run-iverilog
	python3 scripts/vcd2svg.py tb_div.vcd tb_div.svg
	# prefer rsvg-convert for vector->pdf, fallback to imagemagick
	if command -v rsvg-convert >/dev/null 2>&1; then \
		rsvg-convert -f pdf -o tb_div.pdf tb_div.svg; \
	elif command -v inkscape >/dev/null 2>&1; then \
		inkscape --export-type=pdf --export-filename=tb_div.pdf tb_div.svg; \
	elif command -v convert >/dev/null 2>&1; then \
		convert tb_div.svg tb_div.pdf; \
	else \
		echo "No SVG->PDF converter found; SVG saved as tb_div.svg"; \
	fi

view-svg-png: run-iverilog
	python3 scripts/vcd2svg.py tb_div.vcd tb_div.svg
	if command -v convert >/dev/null 2>&1; then \
		convert tb_div.svg tb_div.png; \
	else \
		echo "ImageMagick convert not found; SVG saved as tb_div.svg"; \
	fi

#########################
# Verilator target
#########################
# This target uses Verilator to compile the design into a native executable
# Uses --build (available in modern Verilator) to run the compile step automatically.
verilator: $(VERILOG_SRCS) sim_main.cpp
	$(VERILATOR) --cc --exe -sv --build -o $(SIM_VLT) $(VERILOG_SRCS) sim_main.cpp

run-verilator: verilator
	./$(SIM_VLT)

#########################
# Clean
#########################
clean:
	rm -rf $(SIM_IVER) $(SIM_VLT) tb_div.vcd verilator.vcd obj_dir *.o
