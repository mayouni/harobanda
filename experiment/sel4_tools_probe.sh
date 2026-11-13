#!/bin/bash
# sel4_tools_probe.sh -- what this WSL already has for seL4's step 1 (doc/SEL4.md, section 8): the emulator for the
# aarch64 virt board, a cross compiler, and make. Reads only; installs nothing.
#   -> zig-out/wsl/sel4_tools.txt
cd "$(dirname "$0")/.." || exit 1
mkdir -p zig-out/wsl
{
  for t in qemu-system-aarch64 aarch64-linux-gnu-gcc aarch64-none-elf-gcc clang ld.lld make python3 gpg; do
    p=$(command -v "$t")
    if [ -n "$p" ]; then echo "have: $t -- $p -- $("$t" --version 2>&1 | head -1)"; else echo "absent: $t"; fi
  done
  ls "$HOME/harb-zig" 2>/dev/null | sed 's/^/zig dir: /'
  free -m | head -2
  df -h "$HOME" | tail -1
} > zig-out/wsl/sel4_tools.txt 2>&1
