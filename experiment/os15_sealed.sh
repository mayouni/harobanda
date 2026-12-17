#!/bin/bash
# os15_sealed.sh -- a sealed link between two boxes, and its wire recorded (SEALED-1, rung 5).
#
# The main box of a site (machines/seal_core.machine) and a small box (machines/seal_post.machine),
# set by machines/seal_site.fleet, booted together on one wire -- two QEMU processes joined by a
# socket netdev -- with every frame on the main box's side of the wire recorded (QEMU's
# filter-dump). Two rounds:
#
#   sealed    the small box with the key the fleet enrols. Its programs ask the main box for the
#             box's own name and get its SEALED address, ask a name nobody declared, and ask the kernel for a way
#             to the main box's PLAIN address and have none. The recording then holds no DNS packet
#             at all, neither name in any form, and packets of the sealed tunnel.
#   stranger  the same small box with a sealing key nobody enrolled: it still has its plain lease,
#             and its questions go unanswered -- the main box seals with the keys it was declared
#             and with no other.
#
# The keys are made at every run (32 bytes from /dev/urandom each) and written on each box's disk
# before its first boot (experiment/seal_seed.sh); their public halves (`harb seal pub`) go into
# COPIES of the two machine files and the fleet, in zig-out/sealed, and the fleet court judges the
# copy before anything boots. A repository cannot know a key made at each run (FRONT-2's shape).
#
#   wsl -d Ubuntu -- bash /mnt/d/GitHub/harobanda/experiment/os15_sealed.sh
#
# Log: zig-out/wsl/sealed.txt; the judged text: machines/sealed.expected. Exit 0 only on a match.
set -u
cd "$(dirname "$0")/.." || exit 1
R=$PWD
S=zig-out/cross/x86_64-linux-musl/harb
D=zig-out/sealed
LOG=zig-out/wsl/sealed.txt
PORT=${HARB_SEALED_PORT:-14667}
CORE_PH=c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0c0
POST_PH=0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a
mkdir -p zig-out/wsl
rm -f "$LOG"

# a boot.cmd onto the pair's own wire, and on the main box's side the recording of it
wire() { # $1 = boot.cmd, $2 = listen|connect, $3 = port, $4 = mac, $5 = pcap or empty
  local dump=""
  [ -n "$5" ] && dump=" -object filter-dump,id=fd0,netdev=n0,file=$5"
  sed -e "s|-netdev user,id=n0|-netdev socket,id=n0,$2=$([ "$2" = connect ] && echo 127.0.0.1):$3$dump|" \
      -e "s|-device virtio-net-pci,netdev=n0|-device virtio-net-pci,netdev=n0,mac=$4|" "$1"
}

# the main box is up when it has SAID it serves the link, never after a number of seconds
await_core() { # $1 = transcript, $2 = seconds
  local n=0
  while [ "$n" -lt $(( $2 * 4 )) ]; do
    grep -q 'boot: names lan -- site' "$1" 2>/dev/null && return 0
    sleep 0.25; n=$((n+1))
  done
  return 1
}

