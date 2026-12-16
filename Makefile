# Simulate the 8-bit ALU with Icarus Verilog.
# On Windows Git Bash, use scripts/sim.sh if you do not have make.

IVERILOG ?= iverilog
VVP      ?= vvp
OUT       = build/alu_tb.vvp

.PHONY: all sim clean

all: sim

sim: $(OUT)
	$(VVP) $(OUT)

$(OUT): rtl/alu.v tb/alu_tb.v
	mkdir -p build
	$(IVERILOG) -g2012 -o $(OUT) tb/alu_tb.v rtl/alu.v

clean:
	rm -rf build
