
# TODO.
0. [x] toolchain setup & test
    - WSL2, Verilator, cocotb, GCC RISC-V

1. [/] RISC-V ISA (pen and paper)
    deliverable : 01-rv32i-isa.md

2. [ ] Python golden model
3. [ ] RISC-V official conformance tests + CI
4. [ ] dev RTL
    4.1. [ ] ALU
    4.2. [ ] Register file
    4.3. [ ] DECODER
    4.4. [ ] single-cycle CPU
        PC, ifetch, load/store, branch/jump
5. [ ] run `sum.c` on the newly built CPU  
    compare to the golden model
6. [ ] CSRs (exceptions, interrupts)

**phase 1** deliverable : valid single-cycle RV32I CPU.

##### next...
*phase 2* : 5-stage pipeline
    - IF/ID/EX/MEM/WB
    - forward unit, hazard detection, stalls, flushes
    - branch handling, PC redirection
    - validation vs single-cycle CPU and Python model
    - Performance tracker??? comparative benchmarks
phase 3 : more CPU optimization??
    - static branch prediction, 2-bit dynamic predictor, BTB
    - barrel shifter, ALU, critical path optimization
    - RV32M?????
**phase 4** : basic SoC
    - system Bus
    - RAM, ROM
    - UART, Timer, GPIO, Interrupt Controller
    -xx
    - boot ROM, linker script, startup code
    - C programs with "printf" over UART, integration tests
**phase 5** : validation and FPGA preparation
    - full regression suite
    - synthesis, ressource and timing analysis
    - FPGA constraints, reproducible demos
    - Technical documentation → rv32-core v1.0
Tang Nano 20K +
    buttons, plaque d'essai (5-10€)
    MIDI circuit (5€) + clavier MIDI 
    écran hdmi (any recent screen will do)
    haut-parleur (2€) ou son par hdmi


**phase 6** : game console
    - simple games : Pong, Snake, Breakout
**phase 7** : synthesizer 
    - just synthesizer not full audio console

[TODO-v1](arxiv/todo-v1.md)