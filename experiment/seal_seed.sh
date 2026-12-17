#!/bin/bash
# seal_seed.sh -- a box's sealing key, written on its disk before its first boot (SEALED-1, rung 5).
#
# Run by os2_image.sh when HARB_DISK_SEED names it, with the image directory as its one argument,
# after the disks are made and before the boot. HARB_SEAL_KEY names the 32-byte key the scene
# made; it is written to the disk behind /dev/vda as /seal.key -- which the machine's MOUNT makes
# /data/seal.key, the file its SEAL names -- owned by the machine (0:0) and closed (0600). PID 1
# then finds a whole key there and says "already on this device": enrolment by hand, before the
# boot, as the front's root is seeded (FRONT-1).
set -u
OUT=$1
cd "$(dirname "$0")/.." || exit 1
KEY=${HARB_SEAL_KEY:?the scene names the key in HARB_SEAL_KEY}
[ -f "$KEY" ] && [ "$(stat -c %s "$KEY")" = 32 ] || { echo "seed: $KEY is not a 32-byte sealing key"; exit 1; }
IMG=$(awk '!/^#/ && $2 == "/dev/vda" {print $5; exit}' "$OUT/disk.list")
[ -n "$IMG" ] && [ -f "$OUT/$IMG" ] || { echo "seed: no disk for /dev/vda in $OUT/disk.list"; exit 1; }
D="$OUT/$IMG"
run() { debugfs -w -R "$1" "$D" > /dev/null 2>&1 || { echo "seed: debugfs refused: $1"; exit 1; }; }
run "write $KEY /seal.key"
run "set_inode_field /seal.key mode 0100600"
# read it back: a seed that did not take is a scene that compares nothing (MIR-1)
debugfs -R "cat /seal.key" "$D" 2>/dev/null | cmp -s - "$KEY" || { echo "seed: /seal.key on $IMG is not the key"; exit 1; }
echo "seed: /seal.key on $IMG -- 32 bytes, closed (0600), read back"
