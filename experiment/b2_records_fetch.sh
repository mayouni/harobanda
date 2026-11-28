#!/bin/bash
# b2_records_fetch.sh -- bring the sixteen kernel CVE records of HAROBANDA-B2-REACHES-01 and -RANGES-01 into a
# fresh folder, from the kernel's own numbering authority (git.kernel.org, security/vulns.git), so that
# `harb advisories` can read them before and after the pin moves.
#
# stzlib-security read 51 records on 2026-11-15 (its feed, ONEHOUR-B2-FEED) and named these 16: the 6 that
# reached qemu_egress on 6.12.115 and the 10 harb could not tell. The feed's folder is not on this machine any
# more, so the records are brought again here, by id, and each one's sha256 is printed so the reading can be
# argued with. harb itself fetches nothing (ONEHOUR-1): this script is the person bringing them.
#
#   wsl -d Ubuntu -- bash /mnt/d/GitHub/harobanda/experiment/b2_records_fetch.sh
#
# Output: zig-out/b2-records/*.json and zig-out/wsl/b2_records_fetch.txt. Exit 0 only with all sixteen.
set -u
cd "$(dirname "$0")/.." || exit 1
mkdir -p zig-out/wsl
LOG=zig-out/wsl/b2_records_fetch.txt
DIR=zig-out/b2-records
rm -f "$LOG"; rm -rf "$DIR"; mkdir -p "$DIR"
REACH="98853 98978 98989 99076 99284 99288"
TELL="98449 98682 98683 98684 98685 98920 98996 99021 99086 99270"
{
  BASE=https://git.kernel.org/pub/scm/linux/security/vulns.git/plain/cve/published/2026
  n=0; fail=0
  for id in $REACH $TELL; do
    f="$DIR/CVE-2026-$id.json"
    if curl -4 -sSfL -o "$f" "$BASE/CVE-2026-$id.json"; then
      n=$((n + 1))
      echo "brought: CVE-2026-$id -- $(stat -c %s "$f") bytes, sha256 $(sha256sum "$f" | cut -c1-16)..."
    else
      echo "NOT BROUGHT: CVE-2026-$id from $BASE"; rm -f "$f"; fail=1
    fi
  done
  echo "records: $n of 16 in $DIR"
  [ $fail -eq 0 ] && echo "exit 0" || { echo "exit 1"; exit 1; }
} 2>&1 | tee "$LOG"
exit "${PIPESTATUS[0]}"
