#!/bin/bash
# seal_probe.sh -- the sealed link's scene, probed (SEALED-1, rung 5): the pin must match, and four things put
# wrong must each be refused on the line that names them.
#
# experiment/os15_sealed.sh is the judge of the sealed link between two boxes. A pin that has only ever been
# seen to match is a claim (VDCT-1), so this runs the scene on the production source first, in a scratch copy
# of what this repository publishes, then puts one thing wrong at a time in the copy's source, rebuilds the
# Linux harb there, and runs the copy's scene again:
#
#   m1  the kernel is handed no peers (seal0 keyed with an empty list)      the small box: seal0 holds 0 peer(s),
#                                                                           and 1 were declared -- nothing sealed
#   m2  the names server answers plain addresses on a sealed link           the small box: post.site is
#                                                                           192.168.10.20, a plain address
#   m3  the lease names the server's plain address as the resolver          the small box is told to ask names
#                                                                           at 192.168.10.1, which no program
#                                                                           can reach
#   m4  no carrier: a sealed link is brought up the plain way               a program on the small box has a
#                                                                           route to the main box's plain address
#
# Each mutant must differ from the source, compile, and FAIL the scene on its named line -- never merely fail.
#
#   wsl -d Ubuntu -- bash /mnt/d/GitHub/harobanda/experiment/seal_probe.sh [m1 m2 m3 m4]
#
# About five scenes long (each about three minutes, after a build of about a minute and a half); with names it
# runs the production scene and those, and PRINTS the ones it skipped. One heavy job at a time. It uses
# $HOME/harb-seal-probe and the kernel cache under $HOME, never this repository's zig-out.
#
# Log: zig-out/wsl/seal_probe.txt, this run's or absent. Exit 0 only if the production scene matches its pin and
# every mutant that was run is convicted by its line.
set -u
cd "$(dirname "$0")/.." || exit 1
R=$PWD
S=$HOME/harb-seal-probe
Z=$HOME/harb-zig/zig-x86_64-linux-0.15.2/zig
LOG=$R/zig-out/wsl/seal_probe.txt
ALL="m1 m2 m3 m4"
WANT=${*:-$ALL}
for w in $WANT; do case " $ALL " in *" $w "*) ;; *) echo "usage: seal_probe.sh [$ALL]"; exit 2 ;; esac; done
mkdir -p "$R/zig-out/wsl"
rm -f "$LOG"
(
  [ -x "$Z" ] || { echo "no Linux zig at $Z -- run experiment/zigcc_fetch.sh first"; echo "exit 1"; exit 1; }
  rm -rf "$S"; mkdir -p "$S"
  git -c safe.directory='*' -C "$R" ls-files -z --cached --others --exclude-standard \
    | (cd "$R" && tar --null -T - -cf -) | tar -xf - -C "$S" || { echo "copy failed"; exit 1; }
  # the kernel's tarball and its pin are not published (gitignored): the copy borrows them, read only
  mkdir -p "$S/vendor" && ln -s "$R/vendor/linux" "$S/vendor/linux" || { echo "could not borrow vendor/linux"; exit 1; }
  cd "$S" || exit 1
  [ -f machines/sealed.expected ] || { echo "no pin for the sealed scene: nothing to probe against"; exit 1; }
  verdict=0
  SCENE=zig-out/wsl/sealed.txt

  build() {
    local t0=$SECONDS
    "$Z" build cross -j2 > "$S/build.txt" 2>&1
    local rc=$?
    echo "    built in $((SECONDS - t0)) s"
    return $rc
  }
  scene() {
    local t0=$SECONDS
    rm -f "$SCENE"
    bash experiment/os15_sealed.sh > /dev/null 2>&1
    RC=$?
    echo "    the scene ran $((SECONDS - t0)) s, exit $RC: $(grep -m1 '^JUDGED' "$SCENE" 2>/dev/null | cut -c1-110)"
  }
  wants() { case " $WANT " in *" $1 "*) return 0 ;; *) echo "=== $1 $2 -- SKIPPED (not named on the command line) ==="; return 1 ;; esac; }

  echo "=== the production source: its own scene, built and run in the copy, against its pin ==="
  if ! build; then echo "THE PRODUCTION SOURCE DOES NOT BUILD"; grep -m5 'error:' "$S/build.txt"; echo "exit 1"; exit 1; fi
  scene
  if [ "$RC" -ne 0 ] || ! grep -q '^JUDGED: the two boxes and the wire said' "$SCENE" 2>/dev/null; then
    echo "THE PRODUCTION SOURCE FAILS ITS OWN SCENE IN THE COPY: no mutant can be convicted by a scene that is red already"
    tail -5 "$SCENE"; verdict=1
  fi

  # $1 = label, $2 = the file, $3 = the sed program, $4 = the line the scene's transcript must carry, $5 = what
  mutant() {
    local label=$1 file=$2 prog=$3 line=$4 what=$5
    wants "$label" "$what" || return
    echo "=== $label: $what ==="
    cp "$file" "$file.orig"
    sed -i "$prog" "$file"
    if cmp -s "$file" "$file.orig"; then echo "the mutation did not apply"; verdict=1; cp "$file.orig" "$file"; rm -f "$file.orig"; return; fi
    if ! build; then
      echo "MUTANT DID NOT COMPILE ($label): that convicts nothing"; grep -m3 'error:' "$S/build.txt"; verdict=1
    else
      scene
      if [ "$RC" -eq 0 ]; then echo "MUTANT SURVIVED ($label): the scene matched its pin with the thing put wrong"; verdict=1
      elif grep -q -- "$line" "$SCENE"; then
        echo "convicted: the scene differs, and says why:"; grep -m1 -- "$line" "$SCENE" | cut -c1-170
      else
        echo "MUTANT NOT CONVICTED BY ITS LINE ($label: wanted '$line')"; grep '^[+-]' "$SCENE" | head -12 | cut -c1-160; verdict=1
      fi
    fi
    cp "$file.orig" "$file"; rm -f "$file.orig"
  }

  IN=src/init.zig; NM=src/names.zig
  mutant m1 "$IN" 's|machine.seal_port, wg_peers\[0..want\])|machine.seal_port, wg_peers[0..0])|' \
    'holds 0 peer(s), and 1 were declared' \
    'the kernel is handed no peers'
  # (the first m2 removed the whole sealed mapping, which turned the RESOLVER plain as well: convicted, and not on
  # its line -- the probe's own expectation was wrong; this one changes the answer and nothing else)
  mutant m2 "$NM" 's|if (self.qualified(p, q)) return self.named(p.ip);|if (self.qualified(p, q)) return p.ip;|' \
    'post: ask post.site -- 192.168.10.20' \
    'the names server answers plain addresses on a sealed link'
  mutant m3 "$NM" 's|putIp(out, \&j, OPT_DNS, link.named(link.self_ip));|putIp(out, \&j, OPT_DNS, link.self_ip);|' \
    'dns \[192.168.10.1\]' \
    'the lease names the plain resolver'
  mutant m4 "$IN" 's|            if (n.sealed != null) {|            if (false and n.sealed != null) {|' \
    'post: reach 192.168.10.1 -- a route exists' \
    'no carrier: a sealed link brought up the plain way'

  echo "=== verdict ==="
  if [ "$verdict" -eq 0 ]; then
    echo "PROBED: the production scene matches its pin, and each thing put wrong that was run is refused on the line that names it"
  else
    echo "PROBE FAILED"
  fi
  echo "exit $verdict"
  exit "$verdict"
) 2>&1 | tee "$LOG"
exit "${PIPESTATUS[0]}"
