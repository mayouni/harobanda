# machine — the machine declaration language, v0.1

A `.machine` file declares a machine whole: its profile, the
capabilities it grants and refuses, its mounts, its pins, and the
services it keeps alive. It declares; it does not compute. From a judged
declaration the boot plan is DERIVED (`harb plan`), and on a hosted
machine the same binary executes that plan as PID 1 (`harb init`).
This document is the normative text; `fixtures.json` beside it is the
judge (pin in `PINNING.md`); `machine.stzu` beside it is this language
declared in stzu, judged by stz's meta-court.

This v0.1 is the CONFORMANCE FLOOR: exactly rich enough to declare the
three profiles a machine can have — a hosted box (A2), an edge sensor
(A3), a touch phone (A4) — and to boot the first of them. Widening the
floor means adding fixtures first, prose second (the W discipline).

## Provenance (each decision has a source)

- **The Grammar Commons** (`ringua/docs/commons.md`, C6) adopted whole,
  as stzu did: `--` comments, double-quoted strings that may span lines
  with continuation whitespace folding to one space (A6), lower_snake
  identifiers, UPPER_SNAKE keywords, the mixed-case word refused at the
  tokenizer (R14), trailing commas (A8), CRLF never diagnosed (A7),
  RATIONALE mandatory on every declaration (R4).
- **stzu / ZML**: the declaration shape `DEFINE <KIND> <name> AS ( … )`
  verbatim, so a `.machine` file elevates to ZML by the same table stzu
  carries.
- **stzlib's System Foundation**
  (`stzlib/…/base/doc/design/SOFTANZA_SYSTEM_FOUNDATION.md`): the
  capability vocabulary is `stzSystemCapabilities`' nine names on its
  four-kind lattice, unchanged; "silence is refusal" is `stzSystemScope`'s
  down-constrain law (a target that does not grant, refuses).
- **ZinOS** (`zin/doc/vision/ZIN_OS_VISION_v1_0.md`): the two profiles
  Edge and Touch, kept, plus the hosted profile this repository adds
  (the Omarchy lesson: the first machine to own is a declared system
  over a vendored Linux, not a kernel).
