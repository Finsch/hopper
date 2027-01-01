# RV32I CPU — from scratch

Building a **rv32i core from scratch** using SystemVerilog, verified with Verilator + cocotb, and targeted for FPGA implementation. 

This is a learning project. Each step is documented (rather chaotically) in the [journal de bord](docs/99-journal-de-bord.md).


## Achievements. 🎯

0. [x] **Step 0 — Toolchain setup** (29/12/26)
    - WSL2, Verilator, cocotb, RISC-V GCC
    - Basic sanity checks 
    see [toolchain setup guide](docs/00-toolchain-setup.md)  


## **Live todo list**. ⌛
 
- [ ] **Step 1 — RV32I ISA** (pen and paper) - (ongoing)  🟠  
    - Read and understand the ISA specification  
    - Documentation : [The RISC-V Instruction Set Manual](https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html)
    - Deliverable: [`01-rv32i-isa.md`](01-rv32i-isa.md)  

--
- step 2 : python golden model
- step 3 : conformance tests + CI
- step 4 : SV implementation (single cycle CPU) => run `sum.c`  
- step 5 : CSRs (exceptions, interrupts)

**Deliverable** : a working single cycle RV32I CPU 

## side quests. 🗡️
1. [ ] FSM graphic designer (local based of course)
2. [ ] Hardware graphic designer (like draw.io)
3. [ ] Anki flashcards for HW design, SV, low-latency, FPGA and HFT


## Next phases. 🗓️

- **phase 1** : single-cycle rv32i (ongoing)  🟧
    - 32-bit integer architecture
    - RV32I base instruction set
    - No multiplication or floating-point extensions for now

- **phase 2** : SoC  
    - System bus
    - RAM and ROM
    - UART, timer, GPIO and interrupt controller  

- *phase 3* : validation and fpga implementation
    - Full regression test suite
    - Synthesis, resource and timing analysis
    - FPGA constraints
    - Reproducible demos
    - Target board: **Tang Nano 20K**
 

- **phase 4** : game console 🎮  
    - Pong, Snake, Breakout
    - Space Invaders

- **phase 5** : synthesizer 🎹  


- *phase 2b?* : 5-stage pipeline  
    - IF → ID → EX → MEM → WB
    - Forwarding and hazard detection
    - Stalls and pipeline flushes
    - Branch handling and PC redirection
    - Performance benchmarks against the single-cycle core

✅