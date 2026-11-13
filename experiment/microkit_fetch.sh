#!/bin/bash
# microkit_fetch.sh -- fetch the seL4 Microkit kit vendor/PIN.md pins, verify it by digest, extract it (SEL4-1).
#
# Step 1 of doc/SEL4.md section 8. The kit is vendored the way Caddy and the kernel are -- by DIGEST, never
# committed: fetched from the release, refused unless its sha256 is the one vendor/PIN.md records, and
# extracted into $HOME/harb-sel4 inside WSL (never on the Windows mount: drvfs is an order of magnitude
# slower). vendor/microkit/ keeps the archive (gitignored) and PIN.txt, the record of what was taken.
#
#   wsl -d Ubuntu -- bash /mnt/d/GitHub/harobanda/experiment/microkit_fetch.sh
#
# HARB_MIRROR=<dir> takes the archive from a restored mirror and asks the network nothing.
# Output: zig-out/wsl/microkit_fetch.txt. Exit 0 only with a verified archive, extracted.
set -u
cd "$(dirname "$0")/.." || exit 1
mkdir -p zig-out/wsl vendor/microkit
LOG=zig-out/wsl/microkit_fetch.txt
rm -f "$LOG"
{
  NAME=$(awk -F'`' '/^\| tarball \| `microkit-sdk-/ {print $2; exit}' vendor/PIN.md)
  SUM=$(awk -F'`' '/^\| tarball \| `microkit-sdk-/ {f=1} f && /^\| sha256 \|/ {print $2; exit}' vendor/PIN.md)
  VER=$(echo "$NAME" | sed -E 's/^microkit-sdk-([0-9.]+)-linux-x86-64\.tar\.gz$/\1/')
  case "$NAME" in
    microkit-sdk-*-linux-x86-64.tar.gz) ;;
    *) echo "vendor/PIN.md names no microkit kit -- refused"; exit 1 ;;
  esac
  if ! echo "$SUM" | grep -qE '^[0-9a-f]{64}$'; then
    echo "vendor/PIN.md has no sha256 of 64 hex for $NAME -- refused"; exit 1
  fi
  URL="https://github.com/seL4/microkit/releases/download/$VER/$NAME"
  echo "pin: $NAME"
  echo "sha256: $SUM"
  if [ -n "${HARB_MIRROR:-}" ]; then
    [ -f "$HARB_MIRROR/$NAME" ] || { echo "the mirror at $HARB_MIRROR holds no $NAME -- refused"; exit 1; }
    cp "$HARB_MIRROR/$NAME" "vendor/microkit/$NAME.part" && mv "vendor/microkit/$NAME.part" "vendor/microkit/$NAME" || { echo "copy from the mirror failed"; exit 1; }
    URL="the mirror at $HARB_MIRROR"
    echo "taken from the mirror at $HARB_MIRROR: the network not asked, the pin is the judge"
  elif [ ! -f "vendor/microkit/$NAME" ]; then
    echo "fetching $URL"
    curl -4 -sSfL -o "vendor/microkit/$NAME.part" "$URL" || { echo "fetch failed"; rm -f "vendor/microkit/$NAME.part"; exit 1; }
    mv "vendor/microkit/$NAME.part" "vendor/microkit/$NAME"
  else
    echo "already here: vendor/microkit/$NAME"
  fi
  GOT=$(sha256sum "vendor/microkit/$NAME" | awk '{print $1}')
  if [ "$GOT" != "$SUM" ]; then
    echo "REFUSED: vendor/microkit/$NAME has sha256 $GOT, and the pin says $SUM"
    rm -f "vendor/microkit/$NAME"
    exit 1
  fi
  echo "verified: sha256 matches the pin ($(stat -c %s "vendor/microkit/$NAME") bytes)"
  DEST=$HOME/harb-sel4
  rm -rf "$DEST/microkit-sdk-$VER"
  mkdir -p "$DEST"
  tar -xzf "vendor/microkit/$NAME" -C "$DEST" || { echo "the archive did not extract"; exit 1; }
  [ -x "$DEST/microkit-sdk-$VER/bin/microkit" ] || { echo "the archive holds no bin/microkit"; exit 1; }
  echo "extracted: $DEST/microkit-sdk-$VER"
  echo "boards: $(ls "$DEST/microkit-sdk-$VER/board" | tr '\n' ' ')"
  {
    echo "tarball $NAME"
    echo "sha256 $SUM"
    echo "fetched $(date -u +%Y-%m-%dT%H:%M:%SZ) from $URL"
  } > vendor/microkit/PIN.txt
  echo "record: vendor/microkit/PIN.txt"
  echo "exit 0"
} 2>&1 | tee "$LOG"
exit "${PIPESTATUS[0]}"
