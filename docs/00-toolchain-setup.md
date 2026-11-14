
**Goal** : a machine where we can 
- (1) simulate SystemVerilog, 
- (2) test it from Python, and 
- (3) compile C/assembly into RISC-V machine code.

*Results* : `./scripts/check_env.sh` prints `Environment OK`. and both sanity checks in `sanity/` pass.

### 1. what each tool does (and why we need it)

| tool                                       | role in the project          | why this one                                                                                                                                                                   |
| ------------------------------------------ | ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| WSL2 + Ubuntu 24.04                        | Linux environment on Windows | Every HDL/RISC-V tool is Linux-first. WSL2 is a real Linux kernel, not an emulation layer                                                                                      |
| Verilator >= 5.036                         | SystemVerilog simulator      | Translates the RTL into C++, compiles it, and runs it very fast. Also an excellent *linter* : it rejects lots of sloppy RTL that other simulators accept. Industry-used, free. |
| cocotb 2.1                                 | Testbench framework          | Write tests in Python instead of SystemVerilog. Lets us resue a Python reference model of the CPU directly inside tests.                                                       |
| pytest                                     | Python test runner           | For testing pure-Python code (our ISA simulator)                                                                                                                               |
| riscv64-unknown-elf-gcc                    | Cross-compiler               | Runs on x86 but produces RISC-V machine code. Despite "64" in the name, it builds RV32 code too, selected with `-march`/`-mabi`.                                               |
| binutils (`objdump`, `objcopy`, `readelf`) | Inspect / convert binaries   | `objdump -d` disassembles; `objcopy -O binary` extracts the raw bytes we will load into our CPU's memory.                                                                      |
| GTKWave (optional)                         | Waveform viewer              | Look at every signal, cycle by cycle, when a test fails.                                                                                                                       |
| git                                        | Version control              | Every step of this project is one or more commits.                                                                                                                             |
### 2. Install WSL2 and Ubuntu 24.04

In **PowerShell as Administrator**:

```powershell
wsl --install -d Ubuntu-24.04
```

Reboot if asked, then open "Ubuntu 24.04" from the Start menu and create your Linux user. Then, inside Ubuntu:

```bash
sudo apt update && sudo apt upgrade -y
```

To open WSL2 + Ubuntu 24.04 : 
```bash
# open powershell admin mode
wsl -d Ubuntu-24.04
```

##### Clone the repo inside WSL 

```bash
cd ~
git clone https://github.com/Finsch/hopper.git
cd hopper
```

Let Linux git sign in to GitHub

```bash
git config --global credential.helper "/mnt/c/Program\ Files/Git/mingw64/bin/git-credential-manager.exe"
```

##### VS Code : install the WSL extension

1. In VS Code on Windows, install the **WSL** extension (by Microsoft).

2. From the Ubuntu terminal:
	```bash
	cd ~/hopper
	code .
	```

	VS Code opens a window with **“WSL: Ubuntu-24.04”** in the bottom-left corner.
	In that window, the built-in terminal is a Linux bash shell

3. Extensions to install in WSL
	VS Code installs extensions separately for Windows and for WSL. In a WSL window, click **“Install in WSL”**:
	
	- **Python** (Microsoft). Afterwards, run `Ctrl+Shift+P` → _Python: Select Interpreter_ → `.venv/bin/python`, so VS Code uses your project’s Python environment.

	- **Verilog-HDL/SystemVerilog/Bluespec SystemVerilog** (by mshr-h). It gives syntax highlighting, and in its settings you can choose `verilator` as the linter. You’ll then get Verilator’s warnings as you type.

4. Files from Windows Explorer
	The Linux files are visible in Explorer at `\\wsl.localhost\Ubuntu-24.04\home\<you>\hopper` (there’s also a “Linux” entry in the sidebar). That’s fine for viewing. Do your editing through VS Code in WSL mode.

	The rest of the setup from the guide (installing the tools, building Verilator, `check_env.sh`) is done in that VS Code terminal, inside `~/hopper`.


#### System packages

```bash
sudo apt install -y \
    build-essential git make autoconf flex bison help2man perl \
    libfl2 libfl-dev zlib1g zlib1g-dev ccache numactl libgoogle-perftools-dev \
    python3 python3-venv python3-pip \
    gcc-riscv64-unknown-elf binutils-riscv64-unknown-elf picolibc-riscv64-unknown-elf \
    gtkwave
```

- `build-essential … perl`, `libfl*`, `zlib1g*` → needed to **build Verilator**.
- `ccache`, `libgoogle-perftools-dev`, `numactl` → optional, make Verilator faster.
- `gcc-riscv64-unknown-elf` + `binutils-…` → the RISC-V cross toolchain.
- `picolibc-…` → a small C library for embedded targets (used much later, for `printf`).
- `gtkwave` → waveform viewer; on Windows 11 it opens as a normal window through WSLg.

### 3. Verilator — build from source

**Why not `apt install verilator`?** Ubuntu 24.04 ships Verilator 5.020, but cocotb 2.x requires **≥ 5.036**. Building from source also lets us pin an exact version, so your results and mine are identical. We use **v5.048**.

```bash
mkdir -p ~/tools && cd ~/tools
git clone https://github.com/verilator/verilator.git
cd verilator
git checkout v5.048          # pin the version
autoconf                     # generate ./configure from configure.ac
./configure                  # default install prefix: /usr/local
make -j$(nproc)              # 10–30 min depending on your CPU
sudo make install
verilator --version          # -> Verilator 5.048 ...
```

