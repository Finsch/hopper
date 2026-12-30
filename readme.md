
building a rv32i core from scratch, using SystemVerilog, verified with Verilator + cocotb, and targeted for FPGA implementation. 

this is a learning project, each step is documented (rather chaotically) is the [journal de bord](journal-de-bord.md).


## achievements. 🎯

0. [x] toolchain setup (29/12/26)
    - WSL2, Verilator, cocotb, gcc risc-v
    - sanity checks

## **live todo list**. ⌛
 
- [/] RV32I ISA (paper and paper) - (ongoing)  🟠  
    deliverable : 01-rv32i-isa.md

--
- step 2 : python golden model
- step 3 : conformance tests + CI
- step 4 : SV dev (single cycle CPU) => run sum.c
- step 5 : CSRs (exceptions, interrupts)

**deliverable** : single cycle RV32I CPU 

## the phases. 🗓️

- **phase 1** : single-cycle rv32i (ongoing)  🟠  
    32 bits, integer instructions, no multiplications or float, for now.  

- **phase 2** : SoC  
    system bus  
    memory : ram, rom  
    peripherals : uart, timer, gpio, interrupt controller  
- *phase 3* : validation and fpga implementation    
    full regression suite  
    synthesis, resource, and timing analysis  
    fpga constraints, reproductible demos  
    fpga implementation : tang nano 20k  
- **phase 4** : game console    
    pong, snake, breakout  
    space invaders  
- **phase 5** : synthesizer    

- *phase 2b?* : 5-stage pipeline  
    IF-ID-EX-MEM-WB  
    forward, hazard detection, stalls, flushes  
    branch handling, PC redirection  
    comparative benchmarks  

✅