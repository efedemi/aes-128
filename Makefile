# AES-128 core — simulation shortcuts
SRC := rtl/aes128.sv tb/aes128_tb.sv

sim:          ## Compile + run against the NIST FIPS-197 vectors
	iverilog -g2012 -o sim.out $(SRC)
	vvp sim.out

wave: sim     ## Run, then open waveforms in GTKWave
	gtkwave aes128.vcd

clean:
	rm -f sim.out *.vcd *.log

.PHONY: sim wave clean
