#!/bin/bash
# sel4_hello_twice.sh -- the scene run as a judge must be (SEL4-1): clean, it matches its pin; with the domain
# made to say something else, it must be judged FAIL and exit 1. A judge that always convicts is as useless
# as one that never does (VDCT-1).   -> zig-out/wsl/sel4_hello_twice.txt
cd "$(dirname "$0")/.." || exit 1
OUT=zig-out/wsl/sel4_hello_twice.txt
rm -f "$OUT"
bash experiment/sel4_hello.sh > /dev/null 2>&1; clean=$?
cp zig-out/wsl/sel4_hello.txt zig-out/wsl/sel4_hello.clean.txt
SEL4_SAY="hello, there" bash experiment/sel4_hello.sh > /dev/null 2>&1; broken=$?
cp zig-out/wsl/sel4_hello.txt zig-out/wsl/sel4_hello.broken.txt
{
  echo "clean run: exit $clean -- $(grep '^JUDGED' zig-out/wsl/sel4_hello.clean.txt)"
  echo "broken run: exit $broken -- $(grep '^JUDGED' zig-out/wsl/sel4_hello.broken.txt)"
  grep 'MISSING' zig-out/wsl/sel4_hello.broken.txt
  if [ $clean -eq 0 ] && [ $broken -eq 1 ]; then echo "PROBE: the pin passes the boot and convicts the broken one"; exit_code=0
  else echo "PROBE: FAIL"; exit_code=1; fi
  echo "exit $exit_code"
} > "$OUT" 2>&1
grep -q '^exit 0$' "$OUT"