> **What just happened:** `autoconf` turned `configure.ac` into a `configure` script; configure probed your system (compiler, flex, bison…) and wrote Makefiles; `make` compiled Verilator itself (it is a large C++ program).
> This *autoconf → configure → make → make install* sequence is the classic way open-source tools are built — worth knowing.


### 4. Python environment

A **virtual environment** keeps the project's Python packages separate from the system's, and `requirements.txt` pins versions so the setup is reproducible.

```bash
cd ~/hopper
python3 -m venv .venv
source .venv/bin/activate      # do this in every new terminal
pip install --upgrade pip
pip install -r requirements.txt
cocotb-config --version        # -> 2.1.0
```

`.venv/` is in `.gitignore`: it is rebuilt from `requirements.txt`, never committed.


### 5. Git

```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global core.autocrlf input   # never convert LF to CRLF
```

`.gitattributes` in the repo also forces LF line endings: a shell script or
Makefile saved with Windows CRLF endings fails with confusing errors
(`/bin/bash^M: bad interpreter`).

### 6. Verify everything

```bash
chmod +x ./scripts/check_env.sh
./scripts/check_env.sh
```

Then the two sanity checks.

#### 6a. Verilator + cocotb

```bash
cd sanity/verilator_cocotb
make            # builds counter.sv with Verilator, runs test_counter.py
make WAVES=1    # same, and writes dump.vcd
gtkwave dump.fst   # optional: look at clk, rst, en, count
make clean
```

You should see a table ending in `TESTS=2 PASS=2 FAIL=0`.

**Prove the test can fail.** 
A test that never fails proves nothing. In `test_counter.py`, change `range(5)` to `range(4)` (enable for only 4 cycles),
run `make` again, and check that cocotb reports `FAIL` with
`expected 5, got 4`. Then put it back. Do this every time you write a new test.

What happens under the hood:
1. Verilator translates `counter.sv` into C++ and compiles it with `g++`.
2. cocotb's library is linked into that executable through the **VPI** (Verilog Procedural Interface — the standard C API for simulators to talk to external code).
3. The simulator starts, cocotb starts Python, and runs each `@cocotb.test()`. `await RisingEdge(dut.clk)` hands control back to the simulator until the next clock edge.
#### 6b. RISC-V GCC

```bash
cd sanity/riscv_gcc
make
cat sum.dump
```

This compiles `start.S` + `sum.c` into `sum.elf`, extracts the raw bytes into `sum.bin`, and writes a disassembly into `sum.dump`. See section 7 for how to read it.


### 7. Reading your first RISC-V disassembly 🟠

Here is the start of `sum.dump` (addresses on the left, the 32-bit instruction word in hex, then the assembly):

```
00000000 <_start>:
   0:  00010137   lui   sp,0x10        # sp = 0x10 << 12 = 0x00010000
   4:  00000097   auipc ra,0x0         # ra = PC + (0 << 12) = 4
   8:  034080e7   jalr  52(ra)         # jump to ra+52 = 0x38 (main), ra = 0xC
   c:  0000006f   j     c              # jal x0, 0  -> infinite loop

00000010 <sum_to>:
  10:  02a05063   blez  a0,30          # bge x0, a0, 0x30  (if n <= 0)
  14:  00150713   addi  a4,a0,1        # a4 = n + 1  (loop bound)
  18:  00100793   li    a5,1           # addi a5, x0, 1   (i = 1)
  1c:  00000513   li    a0,0           # addi a0, x0, 0   (s = 0)
  20:  00f50533   add   a0,a0,a5       # s += i
  24:  00178793   addi  a5,a5,1        # i++
  28:  fee79ce3   bne   a5,a4,20       # loop while i != n+1
  2c:  00008067   ret                  # jalr x0, 0(ra)
```

Things to notice — each one will matter when we build the CPU:
- **Every instruction is exactly 4 bytes**, so the PC advances by 4. (RV32I has no compressed instructions.)
- **Pseudo-instructions:** `li`, `j`, `ret`, `blez` don't exist in hardware. The assembler turns them into real instructions: `li a5,1` is `addi a5, x0, 1`, `ret` is `jalr x0, 0(ra)`. Our decoder only has to handle the ~40 real RV32I instructions.
- **`x0` is always zero.** Writing to it does nothing — that's how `j` (a `jal` that discards the return address) works.
- **`call` = `auipc` + `jalr`.** Loading a 32-bit address needs two instructions because one instruction only holds 20 bits (`lui`/`auipc`) or 12 bits (`addi`/`jalr`) of immediate.
- **Register ABI names:** `sp` = x2 (stack pointer), `ra` = x1 (return address), `a0`–`a7` = x10–x17 (arguments / return values). The hardware doesn't care about these names; they are a software convention (the *ABI*, `ilp32`).
- **Little-endian:** `xxd sum.bin` shows the first word `00010137` stored as bytes `37 01 01 00`.

Compiler flags used (in `sanity/riscv_gcc/Makefile`):

| Flag                       | Meaning                                                                            |
| -------------------------- | ---------------------------------------------------------------------------------- |
| `-march=rv32i`             | Generate only RV32I base instructions (no multiply, no compressed).                |
| `-mabi=ilp32`              | int, long, pointer are 32-bit; no floating-point registers.                        |
| `-ffreestanding -nostdlib` | No OS, no C library, no default startup code: we provide `_start` ourselves.       |
| `-Wl,-Ttext=0`             | Linker: put the code at address 0 — where our CPU will start fetching after reset. |

> **Version note:** GCC ≥ 12 (Ubuntu 24.04 has 13.x) moved the CSR instructions out of the base ISA into the `Zicsr` extension. When we add CSRs later we'll write `-march=rv32i_zicsr`. For now `rv32i` is all we need.

---
