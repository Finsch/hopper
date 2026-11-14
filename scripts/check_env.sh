#!/usr/bin/env bash
# check_env.sh — verify every tool the project needs is installed, and new enough.
# Run from the repo root:  ./scripts/check_env.sh
# Exit code 0 = all good, 1 = something is missing.

CROSS=${CROSS:-riscv64-unknown-elf-}
fail=0

ok()   { printf '  \e[32m[ OK ]\e[0m %-22s %s\n' "$1" "$2"; }
bad()  { printf '  \e[31m[FAIL]\e[0m %-22s %s\n' "$1" "$2"; fail=1; }

# version_ge A B  -> true if version A >= version B
version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" = "$2" ]; }

check() {  # check <label> <command> <min-version> <version-command>
    local label=$1 cmd=$2 min=$3 vcmd=$4
    if ! command -v "$cmd" >/dev/null 2>&1; then bad "$label" "not found in PATH"; return; fi
    local v; v=$(eval "$vcmd" 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -1)
    if [ -n "$min" ] && ! version_ge "$v" "$min"; then bad "$label" "$v (need >= $min)"; else ok "$label" "$v"; fi
}

echo "Host tools"
check "git"          git      2.30  "git --version"
check "make"         make     4.0   "make --version"
check "g++ (host)"   g++      9.0   "g++ --version"
check "python3"      python3  3.10  "python3 --version"

echo "HDL simulation"
check "verilator"    verilator 5.036 "verilator --version"
check "cocotb"       cocotb-config 2.0 "cocotb-config --version"
check "pytest"       pytest   7.0   "pytest --version"

echo "RISC-V cross toolchain"
check "gcc"          ${CROSS}gcc     10.0 "${CROSS}gcc --version"
check "objdump"      ${CROSS}objdump ""   "${CROSS}objdump --version"
check "objcopy"      ${CROSS}objcopy ""   "${CROSS}objcopy --version"

echo "Waveform viewer (optional)"
if command -v gtkwave >/dev/null 2>&1; then ok "gtkwave" "found"; else printf '  [skip] %-22s %s\n' gtkwave "not found (optional)"; fi

echo
if [ $fail -eq 0 ]; then echo "Environment OK."; else echo "Some tools are missing — see docs/00-toolchain-setup.md"; fi
exit $fail
