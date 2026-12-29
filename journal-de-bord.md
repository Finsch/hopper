# ROADMAP.
1. [ ] 


# TODO.
- review the set-up toolchain (Verilator, cocotb, GCC RISC-V)
- review the roadmap
- clarify the 1st deliverable (docs/01-rv32i-isa.md)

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


### some resources.
- https://github.com/0BAB1/HOLY_CORE_COURSE/blob/master/0_single_cycle_edition/single_cycle_edition.md
- https://ecrionix.org/riscv-from-scratch/

- https://github.com/openhwfoundation/cv32e40p/tree/master
- https://github.com/verilog-meetup/systemverilog-homework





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
read **docs/0a-toolchain-setup.md** for more details.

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



##### GCC RISC-V (cross-compiler)







#### step 3 : RV32I **ISA**. (pen and paper)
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



