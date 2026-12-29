"""cocotb sanity test for counter.sv
cocotb runs this Python code alongside the simulator : 

`dut`is a handle on the top-level SystemVerilog module, 
and each `await`lets simulated time move.
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, ReadOnly

# Test 1 : count from 0 to 5
@cocotb.test()
async def counts_when_enabled(dut):
    # 10 ns period clock, running in the background the whole test
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    
    # Reset for two clock cycles
    dut.reset.value = 1
    dut.enable.value = 0
    await RisingEdge(dut.clk) # 1st rising edge
    await RisingEdge(dut.clk) # 2nd rising edge
    dut.reset.value = 0    
    # Enable for 5 clock cycles -> count should be 5
    dut.enable.value = 1
    for _ in range(5):
        await RisingEdge(dut.clk) # wait 5 rising edges / clk cycles
    await ReadOnly() # wait for every signal to be stable before read
    assert dut.count.value == 5, f"expected 5, got count = {int(dut.count.value)}"

# Test 2 : check that the counter wrap back to 0 after 255 (width = 8)
@cocotb.test()
async def wraps_around(dut):
    """An 8-bit counter should wrap around to 0 after 255"""
    # clock
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start()) 
    
    # reset ON for 1 cycle
    dut.reset.value = 1  
    dut.enable.value = 0
    await RisingEdge(dut.clk)
    
    # reset OFF
    dut.reset.value = 0
    dut.enable.value = 1
    
    # wait 256 cycles
    for _ in range(256):
        await RisingEdge(dut.clk)
    
    # wait stabilization
    await ReadOnly()
    
    # check if it wraps around
    assert dut.count.value == 0, f"expected 0, got count = {int(dut.count.value)}"
    