- **The exemplar study's gaps** answered in the grammar: identity
  structural (G4: PROFILE/ARCH/KERNEL required), refusal phrasing as
  declared data (G3: `machine.stzu`'s REFUSAL declarations), reference
  resolution at check time (G6: AFTER and NEEDS), rejects carrying
  their expected fragment (G8).

## Lexical form (Commons C6)

- Comments: `--` to end of line. No block comment.
- Strings: double quotes only; may span lines; no escapes in v0.1.
- Numbers: unsigned decimal digits (PIN's GPIO seat is the one carrier).
- Identifiers: `[a-z_][a-z0-9_]*`, case-sensitive. Keywords and clause
  names: UPPER_SNAKE, reserved. A word that is neither is refused.
- Lists: `[a, b, c]` of words, or `["a", "b"]` of strings, trailing
  comma allowed, never mixed. `[]` is legal in either seat.
- Encoding UTF-8; LF and CRLF both accepted.

## Grammar (EBNF)

```
file        = declaration { declaration } ;
declaration = "DEFINE" kind IDENT "AS"
              "(" [ clauses ] ")" rationale ;
kind        = "MACHINE" | "SERVICE" | "CAPABILITY"
            | "MOUNT" | "PIN" | "NETWORK" | "USER" | "PEER" ;
rationale   = "RATIONALE" STRING ;         (mandatory)

clauses     = clause { "," clause } [ "," ] ;
clause      = CLAUSE_NAME value ;
value       = STRING | IDENT | NUMBER
            | name_list | string_list ;
name_list   = "[" [ IDENT  { "," IDENT  } [ "," ] ] "]" ;
string_list = "[" [ STRING { "," STRING } [ "," ] ] "]" ;
```

The value shape of every clause is fixed by its name (tables below); a
clause outside its kind's table is refused naming the allowed set
(R12); a clause given twice is refused (R30). `DEFINE` is the one verb
(R1, R3).

## The kinds

`FLEET`, `MEMBER`, `RETIREMENT`, `ROUTE`, `FRONT`, `RESIDENCY` and `MIRROR` are
kinds of this same language and are refused in a machine file by name
(R85-R87, R102, R207, R208, R250): a machine declares what ONE machine is, and
no machine can say who else is in its estate, which keys it has held,
which links are joined, which member the devices of a link are to trust
as their door, where the fleet's data stays, or which two machines are the
ends of one copy. Nor does a machine say
where IT stands: `TERRITORY` is a clause of a MEMBER and not of a
machine (R209), for the reason its hardware address is -- a machine file
is a design that images many devices, and where one of them stands is a
fact its deployment learns. They are the fleet grammar's,
`declarative/fleet/GRAMMAR.md` (FLT-1, RET-1, FWD-1, FRONT-2, TERR-1, MIR-1).
Which file a kind belongs
in is one EXHAUSTIVE switch, `belongsToFleet`, asked by both parsers --
never a condition that names the kinds, which is how a new one walks
past it: with the old `.FLEET or .MEMBER`, a machine file carrying a
RETIREMENT was not refused for a wrong reason, it was ACCEPTED.


### DEFINE MACHINE — exactly one, and first (R9, R10)

| clause | value | obligation |
|---|---|---|
| `PROFILE` | `hosted` \| `edge` \| `touch` | required |
| `ARCH` | `x86_64` \| `aarch64` \| `riscv32` \| `riscv64` \| `thumbv7em` | required (R11) |
| `KERNEL` | `linux` \| `none` \| `android` | required; must agree with the profile (R15) |
| `LIBC` | `musl` \| `none` \| `bionic` | optional; defaults by profile; a contradiction is refused (R31) |
| `BOARD` | hosted: `qemu_pc` \| `qemu_virt` \| `rpi4`; edge: `sim` \| `pico2` \| `pico2w` \| `esp32c6` | optional; each profile has its own menu and its own emulator board, and a board of the other profile is refused by name (R35, R51). A touch machine's device is the phone and declares none. Defaults: hosted by ARCH (`x86_64` → `qemu_pc`, else `qemu_virt`), edge → `sim` (A15). A board of another architecture is refused (R33, R52); an unknown board is refused (R34) |
| `IDENTITY` | string | optional, hosted only — the absolute path where this device's own key lives. PID 1 makes an Ed25519 pair there the first time the machine boots and loads it every time after. It must sit inside a declared PERSISTENT mount (R65), be absolute (R64), and the edge profile is refused it (R66): an edge device's key is MicroRing's, and its custody is the hardware's |
| `JOURNAL` | string | optional, hosted only — where this machine keeps its OWN record: one line per boot, hash-chained and signed by the device's key. Needs an `IDENTITY` to sign with (R67), must be absolute (R69) and must live on a declared persistent mount (R68). It records what the machine was and what it judged of itself, never what a world did |
| `FORWARD` | the word `yes` | optional, hosted only (R95) — this machine is the way from one of its networks to another: the kernel's own forwarding (`/proc/sys/net/ipv4/ip_forward`), switched on once every network is up and READ BACK before the boot says so. It forwards among **all** its networks and filters nothing, because the kernel decides by the interface a packet ARRIVES on and a list of networks here would name a perimeter nothing keeps. Saying nothing is not being the way: a machine on two links that does not say it never was. The word is `yes` (R96, R97), and a machine with fewer than two networks has nothing to forward between (R98, R99; a loopback is a network a machine declares and is not a way to anywhere, so it is not counted, R100). A machine that forwards is a way off every link it joins, so it cannot say `EGRESS none` for one of them (R101). Which links such a machine may join is a fact about a SET, and the fleet declares it (`ROUTE`, `declarative/fleet/GRAMMAR.md`); the boot line is `boot: forward -- between lan and core: ...`. The servers of the links it serves start AFTER that line, and offer the router and answer for the far links only if the switch read back as on: a promise about the way is made once the kernel has said there is one |
| `CLOCK` | string, a device path (`"/dev/rtc0"`) | optional, hosted only (R139) — the battery-backed clock this machine HAS, as the hardware it is: a plain path under `/dev` (R140-R142, R159) that is a real-time clock, `/dev/rtc` or `/dev/rtc` and a number -- reading a device opens it, and some devices are armed by being opened (R164) -- and an `IDENTITY` to sign with (R143), because a clock is read to SIGN what the machine is asked, and a time nobody signed is the epoch wearing a date's authority. A clock that no `NETWORK` of the machine reads as its time authority attests nothing (R144). Read when the machine is asked, never kept: the floor has no time of its own (TIME-1) |
| `TIME_FROM` | string `"a.b.c.d:port"` | optional, hosted only, with `TIME_KEY` (R151, R152) — whom this machine asks, after it has written an entry of its journal, how late that entry can be: an address and a port from 1 to 65535, each number spelled one way, with no sign, no separator and no leading zero (R153, R154, R162, R166, R167), a `JOURNAL` to date (R156), a network to ask over (R157) and a way there: the address is on a static link's own prefix, or that link has a GATEWAY and no EGRESS list, or an EGRESS destination covers it and that link has a GATEWAY to carry it (a route to another network is written through one, and with none declared none is written), or the link asks by dhcp, whose lease is the way (R168-R170; A41-A43). A machine that is itself a time authority asks nobody (R150) |
| `TIME_KEY` | string, 64 lowercase hex | optional, hosted only, with `TIME_FROM` — whose word this machine takes: the authority's Ed25519 public key, one spelling of 32 bytes (R155). An answer from anyone else on the wire is refused at the door, and the fleet court holds this key to the one the fleet enrols the authority as (FR58) |
| `MIRROR_OF` | string, an absolute path | optional, hosted only (R210) — the directory of a world this machine gives a copy of: plain names (R220), inside the `STATE` of a world that runs as an identity (R223), on a disk that survives the power (R224) and keeps owners (R225). Comes with `MIRROR_FOR` and a `NETWORK` that declares `MIRROR_SERVER` (R213, R214, R215), and an `IDENTITY` to sign with (R212). A machine gives a copy or takes one, never both (R211) |
| `MIRROR_FOR` | string, 64 lowercase hex | optional, with `MIRROR_OF` — the public key of the ONE device the copy is given to: one spelling of 32 bytes that is a key (R221, R222). A copy given to whoever asks would be a world's directory given to the link |
| `MIRROR_FROM` | string `"a.b.c.d:port"` | optional, hosted only, with `MIRROR_KEY` and `MIRROR_INTO` (R227-R229) — whom this machine takes a copy from: an address and a port, each number spelled one way (R231), a network to ask over (R235) and a way there (R234) |
| `MIRROR_KEY` | string, 64 lowercase hex | optional, with `MIRROR_FROM` — whose word this machine takes: the source's Ed25519 public key (R232, R233). A listing from anyone else on the wire is refused at the door, and the fleet court holds this key to the one the fleet enrols the source as (FR86) |
| `MIRROR_INTO` | string, an absolute path | optional, with `MIRROR_FROM` — where the copy is kept: plain names, on a disk that is writable (R240) and ext4 (R238, R239), in a MOUNT (R236) and not the root of one (R237), and where no name the floor makes for the copy (`machine.mirror_family`: the copy, its staging place, the copy it replaces for the length of a swap, the kept listing with its staging name, and the line about the last attempt with its own) lands on the key (R243), the record (R244), a directory a world owns (R241, R242) or a directory the key lives in (R245) |
| `MIRROR_EVERY` | number, seconds | optional, with `MIRROR_FROM` — how often the copy is asked for: 5 to 86400, 30 when nothing is said (R246, R247). Alone it says nothing (R230) |
| `SLOTS` | string, the boot partition's device (`"/dev/mmcblk0p1"`) | optional — the machine updates A/B: two slots on that partition, `config.txt` naming the committed one and, under `[tryboot]`, the other; PID 1 reads which slot it booted (`harb.slot=` on the cmdline), arms the watchdog, and commits a trial only once every service has started. Needs a board whose firmware can try a slot (`rpi4`; R41); an absolute device path (R42) |
| `CONSOLE` | string, a device | optional; defaults `/dev/console`, `uart0`, `logcat` by profile. **Hosted: a port the board HAS** (R91-R94) -- `qemu_pc` `/dev/ttyS0`..`/dev/ttyS3`, `qemu_virt` `/dev/ttyAMA0`, `rpi4` `/dev/ttyS1` (the mini-UART on the header pins; its PL011 goes to Bluetooth) -- or nothing, which is the kernel's own `/dev/console` and on the board is its first port (A25, A26). The kernel's boot line follows it: the card's `cmdline.txt` and the emulator's line both name the port, and the emulator listens on that port and no other. PID 1 then asks the kernel which device its console really is (`TIOCGDEV`) and says the declared line only when they agree; otherwise it says both, and the boot differs from its file (CON-1). Edge and touch: the substrate's; this repository neither boots nor narrates them, and does not check them |
| `SEAL` | string, an absolute path | optional, hosted only (R281) -- where this device keeps its SEALING key (SEALED-1, `doc/SEALED.md`): a Curve25519 key PID 1 makes the first time the machine boots and loads every time after, on a declared persistent mount (R284), never the file IDENTITY names (R283: one key signs, the other agrees keys) nor the JOURNAL. A plain absolute path (R282). It comes with a SEALED network and never alone (R285, R286). The kernel's WireGuard holds it in `seal0`, and PID 1 says the link is sealed only after reading the key back from the kernel |
| `CORES` | number, 2 to 64 | optional, hosted only (R186) — how many cores this machine has (TIM-1). The emulator is handed that count (`-smp`), and a board has what it has: a Raspberry Pi 4 says 4 (A48, R187). Saying nothing is one core, so `CORES 1` is refused as a second way of saying it (R183); 0 (R184) and more than 64 (R185) are refused. Core 0 is the machine's -- PID 1, the watchdog's feed and every world that reserves nothing -- so a reservation needs a second core (A46, R180). It is a clause of the machine and not of a service (R192) |

The BOARD names what the machine is built for. An edge machine's board
is MicroRing's vocabulary verbatim (`sim` is its simulator, `pico2` and
`pico2w` its tier-2 flagship, `esp32c6` its tier 3), because an edge
machine is PROJECTED onto that substrate and never imaged here:
`harb project` writes the `device.ring` a MicroRing project is, and
refuses a hosted machine; `harb image` refuses an edge one.

For a hosted machine the BOARD is what the image is built for: the
emulator court's machines (`qemu_pc` on x86_64, `qemu_virt` on aarch64)
or a real board.
`rpi4` is the Raspberry Pi 4 Model B — the commodity board chosen on
2026-09-12 for the Makeen box (`doc/PROVENANCE.md`): mainline kernel
support, an SD card, Ethernet, QEMU emulation of the same board so the
image is judged before the hardware is. Widening the menu is a
fixture-first act (A9, R33, R34 are the board's own).

The profile fixes the substrate: **hosted** runs on KERNEL linux with
LIBC musl (a vendored kernel, a static image, this binary as PID 1);
**edge** runs on KERNEL none with LIBC none (the binary is the device);
**touch** runs on KERNEL android with LIBC bionic (Android's kernel and
init; the launcher is the pack).

### DEFINE SERVICE — a process the machine keeps

| clause | value | obligation |
|---|---|---|
| `RUN` | string list, one word of the argv per string | required, non-empty (R28); a string is refused (R6) |
| `RESTART` | `never` \| `always` \| `on_failure` | optional, default `never` (R25) |
| `AFTER` | name list of services | optional; each resolves (R8), never itself (R27), never a cycle (R21) |
| `NEEDS` | name list of capabilities | optional; each must be declared AND granted (R17, R18) |
| `READY` | string | optional, daemons only — the absolute path the service creates when it is serving (R43, R44, R45), a plain one (R128, R129: no trailing slash, no `..`); PID 1 reads it without following a link and clears one an earlier boot left; see the readiness rule below |
| `HEALTH` | number (seconds) | optional — the window within which the daemon must REFRESH its READY path. Requires READY (R53); 0 is refused (R54), and so is a window longer than an hour. See the health rule below |
| `MEMORY` | number (mebibytes) | optional — the ceiling the KERNEL holds this world to. 0 is refused (R56), and so is a number big enough to be bytes by mistake. See the budget rule below |
| `CPU` | number (percent of ONE core) | optional — 50 is half a core, 200 is two of them. 0 is refused (R57), and so is more than sixteen cores' worth (R58) |
| `TASKS` | number | optional — how many TASKS the machine will hold for this world: cgroup v2's `pids.max`, which counts processes and threads TOGETHER because that is the only number the kernel keeps. A fork or a thread past it gets EAGAIN; the world is not killed. `TASKS 0` is refused (R83) and so is a count beyond four thousand (R84). The runtime's own housekeeping threads count against it, which is right: the machine is sizing the world |
| `SEES` | name list | optional — WHICH of the machine's declared mounts this world keeps sight of. `NEEDS [filesystem]` is the grant and this narrows it, so it is refused without that capability (R78); a mount this machine does not declare (R79), an empty list (R80), one named twice (R81), and a machine with no MOUNT at all (R82) are refused. Saying nothing keeps every declared mount, which is what every machine written before this clause did |
| `USER` | name | optional — a declared USER this service runs as; PID 1 drops to that uid and gid between fork and exec. A name that resolves to nothing is refused at check time (R46). Saying nothing is how a service runs as the machine itself |
| `STATE` | string list of absolute paths | optional — the directories this world OWNS (OWN-1): PID 1 makes each before the world starts, owned by the world's USER and closed to every other identity (mode 0700), and says so only after reading it back. Needs a USER (R104). Where each may be, and what sits near it, is the own-place rule below (R105-R138) |
| `PERIOD` | number (microseconds) | optional, hosted only (R171), with `DEADLINE`, `RUNTIME` and `CORE`: the four together or none (R172-R174) — the length of the window in which the world is given its time. 100 to 4194304, the kernel's own bounds (A50, A51, R179, R193). With the other three it becomes `SCHED_DEADLINE`, handed to the world by PID 1 before the exec, with reset-on-fork, so what the world spawns runs unreserved. A reservation and a `CPU` ceiling on one world contradict each other (R190). It is a clause of a service (R191) |
| `DEADLINE` | number (microseconds) | with `PERIOD` — how soon after the window opens the world's time is due: at least `RUNTIME` (R175) and at most `PERIOD` (R176) |
| `RUNTIME` | number (microseconds) | with `PERIOD` — how much of each window the kernel runs the world: at least 10 (R177, R178). The reservations on one core may ask together 90 % of it, counted as the kernel counts them (in 2^20ths of the period, truncated): the kernel keeps 5 % for what is not reserved and 5 % for the ordinary tasks' own server in the same ledger (A45, A47, R188, R189, R194). The bound is each core's on its own: two cores may each be given 90 % (A62), and a refusal names the core that crossed (R279). The same reservations are summed a second time by their DEADLINES -- each runtime over the shorter of its deadline and its period, the kernel's own density -- against the same 90 % (DENSITY-1, A63, R280): the kernel admits a set by its periods, and 200 us due in 500 beside 700 due in 1000 is 90 % by its periods, which the kernel admitted, and 110 % by its deadlines, which missed 923 of 1000 (TCK-1). The kernel's own bound is read first, so a set the kernel would refuse is refused in its words |
| `CORE` | number | with `PERIOD` — the core the world runs on, and no other: a core this machine has (R181, R182) and never core 0 (R180). PID 1 makes each reserved core a cpuset partition of its own (`root`), so each is its own scheduling domain, and reads it back before any world on it starts (TIM-1, TWO-CORES-1) |
| `PORTS` | number list, 1 to 8 ports | optional, hosted only (R195) — the TCP ports this world may bind, and no other (PORT-1): a Landlock rule set refuses every other port, above 1024 too, and the kernel's privilege for a port below 1024 is given only if one is declared. Needs a USER (R196) and `network` (R197); an empty list (R198), port 0 (R199), past 65535 (R200), a port named twice (R201), a port two worlds declare (R202, R226), more than eight (R203) and a list of anything but numbers (R204-R206) are refused (A52, A53) |
| `JOBS` | string, an absolute path | optional, hosted only, with `LIMIT` (R262) — makes this service a WORKER (WORKER-1): never started at boot, started once for each job placed in that directory, in a fresh folder, and ended after it. The directory is a plain absolute path (R271) in the `STATE` of the one other world that places the jobs (R272), and one worker takes one directory (R273, R276). A worker runs as a USER no other world uses (R261, R278), with `MEMORY` and `CPU` (R263, R264), no network, process or storage (R265-R267), `RESTART never` (R268), no `AFTER` (R269), no `STATE` (R270), and nothing comes `AFTER` it (R277) (A61) |
| `LIMIT` | number (seconds) | with `JOBS` — how long one job may run before PID 1 ends it: 1 to 3600 (R259, R260). A world with no `JOBS` has no limit (R258) |

### DEFINE USER — a declared identity

| clause | value | obligation |
|---|---|---|
| `UID` | number | required — 1..65534; **0 is refused** (R47), and uniqueness is enforced (R48) |
| `GID` | number | optional — defaults to the UID; 0 refused, range enforced (R50) |

Hosted machines only (R49): an edge machine runs one program and has no
identities to hand out, and a touch machine's identities are Android's.
A machine has no `/etc/passwd` until it declares one; then the image
derives `passwd` and `group` from exactly the declared set plus root,
with `/nonexistent` as every shell, because there is none. **Root is
what a service gets by saying nothing** — there is no way to declare a
root identity, so a service that needs the machine's own powers is
visibly the one with no USER line.

#### A world's own place — `STATE` (OWN-1)

An identity that is not root can write only in a directory it owns or one
the machine made open to everyone, and until `STATE` the machine owned
them all: every directory of the image is root's, so a server that wrote
a database or its own readiness signal ran as root, and the first real
one did. `STATE` names the directories a world owns. The court judges
them on the composed text, so a pack's `STATE` is refused at the line of
the pack that wrote it -- except an overlap with a directory the machine's
own service owns, which is reported at the machine's line:

- **only an identity owns anything** (R104): a world with no USER is the
  machine itself and owns every place; a plain absolute path of letters,
  digits, `.`, `_` and `-` between slashes, no name over 64 and the whole
  under 200 (R105-R110, R137, R138), because the path is walked by PID 1
  as root, printed into a transcript that is judged, and compared by the
  court as text
- **only where the machine can hand a directory over** (R111-R118, R133,
  R136): strictly inside `/run` (RAM), or inside a MOUNT that the world
  keeps (R114, R115: the same `Service.keeps` that decides what the
  confinement hides) with every mount above it kept too (R133: detaching
  a mount takes the mounts inside it along), ext4 or tmpfs (R117: vfat
  keeps no owners), not read-only (R116), and the INNERMOST mount holding
  the path (R118). `/run` itself, a mount's own root and the mounts the
  machine makes for itself (`/proc`, `/sys`, `/dev`) are the machine's
  (R112, R113, R136)
- **mounts are what they seem** (R134, R135): two mounts do not share a
  mount point, and a mount lying inside another is declared after it,
  because the machine mounts in the order written and a mount made over
  another hides it. The innermost mount holding a path is the one it lies
  on only on those terms
- **a directory has one owner** (R119-R121): no two STATE paths of one
  machine overlap, in one world or in two
- **a signal is a file, and who can write it decides whether it means
  anything** (R122-R124, R128, R129, R132): `READY` is a plain path for
  every service, since a spelling that reaches one file by two names (a
  trailing slash that names the directory itself, a `..` that leaves it)
  would be judged as one place and read as another; a USER world's sits
  DIRECTLY in a directory it owns, because the image makes every
  directory above a signal as root's and a world cannot create a file in
  one it does not own; and nobody's sits inside a directory another world
  owns, which could rewrite or delete it
- **the floor's own records are in no world's directory** (R125, R126,
  R130, R131): the owner of a directory can replace what is in it, so the
  machine's IDENTITY key and JOURNAL are where no world owns the
  directory (JRN-1), and are named in plain paths too, so that no
  spelling hides one

At boot, before any world starts, PID 1 walks each path from the root
with no symlink followed (a link anywhere on the way is a refusal, since
an owner given to whatever a link points at is an owner given to somebody
else's directory) and asks of every directory above the last that it be
the machine's: root's, and not writable by others unless the sticky bit
stops them taking what is not theirs, because the owner of a directory
can replace what is in it. It makes what is missing, gives the last
directory to the identity, closes it, and READS IT BACK as the kernel
says it, through the raw calls (the standard library's wrappers call
EINVAL and EBADF `unreachable`, which in the ReleaseSafe build this
binary ships in is a panic of PID 1 where a refusal in a line was owed).
The boot line `boot: state -- <world> owns <dirs> as <user> (uid:gid);
each made, then read back as that identity's, mode 0700` is said only if
every one matched. One that did not (a mount the kernel refused, a
read-only disk, a directory above it that is somebody else's) is said on
the console alone with its reason, and the world that was to own it does
not start (NS-1). Such a world is never READY, so the boot is never
judged and a trial is never committed (RDY-1's safe outcome, which is no
timer's): the console says why, and no verdict does.

PID 1 also reads a world's signal as root, in a directory the world may
own, so it reads it without following a link and takes a regular file
only: a link there could point at a neighbour's heartbeat and make a
world "ready" and "fresh" on somebody else's word. And it takes away a
signal an earlier boot left before the world exists, because a signal is
THIS boot's word; on a disk it would otherwise read as ready before the
world has run.

What it is not: it does not give a directory to two worlds (a hand-over
between worlds, which a shared exchange disk needs, is not built); it
does not change what is already inside a directory (a world whose
identity number changed between boots finds its old files owned by the
old number: no recursive chown); it makes the directory closed (0700) at
the moment it hands it over, and the owner can change that, and a restart
does not hand it over again; it does not make the machine's other
directories unwritable (a tmpfs mount's root is mode 1777, and a world
that keeps it can write there); and it grants nothing the world did not
declare (`NEEDS`) -- it is where a world may write, not whether it may
open a file.

#### Time — attested, never assumed (TIME-1)

The floor has no date and nothing on it gives it one: a machine's journal
is ORDERED and UNDATED, and a time the machine wrote itself would be the
epoch wearing a date's authority (JRN-1). A time reaches a record only as
a signed statement (STZ-OS-RULING-07), and three clauses of a MACHINE and
one of a NETWORK carry the two parties of it:

- **the authority** says it HAS a clock (`CLOCK`) and that it answers the
  time on a link (`TIME_AUTHORITY`). PID 1 reads the clock before it says
  so, and says so only if the hardware answered, with a reading that can be
  this decade (a clock that was never set reads the epoch, and the
  authority will not sign it); it reads the clock again for every question,
  and a clock that will not answer makes silence and never a time made up
- **the asker** says whom it asks and whose word it takes (`TIME_FROM`,
  `TIME_KEY`). After PID 1 has written the journal's entry it sends the
  digest of that entry's whole line -- signature and all, which nobody
  without the device's key can compute before the line is written, where
  the entry's own `hash=` is a hash of public bytes that anybody could
  compute, and ask the time of, in advance -- and keeps what comes back
  beside the journal only if the key verifies it and it is about THAT
  entry; an authority that is down, a wrong signer, and an answer about
  another entry each leave the record ORDERED and UNDATED, and none holds
  the boot back
- **the rules** are the court's and are all about who may say a time and
  who may take one: R139-R170 (A36-A43 accept a clock and an authority, an
  authority's lowest and highest port, an asker on the last port, and the
  three ways to an authority off the link)

What the floor then says is in words that cannot be mistaken for a date:
`harb journal` prints each entry as dated no later than a time, or as
ORDERED and UNDATED, and says the second of a machine that declares no
`TIME_FROM` at all (STZ-OS-RULING-07, item 4) -- from its second boot on,
because the first prints "no record yet" and stops, and only of a machine
that runs that witness: one that keeps a record and runs none, like
`makeen_box`, says nothing of time. It REPORTS a kept statement
that does not verify -- a line a power cut shortened, one signed under a
key since replaced -- and does not fail on it: time is advisory, an
authority that is down holds no boot back, and that witness is a service
whose exit gates a trial's commit. The auditor's verb, `harb time verify`,
is what exits 1. It is judged by
`experiment/os10_time.sh` (two machines on one wire, enrolment by hand,
and the negatives), the scene by a probe that puts five bugs back in a
scratch copy (`experiment/time_scene_probe.sh`), and its rules by a probe
that mutates each in a scratch copy (`experiment/time_probe.sh`). Named seams: authenticated network
time (NTS) as a source; a fleet with more than one authority; a lower
bound; an authority's key that is replaced (a rebuilt card makes a new
one, and the statements the old key signed are not taken by a fleet that
no longer enrols it); a holder of the DEVICE's key, who can compute its
own future lines and ask their time early; PID 1 waits up to six seconds
for an answer, once, after the verdict; and the authority answers any
datagram that asks, with no limit on how often, from a process that is
not confined (it is given nothing of PID 1's but its stdio and its socket).

#### A copy of a world's directory — the mirror (MIR-1)

A world keeps its records in a directory of its own (OWN-1), and the machine it
runs on is one machine: lose it and the records go with it. STZ-OS-RULING-19
orders what a fleet can answer with: **a declared copy of a world's directory on
another member, over a link the fleet names, verified by the fleet's keys.** The
floor copies and verifies files between declared places. What makes a copy
CONSISTENT stays the application's: a database copied while it is being written
is a copy of a torn file, and the floor cannot know what torn means for it.

Two machines are the two ends, and a machine is one end or the other, never both
(R211):

- **the source** says what it gives and to whom: the directory (`MIRROR_OF`), the
  one device it is given to (`MIRROR_FOR`, that device's public key), and the link
  and TCP port it is given on (`MIRROR_SERVER`, a clause of a NETWORK). The
  directory must lie in the `STATE` of a world that runs as an identity (R223), so
  that the court knows whose it is; on a disk that survives the power (R224) and
  keeps owners, which is ext4 (R225); a key with no directory to give is refused,
  never unwrapped (R254). The source signs, with its device key, a
  listing of every entry it gives and the digest of each file, and sends the bytes
  after it
- **the keeper** says whom it takes from and whose word it takes (`MIRROR_FROM`, an
  address and a port; `MIRROR_KEY`, the source's public key), where it keeps the
  copy (`MIRROR_INTO`) and how often it asks (`MIRROR_EVERY`, 5 seconds to a day,
  30 when it says nothing; R246, R247). The copy is kept on an ext4 disk that is
  writable, not at the root of the disk (R236-R240), where no world owns the place
  and where none of the names the floor makes beside the copy can land on the key,
  the record, the statements that date it, a mount or a world's directory
  (R241-R245, R255-R257)

Both ends SIGN -- the source its listing, the keeper its request -- so both need an
`IDENTITY` (R212), and a key is one spelling of 32 bytes that is a key (R221, R222,
R232, R233). An address and a port are each written one way (R231).

**The dangerous part is the walk, and it follows no link.** The floor reads a
world's directory as root, and the world can put anything in it. A floor that
followed a link there would hand the machine's own key to the first copy anyone
pulled. So every name below the directory is opened with `O_NOFOLLOW` from a
descriptor, and the source gives a file only if the WORLD owns it: a hard link to a
file of the machine's is a regular file with another owner, and is refused for it. A
pipe, a socket and a device are refused; so is a directory on another filesystem.
Whatever is wrong with one name makes the whole directory unmirrorable, and the
source says which -- to a request signed by the device it gives to.

**A copy is the last COMPLETE one, or none.** The keeper receives into a place of its
own beside the copy, holds each file to the digest the signed listing states while
it writes it, reads the whole of what it wrote back from the disk against the
listing, and only then swaps it in with renames. A power cut between two of them
leaves a state the next pull finishes or undoes. Beside the copy it keeps the signed
listing it was verified against and one line about its last attempt (`ok`, `silent`,
`refused`, `unverified`, `failed`), so a reader with the source's public key and no
secret can verify the copy for as long as it is kept.

What it says at boot, once the child that does it exists (a line that says where
the machine is, is said only after asking): `boot: mirror -- lan gives the files of
/data/ledger on 10.30.0.1:7400, only to a request signed by the one device whose key it was told ...`, or
`boot: mirror -- takes the files at 10.30.0.1:7400 into /data/copy every 5 s ...`.
The witnesses are `harb mirror check` (inside the keeper: the kept listing against
the key it was told, every file against its digest, `--fresh` to wait for an attempt
made after it began and say what it came to, `--follow` to exit 1 unless that attempt
reached the source) and `harb mirror verify` (anywhere: the fleet file, the listing
and the directory). The rules are R210-R257 (A54-A60 accept a source, a keeper at
its default, shortest and longest pace, a directory inside a STATE, a name beside
other names and a copy beside a journal); the pair is the fleet's, `declarative/fleet/GRAMMAR.md`. It is judged by
`experiment/os12_mirror.sh` (two machines on one wire, enrolment by hand, and the
negatives) and its rules by a probe that mutates each in a scratch copy
(`experiment/mirror_probe.sh`). Named seams: one mirror per machine; the bytes
cross the link in the clear and the exchange is bound to nothing but its two
nonces (integrity is the source's key; a host at the source's address can relay the
challenge and the request and read the copy that follows; confidentiality is the
link's); the copy is the last COMPLETE one, which can also be the last empty one
(no generations); every
pull moves every byte, and needs room for a second copy while it swaps; a source
that rolls its own directory back is its own word, since freshness reaches no
further than the request; there is no restore verb yet; the children are the
floor's own code running as root and not confined; only empty directories and
regular files are carried; and a mirror that stops mirroring does not stop the
machine's watchdog.

### DEFINE NETWORK — one interface, one way to an address

| clause | value | obligation |
|---|---|---|
| `INTERFACE` | string | required — the interface's name (`"eth0"`); one network per interface (R39) |
| `ADDRESS` | `dhcp` \| string `"a.b.c.d/n"` | required — a leased address, or a static address with its prefix; an address without its prefix is refused (R38) |
| `GATEWAY` | string `"a.b.c.d"` | optional, static only — a dhcp network learns its gateway (R37); not an address is refused (R40) |
| `EGRESS` | string list of destinations, or the word `none` | optional — how far this network REACHES. A list writes one route per destination and NO default route; `none` writes no route at all. Saying nothing is today's behaviour: a declared GATEWAY becomes a default route. `none` with a GATEWAY is refused (R60), an empty list is refused (R61), a destination is an address and a prefix, never a name (R62), and a list whose destinations together cover EVERY address is refused however it is spelled -- `0.0.0.0/0`, `10.0.0.0/0`, or `0.0.0.0/1` with `128.0.0.0/1` -- because everywhere already has a spelling: no EGRESS at all (R88-R90, STZ-OS-RULING-06); half the space is still a perimeter (A24). The rule's story is EGR-1 to EGR-3 in `experiment/PROTOCOL.md` |
| `DNS` | string list | optional, static only — the servers; a dhcp network learns them |
| `DOMAIN` | string | optional, static only — the name this link answers to, which makes this machine the link's own SERVER of addresses and names (`"makeen"`). A dhcp link is refused (R77): a machine that asks for its own address is not the one that hands them out. A domain is lowercase labels, digits and the hyphen, separated by dots. One machine answers for a domain once (R103): two links under one name would make a name on either a name on both, and a machine that is the way between them could never be asked for the far one by its full name |
| `TIME_AUTHORITY` | number, a UDP port | optional (TIME-1) — this machine answers the time on this link: `time? entry=<digest>` is answered with a statement it signs with its device key, that the entry with that digest existed no later than the time its `CLOCK` reads. 1024 to 65535 (R147, R160, R161), on a static address because the address a time question goes to is not a lease (R146), on one link (R148) that is not a loopback (R149), from a `CLOCK` it declares (R145), and asking nobody (R150). A clause of a NETWORK and not of a MACHINE (R158) |
| `MIRROR_SERVER` | number, a TCP port | optional (MIR-1) — this machine gives the copy of its `MIRROR_OF` on this link: 1024 to 65535 (R217), on a static address because the address a copy is asked of is not a lease (R216), on one link (R219) that is not a loopback (R218), and not a port a world declares in `PORTS` (R226). A clause of a NETWORK and not of a MACHINE (R248) |
| `SEALED` | string `"a.b.c.d/n"` | optional, with SEAL on the machine (R286) -- the sealed addresses of this link and this machine's own one (SEALED-1): an address and a prefix of 8 to 30 bits (R287), a network apart from the link's plain ADDRESS (R288), on one link per machine (R289). With a static ADDRESS the sealed link is the plain one's twin: the same prefix (R298), and the box's sealed address ends as its plain one does (R299), so its peers name it without a second address. PID 1 moves the plain interface into a namespace of its own, the carrier, makes `seal0` there and moves it home, so no program sees the plain wire (rung 4). What that wire cannot carry yet is refused on a sealed link: a GATEWAY (R301), an EGRESS (R302), a TIME_AUTHORITY (R303), a MIRROR_SERVER (R304); and on a machine that seals, FORWARD (R305) and TIME_FROM (R306) |
| `SEAL_WITH` | string, 64 lowercase hex | optional, with `SEAL_AT`, both or neither (R293, R294) -- on a SEALED link this machine does not serve (R296, R297): the sealing public key of the link's server, the one peer this box seals with |
| `SEAL_AT` | string `"a.b.c.d"` | with `SEAL_WITH` -- the server's plain address (R295), on the link (R300); the server's sealed address ends as this one does |

A NETWORK needs the `network` capability granted (R36: silence is
refusal, as for a service). A NETWORK is to the wire what a MOUNT is to
the disk: PID 1 brings every declared network up **before any service
runs**, in declaration order, and states the result — the address it
carries, the gateway it set, the lease it was given, or the refusal by
name. A dhcp network is served by a client in the one binary
(`src/netcfg.zig`: DISCOVER, OFFER, REQUEST, ACK, three tries); the
emulator court judges it against QEMU's user-mode network, whose
server leases `10.0.2.15` with router `10.0.2.2` and dns `10.0.2.3`.
Named seams: lease renewal, a DNS resolver, the box as a DHCP SERVER
for the phones, IPv6.

**AFTER waits for readiness, and the RESTART policy says what ready
means.** A service with `RESTART never` is a one-shot: it is ready when
it has exited 0, and if it exits otherwise, whatever comes AFTER it
never starts (init says so by name). A service with `RESTART always` or
`on_failure` is a daemon: it is ready as soon as it has been spawned —
**unless it declares `READY "<path>"`**, and then it is ready when it
CREATES that path: its own word that it is serving, rather than the
kernel's word that it was started. A daemon that never signals never
becomes ready; its dependents never start and are named at the end,
and an A/B trial never commits. There is no timer, by design: a timer
would race a boot, and a box that refuses to commit an update whose
world never came up is behaving correctly. READY is refused on a
one-shot (R43), must be absolute (R44), and one path signals for one
service (R45).

**A BUDGET is a ceiling the kernel holds, not a promise the world
keeps.** `MEMORY <mebibytes>` and `CPU <percent of one core>` are
written into a cgroup v2 group per world — a group is a directory, a
ceiling is a line of text in it — and the two behave differently on
purpose. Memory KILLS: a world that allocates past its ceiling is
SIGKILLed inside its own group, its neighbours never feel it, and PID 1
reaps it and applies the declared RESTART policy like any other death.
CPU THROTTLES: a world that wants more time waits for its next slice,
and nothing dies, so a held cpu ceiling appears in no transcript at
all. A machine that declares no budget mounts no cgroup filesystem and
asks its kernel for no controller: the plumbing a declaration did not
ask for is not built (BDG-1). `MEMORY` and `CPU` are a SERVICE's, never
a MACHINE's (R59) -- the machine's own total is the board's.

**HEALTH is that word, repeated.** A world can be alive and wedged: the
process is there, the kernel is content, and nothing is served. `HEALTH
<seconds>` is the window within which the daemon must REFRESH its READY
path, and it changes two things. PID 1 feeds the hardware watchdog only
while every world with a window is fresh — the first that goes stale is
named, the feed stops, and the board's reset into the committed slot is
the answer. The watchdog is PID 1's alone: it opens the device
close-on-exec before it spawns the first world, so no world inherits it
and none can keep the box fed or disarm it (WDG-1). And an A/B trial commits only once every such world has
been ready THROUGH one full window: "serving" measured at the instant
of the signal is not worth an update, "serving one window later" is.
Staleness LATCHES: a world that recovers does not resume the feed,
because a feed that resumed would hide exactly the fault the watchdog
exists for. HEALTH is measured on the READY path, so a service without
one is refused it (R53); a window of zero (R54) and a window longer
than an hour are refused as promises nobody would wait out. A world
that deletes its own signal is stale too (HLT-1).
The plan's order (A5) is the order in which services BECOME ELIGIBLE;
the boot transcript is the order in which they actually start. (Ruled
after OS-2's transcripts interleaved: AFTER had only ordered spawns —
`experiment/PROTOCOL.md`, OS-3.)

**The boot path has no shell.** A RUN whose program is a shell (`sh`,
`bash`, `dash`, `ash`, `zsh`, `fish`, `ksh`, `csh`, `tcsh`) is refused by
name (R5). The real guarantee is the image's — a profile ships no
shell — and this refusal is the grammar's echo of it: the declaration
cannot even ask.

### DEFINE PEER — somebody else on a link this machine serves

| clause | value | obligation |
|---|---|---|
| `NETWORK` | ident | required — a NETWORK declared in this file (R75) that declares a `DOMAIN` (R71) |
| `HARDWARE` | string | required — six pairs of hex, colon-separated (R74): what the machine recognises a returning device by. One device, one name |
| `ADDRESS` | string `"a.b.c.d"` | required — the one address this device is given. It must be on that link (R70), it may not be the machine's own (R73), and no two peers may share one (R72) |
| `SEAL` | string, 64 lowercase hex | optional, on a SEALED link only (R290) -- the box's sealing public key (R291): this machine, the link's server, seals what it sends it at its plain ADDRESS and takes from it only what comes from its sealed address; one key, one box (R292) |

A peer's NAME is its name on the wire, so it must be one: lowercase
letters, digits and the hyphen, not at either end (R76). The estate
writes `makeen_box` with an underscore and DNS cannot carry one, so the
court refuses rather than rewriting — a silently corrected name is a
name the author no longer knows.

**There is no pool and no range.** A machine that declares a `DOMAIN`
serves exactly the peers declared beside it and nobody else: an
undeclared device asking for an address gets silence, and its own
transcript says `no lease after 3 tries (no server answered on this
network)`, which is the truth about a network it was never declared on.

That is the whole design, and it is a removal rather than a feature.
The register of who has which address cannot be lost at a reboot,
because there is no register — there is this file, in git, judged by
the court before the image was built. The lease is offered as INFINITE
(option 51, `0xffffffff`) for the same reason: the address is this
device's because it was declared, not because a timer has not run out.

The machine offers ITSELF as the resolver (option 6) and gives the
domain (option 15), and sends a **router option only if it forwards**
(`FORWARD`, FWD-1): a box that named itself the way out without being
one would be lying to every device on the link. A name it does not
serve is answered `NXDOMAIN`, never forwarded upstream — the box speaks
for its own link, for the links it is the way to (by their FULL names
only: a bare word is a name on THIS link), and is silent about the rest
of the world.

`harb ask <name>` is the witness, and `experiment/os6_names.sh` boots
the pair that proves it: `machines/makeen_names.machine` serving,
`machines/caisse_makeen.machine` asking, and the same image booted a
second time with a hardware address nobody declared, getting nothing.

### DEFINE CAPABILITY — the name is the capability

| clause | value | obligation |
|---|---|---|
| `GRANT` | `yes` \| `no` | required (R23) |

The NAME is drawn from stzlib's closed menu (R16), each on its kind of
the lattice:

| capability | kind |
|---|---|
| `filesystem` `process` `network` `environment` `dynamic_load` `gpio` | effectful |
| `threads` | compute |
| `clock` | sensing |
| `inference` | inference |

**Silence is refusal.** A capability no declaration mentions is not
granted; a service that NEEDS it is refused at check time (R17). A
capability declared `GRANT no` is a stated fact of the machine, printed
in the plan as `refuse`, and needing it is refused too (R18).

### DEFINE MOUNT — a filesystem at an absolute path

| clause | value | obligation |
|---|---|---|
| `AT` | string, absolute (R24) | required |
| `FS` | `proc` `sysfs` `devtmpfs` `tmpfs` `ext4` `vfat` `littlefs` | required; by profile — hosted: all but littlefs; edge: littlefs, vfat, tmpfs (R22); touch: no mounts at all (R26) |
| `DEVICE` | string | required for ext4, vfat, littlefs (R29) |
| `OPTIONS` | name list from `rw` `ro` `noatime` `nosuid` `nodev` `noexec` | optional |

The hosted profile mounts `proc`, `sysfs`, `devtmpfs` IMPLICITLY before
any declared mount; the plan prints them marked implicit.

### DEFINE PIN — a GPIO line

| clause | value | obligation |
|---|---|---|
| `GPIO` | number | required |
| `MODE` | `in` \| `out` | required |

A PIN requires the `gpio` capability declared and granted (R20). The
touch profile owns no pins.

## The checks (the court)

1. Closure at every layer — verb, kind, clause, every menu value: each
   refused by name, with the line.
2. One MACHINE, first.
3. One namespace, no duplicates (R7).
4. Profile coherence — kernel, libc, filesystems, mounts, pins.
5. References resolve at check time — AFTER to a service, NEEDS to a
   granted capability; no self-reference, no cycle.
6. Required clauses present; value shapes as tabled.

## The refusal channel

`machine (line N): message` — one shape for tokenizer, parser and
check refusals. Every refusal names its reason and the fixtures carry
the fragment each must contain: refusing for the wrong reason is a
failure, and the court's first run convicted this very implementation
on one refusal's wording (PINNING.md).

## The derived plan

From a judged machine, in this order: the console; the profile's
implicit mounts; the declared mounts in declaration order; every
capability, granted or refused; the pins; the services in AFTER order,
declaration order breaking ties (A5). The plan is text before it is an
act — stzlib's rehearse-plan-commit law carried down to the boot.

## Refused, by design

- No shell, no command string, no eval: a service is an argv.
- No logic: nothing in a `.machine` file computes, loops or branches.
- No package manager, no init scripts, no `ExecStartPre`: what a
  machine runs is the closed list of its SERVICE declarations.
- No open escape form: no clause denotes host code or I/O.

## Named seams (stated, not hidden)

- **What a world may SEE** — since NS-1, MNT-1 and PID-1 the kernel
  holds a world to what its `NEEDS` left out: no `network` is an empty
  network namespace, no `filesystem` is a mount namespace with every
  declared MOUNT detached, and no `process` is both a seccomp filter on
  fork and a process table of the world's own, where the other worlds
  have no pids at all. `process` is stzlib's "spawn and manage", and
  managing is inspecting and signalling as much as starting. Still open:
  `threads`, which is read and deliberately not enforced at the kernel
  and never will be here: it asks WHO ASKED for a thread, which only the
  runtime knows. Since THR-1 the question a floor can answer has its own
  clause -- `TASKS`, how many the machine will hold -- and the capability
  stays the runtime's to refuse. Per-world choice of which mount to keep
  is `SEES` since SEE-1.
- **What no world may do at all** — SYS-1 refuses every world, whatever
  it declared, the calls that would let it change the machine it runs
  on: mount and unmount, the module and kexec calls, reboot, the clock
  setters, the host name, `unshare` and `setns`, `ptrace`, swap, `bpf`,
  `syslog`, `acct` and `mknod`. No clause grants these because no
  declaration should ask. It is a named closed DENY list and not a claim
  that everything else is safe; a default-deny allowlist is the strong
  form and is not built.
- **Users and identities** — a service runs as a declared `USER` since
  USR-1, and since OWN-1 it owns the directories it names (`STATE`) and
  signals from one. Still open: supplementary groups and a service's
  umask; **a directory two worlds share** (a model world and the desk
  that asks it questions, meeting on an exchange disk: each world's
  directory is closed to the other today, and a hand-over between them
  is a fixture-first widening); and what is already INSIDE a directory
  when its owner's number changes. The per-DEVICE identity (MicroRing's
  Ed25519 per device is the precedent) is `IDENTITY`, a different thing.
- **Network declaration** — done (NET-1). What is still queued on it:
  wifi credentials by reference, IPv6, and lease RENEWAL (a served
  address is infinite by declaration, but a leased one is not).
- ~~**Forwarding** — a machine that serves a link does not route between
  links. A `FORWARD` clause would be an act and would be declared; none
  exists, so no machine forwards.~~ **Closed (FWD-1)** by `FORWARD`:
  declared, read back, and judged by a boot of three machines on two
  wires. What is still open: **a packet filter** (a machine that
  forwards filters nothing, and says so in its boot line), and a
  forwarder's per-NIC hardware addresses, which no declaration can say.
- **Edge boot** — the edge profile is declarable and judged, not yet
  bootable: its substrate is MicroRing's (MicroZig, the flash
  filesystem), and `harb init` refuses it by name.
- **Touch** — declarable, judged; the AOSP profile is ZinOS Touch's
  design, unbuilt.
- **A solution's services** — since PLC-1 they can be written apart from
  any machine, in a pack, and placed on one by `harb place`, which hands
  the composed text to THIS court: a pack's `NEEDS`, `SEES`, `USER` and
  `AFTER` are judged by the rules above and by nothing else. A pack is a
  third file of this language; see `declarative/pack/GRAMMAR.md`.
- **The image** — `harb image` (kernel + this binary + the declared
  services into one bootable artifact) is the next act; see
  `doc/ARCHITECTURE.md`.

## Conformance

`fixtures.json` beside this file is the judge: accepts with structural
expectations, rejects with expected fragments, and how many of each is
in the scoreboard of `PINNING.md` (a count written here would be a
second place that has to agree). One runner exists today:

- Zig: `zig build court` (parser: `src/machine.zig`, plan: `src/plan.zig`)

PINNING: see `PINNING.md` beside this file.
