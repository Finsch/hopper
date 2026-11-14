# Compile a baremetal RV32I program and inspect it
# Usage : make       -> build sum.elf, sum.bin and sum.dump
#         make clean -> remove generated files

CROSS  ?= riscv64-unknown-elf-
CC      = $(CROSS)gcc
OBJDUMP = $(CROSS)objdump
OBJCOPY = $(CROSS)objcopy

# -march/-mabi : target 32-bit base integer ISA, no FPU
# -nostdlib    : no libc, no default startup files — we provide start.S
# -Ttext=0     : place code at address 0 (where our CPU will start fetching)
ARCH    = -march=rv32i -mabi=ilp32
CFLAGS  = $(ARCH) -O1 -ffreestanding -nostdlib -Wall
LDFLAGS = -Wl,-Ttext=0 -Wl,--no-relax

all: sum.elf sum.bin sum.dump

sum.elf: start.S sum.c
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

sum.bin: sum.elf          # raw bytes, exactly what goes into instruction memory
	$(OBJCOPY) -O binary $< $@

sum.dump: sum.elf         # human-readable disassembly
	$(OBJDUMP) -d $< > $@

clean:
	rm -f sum.elf sum.bin sum.dump

.PHONY: all clean
