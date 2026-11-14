# start.S — the very first instructions a bare-metal program runs.
# There is no OS: we must set up a stack ourselves, then call main().
    .section .text.start
    .globl _start
_start:
    li   sp, 0x00010000     # stack grows down from 64 KiB
    call main
1:  j    1b                 # main returned: spin forever
