DESIGN_SRCS := $(wildcard src/des/*.v)
TB_SRCS := $(wildcard src/tb/*.v)
OUT := sim/simv

.PHONY: build run wave clean

build:
	iverilog -g2012 -o $(OUT) $(DESIGN_SRCS) $(TB_SRCS)

run: build
	vvp $(OUT);
	mv output_results_part*.txt sim/

wave: run
	vcd_file=$$(ls -1t sim/*.vcd 2>/dev/null | head -n 1); \
	if [ -z "$$vcd_file" ]; then \
		echo "No VCD found in sim/."; \
		exit 1; \
	fi; \
	gtkwave "$$vcd_file"

clean:
	rm -f $(OUT) sim/*.vcd