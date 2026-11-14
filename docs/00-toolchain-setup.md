

**goal** : a machine where we can (1) simulate SystemVerilog, (2) test it from Python, and (3) compile C/assembly into RISC-V machine code. 

*results* : `./scripts/check_env.sh` prints `Environment OK`. and both sanity
checks in `sanity/` pass.

### 1. what each tool does (and why we need it)
- WSL2 + Ubuntu 24.04 : 