(
  [ -x "$S" ] || { echo "no Linux harb at $S -- zig build cross -j2 first"; echo "exit 1"; exit 1; }
  rm -rf "$D"; mkdir -p "$D"

  echo "=== the keys, made for this run ==="
  for k in core post stranger; do head -c 32 /dev/urandom > "$D/$k.key"; done
  CORE_PUB=$("$S" seal pub "$D/core.key") || { echo "no public half: $CORE_PUB"; echo "exit 1"; exit 1; }
  POST_PUB=$("$S" seal pub "$D/post.key") || { echo "no public half: $POST_PUB"; echo "exit 1"; exit 1; }
  echo "three keys of 32 bytes: the main box's, the small box's, and a stranger's nobody enrols"

  echo "=== the copies: the run's public halves in place of the placeholders ==="
  sed "s/$POST_PH/$POST_PUB/" machines/seal_core.machine > "$D/seal_core.machine"
  sed "s/$CORE_PH/$CORE_PUB/" machines/seal_post.machine > "$D/seal_post.machine"
  sed -e "s/$CORE_PH/$CORE_PUB/" -e "s/$POST_PH/$POST_PUB/" machines/seal_site.fleet > "$D/seal_site.fleet"
  for f in seal_core.machine seal_post.machine seal_site.fleet; do
    grep -q "$CORE_PH\|$POST_PH" "$D/$f" && { echo "$f: a placeholder is still in the copy"; echo "exit 1"; exit 1; }
  done
  echo "seal_core.machine, seal_post.machine and seal_site.fleet copied, every placeholder replaced"

  echo "=== the court, on the copy, before anything boots ==="
  if ! ROLL=$("$S" fleet "$D/seal_site.fleet"); then echo "the copy is refused:"; echo "$ROLL"; echo "exit 1"; exit 1; fi
  echo "the fleet copy is judged: every key the machines name is one it enrols"
  if ! CORE_MAC=$("$S" fleet "$D/seal_site.fleet" hardware core); then echo "$CORE_MAC"; echo "exit 1"; exit 1; fi
  if ! POST_MAC=$("$S" fleet "$D/seal_site.fleet" hardware post); then echo "$POST_MAC"; echo "exit 1"; exit 1; fi

  image() { # $1 = name, $2 = key
    HARB_NO_BOOT=1 HARB_MACHINE_FILE="$D/$1.machine" HARB_DISK_SEED=experiment/seal_seed.sh HARB_SEAL_KEY="$R/$D/$2.key" \
      bash experiment/os2_image.sh "$1" > "$D/image_$1_$2.txt" 2>&1
    if [ -f "zig-out/image/$1/boot.cmd" ] && grep -q '^seed: /seal.key' "$D/image_$1_$2.txt"; then
      echo "$1: image built with the $2 key seeded ($(grep -c . "zig-out/image/$1/expected") expected lines)"
    else
      echo "$1: IMAGE NOT BUILT -- see $D/image_$1_$2.txt"; echo "exit 1"; exit 1
    fi
  }
  OC=zig-out/image/seal_core
  OP=zig-out/image/seal_post

  round() { # $1 = label, $2 = port
    rm -f "$OC/transcript_$1.txt" "$OP/transcript_$1.txt" "$D/wire_$1.pcap"
    wire "$OC/boot.cmd" listen  "$2" "$CORE_MAC" "$R/$D/wire_$1.pcap" > "$OC/boot_pair.cmd"
    wire "$OP/boot.cmd" connect "$2" "$POST_MAC" ""                    > "$OP/boot_pair.cmd"
    ( cd "$OC" && timeout --foreground 150 bash boot_pair.cmd < /dev/null > "transcript_$1.txt" 2>&1 ) &
    local corejob=$!
    if await_core "$OC/transcript_$1.txt" 120; then
      ( cd "$OP" && timeout --foreground 120 bash boot_pair.cmd < /dev/null > "transcript_$1.txt" 2>&1 )
      echo "exit $?" >> "$OP/transcript_$1.txt"
    else
      echo "the main box never said it served the link -- see $OC/transcript_$1.txt"
    fi
    # the main box is a machine that waits: nothing but this ends it (and it closes the recording)
    pkill -f "socket,id=n0,listen=:$2" 2>/dev/null
    wait "$corejob" 2>/dev/null
  }

  echo "=== images ==="
  image seal_core core
  image seal_post post
  echo "=== round 1: the small box the fleet enrols ==="
  round sealed "$PORT"
  echo "=== round 2: the same small box with a key nobody enrolled ==="
  image seal_post stranger
  round stranger "$((PORT+1))"

  # one text from four boots and two recordings; each boot cut at its own first line, pids and
  # fingerprints made comparable (a fingerprint is this run's randomness: each distinct one is KEYn)
  section() { # $1 = file, $2 = prefix
    sed -e 's/\r$//' "$1" \
      | sed -n '/^.*boot: harb init/,$p' \
      | sed -e '1s/^.*boot: harb init/boot: harb init/' \
      | sed -E 's/pid ([2-9]|[1-9][0-9]+)\b/pid N/g' \
      | sed -e '/^qemu exit$/d; /^qemu exit [0-9]*$/d; /^exit [0-9]*$/d' \
      | sed -e '/terminating on signal/d' \
      | sed "s/^/$2: /"
  }
  recording() { # $1 = label
    python3 -I experiment/wire_read.py "$D/wire_$1.pcap" post.site sealedwitness.site | grep -v '^wire (this run' | sed "s/^/$1 /"
    python3 -I experiment/wire_read.py "$D/wire_$1.pcap" post.site sealedwitness.site | grep '^wire (this run' >&2
  }
  {
    echo "core: the main box, serving the link, sealing with the small box the fleet enrols:"
    section "$OC/transcript_sealed.txt" core
    echo "post: the small box, which asks through the seal:"
    section "$OP/transcript_sealed.txt" post
    recording sealed
    echo "stranger: the small box with a key nobody enrolled:"
    section "$OP/transcript_stranger.txt" stranger
    recording stranger
  } 2> "$D/counts.txt" \
    | perl -pe 's{fingerprint ([0-9a-f]{16})}{"fingerprint " . ($seen{$1} //= "KEY" . ++$n)}ge' > zig-out/wsl/sealed.normalised
  echo "--- the recordings, this run (not pinned)"; cat "$D/counts.txt"
  echo "--- transcript"; cat zig-out/wsl/sealed.normalised
  echo "=== judge ==="
  VERDICT=0
  if [ ! -f machines/sealed.expected ]; then
    echo "JUDGED: nothing pinned yet -- this run's text is at zig-out/wsl/sealed.normalised"; VERDICT=1
  elif diff -u machines/sealed.expected zig-out/wsl/sealed.normalised > zig-out/wsl/sealed.diff; then
    echo "JUDGED: the two boxes and the wire said what machines/sealed.expected says, line for line ($(wc -l < zig-out/wsl/sealed.normalised) lines)"
  else
    echo "JUDGED: FAIL -- the scene differs from machines/sealed.expected:"; cat zig-out/wsl/sealed.diff; VERDICT=1
  fi
  echo "exit $VERDICT"
  exit "$VERDICT"
) 2>&1 | tee "$LOG"
exit "${PIPESTATUS[0]}"
