#!/bin/bash
# sel4_hello.sh -- step 1 of doc/SEL4.md section 8 (SEL4-1): the pinned Microkit kit builds its one-domain
# hello example for QEMU's aarch64 virt board, and the emulator boots it.
#
# Needs experiment/microkit_fetch.sh first (the kit, verified by digest, in $HOME/harb-sel4). Uses only what
# this WSL already has: qemu-system-aarch64 and the aarch64 cross gcc that builds the Pi's Linux kernel -- the
# example's Makefile names a bare-metal gcc (aarch64-none-elf), and since its flags are -nostdlib
# -ffreestanding, the Linux-targeted one compiles the same code; CC and LD are overridden on make's line and
# nothing in the kit is edited.
#
# Two configurations are built, because they answer different questions:
#   debug    -- the kernel prints, so the boot can be READ; this kernel is not the verified build
#   release  -- CONFIG_VERIFICATION_BUILD, the configuration seL4's proofs are about; it prints nothing, so its
#               image is built and measured here, and booting it shows only that it does not stop the emulator
#
#   wsl -d Ubuntu -- bash /mnt/d/GitHub/harobanda/experiment/sel4_hello.sh
#
# Output: zig-out/wsl/sel4_hello.txt (the whole run) and zig-out/wsl/sel4_hello.boot.txt (the debug boot's
# console, raw). Judged against machines/sel4_hello.expected: the lines of the boot that do not depend on
# the run (addresses, sizes and times are kept raw in the boot file and are not pinned). Exit 0 only when
# both images build and the debug boot carries every pinned line, in order.
set -u
cd "$(dirname "$0")/.." || exit 1
ROOT=$PWD
mkdir -p zig-out/wsl
LOG=zig-out/wsl/sel4_hello.txt
BOOT=zig-out/wsl/sel4_hello.boot.txt
rm -f "$LOG" "$BOOT"
{
  SDK=$HOME/harb-sel4/microkit-sdk-2.4.0
  [ -x "$SDK/bin/microkit" ] || { echo "no kit at $SDK -- run experiment/microkit_fetch.sh first"; exit 1; }
  echo "kit: $SDK ($(cat "$SDK/VERSION" 2>/dev/null))"
  WORK=$HOME/harb-sel4/work
  rm -rf "$WORK"; mkdir -p "$WORK"
  cp -r "$SDK/example/hello" "$WORK/hello"
  # SEL4_SAY=<text>: the BREAK IT -- the domain says something else, and the pin must convict the boot
  if [ -n "${SEL4_SAY:-}" ]; then
    sed -i "s/hello, world/$SEL4_SAY/" "$WORK/hello/hello.c"
    echo "BREAK IT: the domain is made to say '$SEL4_SAY'; this run must be judged FAIL"
  fi
  BOARD=qemu_virt_aarch64
  TIME=/usr/bin/time
  [ -x "$TIME" ] || TIME=""
  fail=0
  for CFG in debug release; do
    B=$WORK/build-$CFG; mkdir -p "$B"
    echo "== build $BOARD/$CFG"
    S=$(date +%s.%N)
    if [ -n "$TIME" ]; then
      $TIME -f "cost: %e s wall, %M KiB peak memory" make -C "$WORK/hello" -j2 \
        BUILD_DIR="$B" MICROKIT_SDK="$SDK" MICROKIT_BOARD=$BOARD MICROKIT_CONFIG=$CFG \
        CC=aarch64-linux-gnu-gcc LD=aarch64-linux-gnu-ld AS=aarch64-linux-gnu-as > "$B/make.log" 2>&1
      rc=$?
      tail -1 "$B/make.log"
    else
      make -C "$WORK/hello" -j2 BUILD_DIR="$B" MICROKIT_SDK="$SDK" MICROKIT_BOARD=$BOARD MICROKIT_CONFIG=$CFG \
        CC=aarch64-linux-gnu-gcc LD=aarch64-linux-gnu-ld AS=aarch64-linux-gnu-as > "$B/make.log" 2>&1
      rc=$?
      echo "cost: $(echo "$(date +%s.%N) - $S" | bc) s wall (no /usr/bin/time: memory not measured)"
    fi
    if [ $rc -ne 0 ] || [ ! -f "$B/loader.img" ]; then
      echo "BUILD FAILED ($CFG, exit $rc):"; tail -20 "$B/make.log"; fail=1; continue
    fi
    echo "image: loader.img $(stat -c %s "$B/loader.img") bytes, sha256 $(sha256sum "$B/loader.img" | cut -c1-16)..."
    echo "report: $(grep -c '' "$B/report.txt") lines in $B/report.txt"
  done
  [ $fail -eq 0 ] || { echo "JUDGED: FAIL -- a build failed"; exit 1; }

  boot() {  # $1 config, $2 seconds, $3 output file
    timeout --foreground "$2" qemu-system-aarch64 -machine virt,virtualization=on -cpu cortex-a53 -nographic \
      -serial mon:stdio -device loader,file="$WORK/build-$1/loader.img",addr=0x70000000,cpu-num=0 -m size=2G \
      < /dev/null > "$3" 2>&1
    echo $?
  }
  echo "== boot debug (the system never halts: it is ended after 20 s, and its console is read)"
  rc=$(boot debug 20 "$BOOT")
  echo "qemu ended with $rc (124 is the timeout ending it, which is expected)"
  tr -d '\r' < "$BOOT" | sed 's/\x1b\[[0-9;]*m//g' > "$BOOT.plain" && mv "$BOOT.plain" "$BOOT"
  echo "console: $(grep -c '' "$BOOT") lines -> $BOOT"
  echo "== boot release (the verified configuration; it prints nothing)"
  rc2=$(boot release 10 "$WORK/release.boot")
  echo "qemu ended with $rc2; console bytes: $(stat -c %s "$WORK/release.boot"), all of it:"
  tr -d '\r' < "$WORK/release.boot" | sed 's/^/  | /'

  echo "== judged against machines/sel4_hello.expected"
  python3 - "$ROOT/machines/sel4_hello.expected" "$BOOT" <<'PY'
import sys
want=[l.rstrip('\n') for l in open(sys.argv[1]) if l.strip() and not l.startswith('#')]
got=[l.rstrip('\n') for l in open(sys.argv[2], errors='replace')]
i=0; missing=[]
for w in want:
    while i < len(got) and w not in got[i]: i+=1
    if i == len(got): missing.append(w); i=0; continue
    print("  found: "+w); i+=1
if missing:
    for m in missing: print("  MISSING (in order): "+m)
    print("JUDGED: FAIL -- %d of %d pinned lines" % (len(want)-len(missing), len(want))); sys.exit(1)
print("JUDGED: matches -- %d pinned lines, in order" % len(want))
PY
} 2>&1 | tee "$LOG"
exit "${PIPESTATUS[0]}"
