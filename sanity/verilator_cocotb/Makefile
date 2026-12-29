# Build counter.sv with Verilator and run test_counter.py with cocotb
# Usage:  make           (run tests)
#         make WAVES = 1 (also generate a VCD waveform file, open it with GTKWave)
#         make clean       (clean up generated files)

SIM             ?= verilator # simulator
TOPLEVEL_LANG   ?= verilog # HDL 
VERILOG_SOURCES  = $(CURDIR)/counter.sv # source file
COCOTB_TOPLEVEL  = counter # top level
COCOTB_TEST_MODULES = test_counter #python test module

# WAVES=1: compile waveform tracing into the simulator and turn it on at run time.
#   COMPILE_ARGS -> passed to Verilator when it builds the model (--trace-fst = FST format,
#                   smaller than VCD; --trace-structs keeps packed structs readable)
#   SIM_ARGS     -> passed to the simulation executable (--trace = actually write the dump)
# A traced build is a different executable, so it gets its own build directory:
# switching between `make` and `make WAVES=1` then never reuses the wrong one.

ifeq ($(WAVES),1)
COMPILE_ARGS += --trace-fst --trace-structs
SIM_ARGS     += --trace
SIM_BUILD     = sim_build_waves
endif

include $(shell cocotb-config --makefiles)/Makefile.sim

# remove the files cocotb leaves next to the Makefile.
clean::
	rm -rf __pycache__ results.xml dump.fst dump.vcd sim_build_waves
