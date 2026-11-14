"""cocotb sanity test for counter.sv
cocotb runs this Python code alongside the simulator : 
`dut`is a handle on the top-level SystemVerilog module, 
and each `await`lets simulated time move.
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, ReadOnly

@cocotb.test()
async def counts_when_enabled(dut):
    # 10 ns period clock, running in the background the whole test
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    
    # Reset for two clock cycles
    dut.rst.value = 1
    dut.en.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.rst.value = 0
    
    # Enable for 5 clock cycles -> count should be 5
    dut.en.value = 1
    for _ in range(5):
        await RisingEdge(dut.clk)
    await ReadOnly()
    assert dut.count.value == 5, f"expected 5, got count = {int(dut.count.value)}"
    
@cocotb.test()
async def wraps_around(dut):
    """An 8-bit counter should wrap around to 0 after 255"""
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    
    dut.rst.value = 1
    dut.en.value = 0
    await RisingEdge(dut.clk)
    
    dut.rst.value = 0
    dut.en.value = 1
    
    for _ in range(256):
        await RisingEdge(dut.clk)
    await ReadOnly()
    assert dut.count.value == 0, f"expected 0, got count = {int(dut.count.value)}"
    