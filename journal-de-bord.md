# ROADMAP.
1. [ ] 


# TODO.
0. [x] toolchain setup & test
    - WSL2, Verilator, cocotb, GCC RISC-V

1. [ ] RISC-V ISA (pen and paper) - ongoing

2. [ ] Python golden model
3. [ ] RISC-V official conformance tests + CI
4. [ ] dev RTL
    4.1. [ ] ALU
    4.1. [ ] Register file
    4.1. [ ] DECODER
    4.1. [ ] single-cycle CPU
        PC, ifetch, load/store, branch/jump
5. [ ] run `sum.c` on the newly built CPU  
    compare to the golden model
6. [ ] CSRs (exceptions, interrupts)

**phase 1** deliverable : valide single-cycle RV32I CPU.

next...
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
    - Technical documentation → **rv32-core v1.0**
Tang Nano 20K +
    buttons, plaque d'essai (5-10€)
    MIDI circuit (5€) + clavier MIDI 
    écran hdmi (any recent screen will do)
    haut-parleur (2€) ou son par hdmi


**phase 6** : game console
    - simple games : Pong, Snake, Breakout
**phase 7** : synthesizer 
    - just synthesizer not full audio console

[docs](docs/TODO.md)

                       ┌──► + VGA, mémoire vidéo, boutons  ──────────► Console de jeux
Phase 1 (CPU) ──► SoC de base ──► FPGA ──┤
                       └──► + RV32M, sortie audio, FIFO, MIDI ─────► Synthétiseur



# get started. 

1. open WSL
2. open VS code with : 
```bash
cd ~/hopper
code .
```
3. to open the the built-in terminal (Ctrl + Shift + ù)
    `source .venv/bin/activate` (do this in every new terminal)
4. python interpreter : run `Ctrl+Shift+P` → _Python: Select Interpreter_ → `.venv/bin/python`, so VS Code uses your project's Python environment.

