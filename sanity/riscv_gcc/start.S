# start.S — the very first instructions a bare-metal program runs.
# There is no OS: we must set up a stack ourselves, then call main().

# startup code
    .section .text.start
    .globl _start
_start:
    li   sp, 0x00010000     # 1. set up the stack at the top of memory (64 KiB)
    call main               # 2. launch the C code
1:  j    1b                 # main has finished: loop indefinitely

