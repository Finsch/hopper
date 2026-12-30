# TODO — rv32-core

Living checklist. Near-term steps are detailed; later phases stay coarse and
get refined when we reach them. Tick boxes as work lands in the repo.

---

## Phase 1 — Reference CPU

### Step 00 — Toolchain ✅
- [x] WSL2 / Linux environment, Verilator 5.048, cocotb 2.1.0, RISC-V GCC
- [x] `scripts/check_env.sh`
- [x] Sanity checks: `sanity/verilator_cocotb`, `sanity/riscv_gcc`
- [x] Guide: [00-toolchain-setup.md](00-toolchain-setup.md)

### Step 01 — RV32I ISA on paper ✅
- [x] Registers `x0`–`x31` and ABI names
- [x] The 6 instruction formats: R, I, S, B, U, J — field positions, immediate encoding
- [x] The 40 RV32I instructions, grouped by function
- [x] Hand-decode instructions from `sanity/riscv_gcc/sum.dump`
- [x] Deliverable: [01-rv32i-isa.md](01-rv32i-isa.md) (no code)

### Step 02 — Python instruction-set simulator (golden model)
- [ ] Memory model: little-endian, byte / half-word / word access
- [ ] Register file with `x0` hard-wired to 0
- [ ] Decoder: 32-bit word → fields → instruction
- [ ] Execute loop: fetch → decode → execute → next PC
- [ ] pytest unit tests for every instruction
- [ ] Run `sum.bin` → `a0 == 55` (first milestone)
- [ ] Execution trace output (PC, instruction, register written)

### Step 03 — Conformance tests + CI
- [ ] Build official `riscv-tests` (rv32ui) for our memory map
- [ ] Python model passes all rv32ui tests
- [ ] GitHub Actions: run all tests on every push

### Step 04 — ALU (first RTL)
- [ ] `alu.sv`: add/sub, logic, shifts, comparisons
- [ ] cocotb test vs Python model: directed + random

### Step 05 — Register file
- [ ] `regfile.sv` + cocotb test

### Step 06 — Immediate generator + decoder
- [ ] `imm_gen.sv`, `decoder.sv`
- [ ] cocotb tests vs Python decoder

### Step 07 — Single-cycle CPU
- [ ] PC, instruction fetch, load/store unit, branch/jump logic
- [ ] Simple instruction / data memories
- [ ] Top-level CPU integration

### Step 08 — Real programs on RTL
- [ ] `sum.bin` on RTL → `a0 == 55`
- [ ] Lockstep comparison RTL ↔ Python model after every instruction
- [ ] RTL passes all rv32ui tests

### Step 09 — CSRs + minimal machine mode
- [ ] Zicsr instructions (`csrrw`, `csrrs`, `csrrc`, immediate forms)
- [ ] `mtvec`, `mepc`, `mcause`, `mstatus`, `mie` / `mip`
- [ ] `ecall`, `ebreak`, `mret`; traps on illegal instruction and misaligned access
- [ ] `mcycle` / `minstret` counters

**Phase 1 deliverable:** validated single-cycle RV32I reference CPU in simulation.

---

## Phase 2 — 5-stage pipeline
- [ ] IF / ID / EX / MEM / WB with pipeline registers
- [ ] Forwarding unit, hazard detection, stalls, flushes
- [ ] Branch handling and PC redirection
- [ ] Validation vs single-cycle CPU and Python model

## Phase 3 — CPU optimization
- [ ] Static branch prediction, 2-bit dynamic predictor, BTB
- [ ] Barrel shifter, ALU / critical path optimization
- [ ] Performance counters, comparative benchmarks
- [ ] Optional: RV32M

## Phase 4 — Base SoC
- [ ] System bus, RAM / ROM, UART, timer, GPIO, interrupt controller
- [ ] Boot ROM, linker script, startup code
- [ ] C programs with `printf` over UART, integration tests

## Phase 5 — Validation and FPGA preparation
Target board: **Sipeed Tang Nano 20K** (Gowin GW2AR-18: 20,736 LUT4, 828 Kbit BSRAM,
48 DSP multipliers, 64 Mbit SDRAM, HDMI, onboard USB-JTAG + USB-UART).
- [ ] Synthesis flow: Gowin EDA (education) or Yosys + nextpnr; `sv2v` if needed
- [ ] Handle synchronous block RAM (single-cycle CPU assumes async read)
- [ ] Clocks: onboard oscillator → PLL; keep vendor primitives in a thin wrapper
- [ ] Full regression suite
- [ ] Synthesis, resource and timing analysis
- [ ] FPGA constraints, reproducible demos
- [ ] Technical documentation → **rv32-core v1.0**
