#!/bin/bash
# sel4_kit_read.sh -- read what the pinned Microkit kit holds (SEL4-1): its hello example, how it is built and
# booted, and each board's kernel configuration -- above all how many cores the kernel was built for.
# Reads only.   -> zig-out/wsl/sel4_kit_read.txt
cd "$(dirname "$0")/.." || exit 1
mkdir -p zig-out/wsl
SDK=$HOME/harb-sel4/microkit-sdk-2.4.0
{
  echo "== tree (depth 2)"; (cd "$SDK" && find . -maxdepth 2 | sort | head -80)
  echo "== example dirs"; ls "$SDK/example" 2>/dev/null
  for f in "$SDK"/example/hello/*; do echo "== $f"; cat "$f"; done
  for b in qemu_virt_aarch64 rpi4b_1gb x86_64_generic; do
    for c in debug release; do
      g=$(find "$SDK/board/$b/$c" -name gen_config.h -path '*kernel*' 2>/dev/null | head -1)
      echo "== $b/$c kernel config: $g"
      [ -n "$g" ] && grep -E 'MAX_NUM_NODES|KERNEL_MCS|ARM_HYPERVISOR|VERIFICATION_BUILD|DEBUG_BUILD|PRINTING|PLAT |ARM_CPU|_VTX|KERNEL_STATIC_MAX_PRIO|ENABLE_SMP' "$g"
    done
  done
  echo "== qemu_virt_aarch64 board files"; ls -R "$SDK/board/qemu_virt_aarch64" | head -40
} > zig-out/wsl/sel4_kit_read.txt 2>&1