The Linux files are visible in Explorer at `\\wsl.localhost\Ubuntu-24.04\home\<you>\hopper` (there's also a "Linux" entry in the sidebar). That's fine for viewing. Do your editing through VS Code in WSL mode.


## github.
open the the built-in terminal (Ctrl + Shift + ù)
```bash
git add -A
git commit -m "hopper"
git push
```


# some resources.
- https://github.com/0BAB1/HOLY_CORE_COURSE/blob/master/0_single_cycle_edition/single_cycle_edition.md
- https://ecrionix.org/riscv-from-scratch/

- https://github.com/openhwfoundation/cv32e40p/tree/master
- https://github.com/verilog-meetup/systemverilog-homework


- https://msyksphinz-self.github.io/riscv-isadoc/#_add


# Dec 2026.
## w53.

### wed 29 dec 2026. 09h27. w53. 
- resume the project from Nov 15. 
- what I did : set-up, 1st tests. 


#### what are we building. 

1. 
First, a **RISC-V CPU core**, RV32I ISA (RISC-V, 32 bits, Integer Instructions - no multplication, float,  at least for now).

2. 
And then a light SoC : 
- memory : **RAM** (for data), **ROM** (for starting code), 
- a **Bus** (to link the proc to the rest), 
- peripherals : _UART_ (to send text), a _Timer_, _GPIO_ (for LEDs, buttons), and an _Interruption controller_.

3.
We'll then fork that repo to build : 
- an **audio console** (synthesizer, player, recorder) :
  - fast multiplier 
  - audio ouput
  - MIDI input/output
  - buttons
- a **game console** :
  - video output (VGA/HDMI)
  - sprites engines
  - controllers (manettes)
  - audio output
  goal : run **Super Mario Bros.** (1985) on it. (maybe some *Pong*, *Snake*, *Tic-Tac-Toe*, *Breakout*, *Space Invaders* to start, then Tetris, then Mario Bros.)
- run a **light Linux** on it 
  - virtual memory (MMU)
  - privileged modes (supervisor, user)
  - caches
  - the essentials to run a basic Linux kernel (like the one in the Raspberry Pi Pico).
 
#### how we build it? (tools)

- hardware description : *SystemVerilog* (SV) - describe the "circuit", nets, registers, logical blocks, etc.

- simulation : *Verilator* (SV → C++) - run the circuit as software, to check that it behaves as expected
- testing : *cocotb* (SV → Python) - send test vectors to the circuit, check the outputs, and report errors
- programming : *GCC RISC-V* - translate C code to RISC-V assembly (ASM) to run on the CPU, to check that it behaves as expected

- FPGA : *Quartus* (Intel) or *Vivado* (Xilinx) - synthesize the circuit to run on a real FPGA board.

#### working process.
1. *pen and paper* : draw the hardware, write the ISA, write the test vectors, etc.
2. write the *Python model* of the hardware (easy to write and debug) - this will be the reference for the SV code.
3. write the *SV code* (the circuit) 
4. *compare the SV code with the Python model* (simulation + testing) - we run the same test vectors or program on both, and compare the outputs. If they match, the SV code is correct.

- improve performance : first we start with *monocyle* CPU (1 instruction per clock cycle) then *pipelined* CPU (5 instructions per clock cycle) then branch prediction, caches, MMU, etc.


#### step 0 : toolchain setup.

##### 0a. install the tools.
1. most of the development tools are made for Linux,  but I'm on Windows. So I installed *WSL* (Windows Subsystem for Linux) and *Ubuntu 24.04* LTS.

2. tools
    - Verilator 5.048 (compile by hand, because the Ubuntu package is too old for cocotb 2.1)
    - cocotb 2.1
    - pytest
    - GCC RISC-V (cross-compiler)
    - objdump (to make machine code readable), objcopy (to convert binary to hex, etc.)
    - GTKWave
    - git
    make sure to create a Python virtual environment 
read [docs](docs/0a-toolchain-setup.md) for more details.

##### 0b. check the tools. (sanity checks)
(def) sanity check : a quick, basic test 

1. Verilator & cocotb : 

simulate vs test
- **simulate** : observe the hw behavior across time (clk) - do this, do that => *Verilator* + GTKWave.
- **test** : give inputs (stimuli), compare outputs with expected outputs (reference model), PASS or FAIL. => *cocotb* + pytest.


###### Simulation
    - Verilator translates SV hw to C++ program equivalent,
    - which is compiled and executed. 
    - this program *calculate the outputs of the hw* for each clock cycle, and writes them to a file (dump.vcd or dump.fst) which can be read by GTKWave to display the waveforms.  

example with a simple counter :
hw description : counter.sv
```SV
always_ff @(posedge clk) begin
    if (rst)     count <= '0;
    else if (en) count <= count + 1'b1;
end
```

it reads : "at each rising edge of the clock, if reset is 1, set count to 0, else if enable is 1, increment count by 1".

Verilator translates this to : 
```Cpp
void eval() {
    if (clk && !clk_posedge) {          // rising edge detected
        if (rst)      count = 0;
        else if (en)  count = count + 1;
    }
    clk_avant = clk;
}
```
each time an input changes, Verilator calls `eval()` to calculate the new outputs.



###### Testing

cocotb (COroutine based COsimulation TestBench) is a Python library to write the testbench in Python instead of SystemVerilog. 
Python is easier to write and debug than SV, and has many libraries for testing, logging, plotting, etc.

cocotb send inputs to the simulated hw (the Cpp program generated by Verilator), wait for some time, read the outputs, and compare them with expected outputs. 

for example : 
`dut.en.value = 1` → cocotb writes 1 on the net `en` ;
`dut.count.value`→ cocotb reads the value of `count`.


```Python
dut.en.value = 1               # Python: I set en = 1
await RisingEdge(dut.clk)      # Python: "wake me up on the next clock rising edge"
                               #   → the simulator advances in time…
                               #   → rising edge! count goes from 0 to 1
                               #   → control returns to Python
assert dut.count.value == 1    # Python: I verify
```

how the clock is generated : 
```Python
cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
```
This line launches a small background task that toggles `clk` between 0 and 1 every 5 ns—resulting in a 10 ns period. It runs throughout the entire test, while our code carries out other operations. That is what a **coroutine** is: multiple tasks that each take turns progressing.

What happens when we type `make` in the `sanity/verilator_cocotb` folder : 
```bash
1. Verilator reads `counter.sv`
    → checks the code (linting)
    → translates it into C++ in sim_build/

2. g++ compiles this C++ code along with the cocotb library
    → produces sim_build/Vtop (an executable program)

3. Vtop is executed
    → upon startup, it loads cocotb, which in turn launches Python
    → cocotb locates the @cocotb.test() functions within test_counter.py
    → it executes them one by one

4. Each test: sets values, uses `await`, reads outputs, and performs assertions
    → if all assertions pass: PASS; otherwise: FAIL, accompanied by an error message

5. cocotb generates results.xml and displays a summary table:
    TESTS=2 PASS=2 FAIL=0
```

`make WAVES=1`save all the values in a file dump.vcd (or dump.fst) which can be opened with GTKWave to visualize the waveforms of clk, rst, en, count.


######  In summary : 
- Verilator brings the circuit to life: it translates it into C++ and calculates its behavior over time.
- cocotb evaluates it: it sends inputs from Python, waits for time to pass (`await`), reads the outputs, and performs checks (`assert`).
- VPI serves as the bridge between the two.
- GTKWave allows us to examine what happened when things don't work as expected.

For our processor, the process will be exactly the same, just on a larger scale: Verilator will simulate the CPU, while cocotb will load a program into its memory, let it run, and then compare its registers against our Python model.

![alt text](arxiv/imgs/verilator_cocotb.png)


---

```bash
cd sanity/verilator_cocotb
make            # builds counter.sv with Verilator, runs test_counter.py
make WAVES=1    # same, and writes dump.vcd
gtkwave dump.fst   # optional: look at clk, rst, en, count
make clean
```

![alt text](arxiv/imgs/example_counter.png)



###### GCC RISC-V (cross-compiler)

the processor can only read numbers. an instruction is a 32 bits number stored in memory. for example, 00a00513 can mean "put 10 in the resgister a0".

writing a program only in "numbers" (hex) is possible but very arduous. Us, we just want to write `s = s + i`

so we need a translator : from C (readable by human) to "numbers" (readable by the processor). that's what the cross compiler GCC RISC-V is used for. 

compiler vs linker
- compiler : translate from C to proc langage (c -> asm -> machine code with holes)
- linker (*édition de liens* in French) : assemble the pieces and assign an address to each. it takes the translated files, places them end-to-end in memory, and fills in the gaps : the main function is at address 0x38, so the jump to main shhould point to 0x38

compiler : 
```C
for (int i = 1; i <= n; i++)  s += i;
```
becomes 

```bash
# i => a5, a4; s => a0
.L3:  add   a0, a0, a5      # s += i
      addi  a5, a5, 1       # i++
      bne   a5, a4, .L3     # restart if i != n+1
```

notes
```bash
add res, in1, in2 # res = in1 + in2
```
gcc (asm) -> as (hex) -> ld (main)



1. Prepare:   
    **cocotb** loads *`sum.bin`* into the simulated *memory*, starts the *clock*, and performs a *reset*.

2. Run:       
    The **CPU** runs *on its own*: it reads the instruction at the PC address,
    executes it, moves on to the next one…
    cocotb simply waits (`await`) and monitors—
    for example, checking "is the PC stuck at 0x0C?"

3. Verify:    
    cocotb reads the CPU state: is register `a0 == 55`? 
    → PASS or FAIL.

Later, a third component will be added: **the Python model** from step 2. Instead of simply checking "a0 == 55" at the end, cocotb will run the same program both in the model and on the simulated CPU, comparing the two after every instruction. If at any point they disagree, we will know exactly which instruction contains the bug.


for now, 
we do not verify that the program actually calculates 55. For that, we will need a processor to execute it: first our *Python model* (step 2), and then our *CPU* written in SystemVerilog (step 8).

In short: the `verilator_cocotb` sanity check proves that we know how to simulate and test a circuit, while `riscv_gcc` proves that we know how to create programs for our future processor. Together, these form the two halves we will need.

[notes](arxiv/notes/sanity-riscv-gcc.md)



```bash
pablo@Ink:~/hopper/sanity/riscv_gcc$ cat sum.dump
 
sum.elf:     file format elf32-littleriscv


Disassembly of section .text:

00000000 <_start>:
   0:   00010137                lui     sp,0x10
   4:   00000097                auipc   ra,0x0
   8:   034080e7                jalr    52(ra) # 38 <main>
   c:   0000006f                j       c <_start+0xc>

00000010 <sum_to>:
  10:   02a05063                blez    a0,30 <sum_to+0x20>
  14:   00150713                addi    a4,a0,1
  18:   00100793                li      a5,1
  1c:   00000513                li      a0,0
  20:   00f50533                add     a0,a0,a5
  24:   00178793                addi    a5,a5,1
  28:   fee79ce3                bne     a5,a4,20 <sum_to+0x10>
  2c:   00008067                ret
  30:   00000513                li      a0,0
  34:   00008067                ret

00000038 <main>:
  38:   fe010113                addi    sp,sp,-32 # ffe0 <__global_pointer$+0xe780>
  3c:   00112e23                sw      ra,28(sp)
  40:   00a00513                li      a0,10
  44:   00000097                auipc   ra,0x0
  48:   fcc080e7                jalr    -52(ra) # 10 <sum_to>
  4c:   00a12623                sw      a0,12(sp)
  50:   00c12503                lw      a0,12(sp)
  54:   01c12083                lw      ra,28(sp)
  58:   02010113                addi    sp,sp,32
  5c:   00008067                ret

```


#### step 1 : RV32I **ISA**. (pen and paper)
- write the ISA, 
- write the test vectors, 
- write the Python model, 
- write the SV code, 
- compare the outputs.


















#### step 4 : **Python** model

#### step 4 : automated *CI/CD* testing with Github (RISC-V official test suite)

#### step 5 : monocycle CPU in **SV**

#### step 6 : exceptions and interrupts



## **milestone** : run a sum.c program on the CPU (or Hello World)



