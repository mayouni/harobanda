# A kernel of our own, in Rust — a study

*Written 2026-12-02 on the author's word: "I want to explore this
alternative for you, to make our own OS tailored strictly on our needs and
better serving our vision", said as he starts moving the Softanza engine
from Zig to Rust. Measured that day in this repository (harobanda
8edc977): the kernel calls `harb` makes and the kernel files each machine
compiles. Read that day, through a web search and not on the projects' own
pages: where Asterinas, Redox, Hubris and Rust inside Linux stand. Nothing
was built for this study. It proposes; it rules nothing.*

## 1. The question, in plain terms

A **kernel** is the program that runs first and owns the hardware: it
decides which program runs on which core, which memory each may touch,
and how a program reaches a disk or a network card. Harobanda does not
write one today. It takes Linux, the kernel nearly every server and phone
runs, compiles only the parts a machine file asks for, and puts its own
program, `harb`, on top as the first process (PID 1). `doc/VISION.md`
says why: "A kernel is written where no Linux fits (a Cortex-M4), and
nowhere else."

The question is whether Harobanda should write its own kernel instead, in
Rust, shaped by the machine file rather than adapted to it.

## 2. What Harobanda takes from Linux today — measured

- **The calls.** `harb` (34 source files, 29,082 lines of Zig) makes
  about 75 distinct calls into the kernel: 61 through Zig's Linux layer
  (`open`, `mount`, `unshare`, `seccomp`, `sched_setattr`, `socket`,
  `reboot`, ...), the rest through the portable layer and a few raw
  numbers (Landlock, the POSIX timer check). It reads or writes about 25
  kernel files and devices: `/proc/cmdline`,
  `/proc/sys/net/ipv4/ip_forward`, the `cgroup` tree, `/dev/watchdog`,
  `/dev/rtc0`, the consoles, the disks.
- **The mechanisms.** Behind those calls sit the parts of Linux each
  promise rests on: namespaces (a world sees only its own processes,
  disks and network), seccomp (calls refused to every world), Landlock (a
  world held to its files and its ports), cgroups v2 (memory, processor
  and task ceilings, and one partition per reserved core),
  `SCHED_DEADLINE` and the `PREEMPT_RT` kernel (reserved time), the
  TCP/IP stack, ext4, vfat and tmpfs, the virtio drivers of the emulator,
  and on the Pi 4 the SD card, the Ethernet, the watchdog and the serial
  ports.
- **The size.** The kernel compiled for a machine holds 2,763 source
  files (`qemu_hello`, no network), 3,061 (`qemu_egress`), 3,149
  (`makeen_box`, the Pi card) and 3,179 (`qemu_tick`, the timed kernel)
  — counted from each image's `kernel.sources`.
- **What Linux corrected.** Five numbers this desk copied into the court
  were wrong at the act and the kernel said so (the 90 % share, the period
  bounds, the 2^20ths arithmetic, the processors the PC's firmware lists,
  the clock's verification wait — `doc/REALTIME.md`). A kernel we write
  would have no second opinion of that kind.
- **What Linux costs.** One collection of the kernel authority's flaw
  records, on 2026-11-15, brought 51 for the 6.12 line, and three of them
  reached `qemu_egress` under a verdict that did not say so (B2-1,
  `experiment/PROTOCOL.md`). The pin moved twice in four weeks
  (6.12.109 to 6.12.115 on 2026-11-05, to 6.12.119 on 2026-11-28).

## 3. Where Rust kernels stand — read 2026-12-02

- **Asterinas** — a kernel in Rust that answers Linux's own calls, so
  Linux programs run on it unchanged. Over 210 of Linux's calls; release
  0.19 (October 2026) runs X.Org. Its stated aim for 2026 is to be ready
  for virtual machines on x86-64. Its design keeps the unsafe Rust in a
  small framework and writes the rest in safe Rust.
- **Redox** — a complete system in Rust since 2015: its own kernel, its
  own interface, its own desktop. Monthly reports through 2026 (the Rust
  compiler running on Redox, then Node.js, Go and GIMP ported, better real
  hardware support); no versioned release was found.
- **Hubris** (Oxide Computer) — a small kernel in Rust for the
  microcontrollers inside Oxide's servers. **Every task is written in one
  file at build time (`app.toml`) and none is created while it runs.** Of
  every kernel read for this study it is the one whose design is closest
  to a machine file.
- **Rust inside Linux** — no longer an experiment since Linux 7.0: Rust is
  a core part of the kernel, used first for drivers, and Android 16 on the
  6.12 kernel ships Rust-built code.
- **ModelOS** (from the radar, RADAR-MODELOS-01) — a kernel in Rust whose
  only job is serving AI models on a GPU.

What these say together: a Rust kernel that runs real programs on an
emulator takes a team years (Asterinas), a complete system takes a decade
(Redox), and the shape that reaches production soonest is the small one
with a declared, closed set of tasks (Hubris).

## 4. What a kernel of our own would give

- **The machine file becomes the kernel's own configuration.** Today a
  machine file is turned into a Linux configuration fragment, built, and
  read back, because Linux may quietly drop what it was asked for. A
  kernel written for the machine file knows every world, core, port and
  disk from the file itself: nothing to translate, nothing to read back.
- **Only what is declared exists.** Today the floor removes from Linux
  what a world did not ask for (namespaces, seccomp, Landlock, cgroups).
  In our own kernel a world would hold only what its declaration gives it
  from the start: no list of refused calls to keep up to date, because
  there would be nothing beyond the list of granted ones.
- **A kernel the size of the machine.** A few tens of thousands of lines
  we wrote, against three thousand Linux files we did not.
- **Memory safety by the language.** Rust refuses at compile time the
  class of mistake behind most kernel advisories (a use after free, a
  buffer read past its end — CVE-2026-98232, the USB flaw of 2026-12-02,
  is one).
- **One language across the estate**, once the engine is in Rust.

## 5. What it would cost — read before any promise

- **Drivers are most of the work.** The emulator's devices (virtio) are
  small; a real board is not. The Pi 4 alone needs its SD card, Ethernet,
  watchdog, clocks and serial ports, each written and tested on the board.
- **The programs the floor runs are Linux programs.** Caddy, RingServ and
  the Softanza runtime ask Linux's calls. A kernel with its own interface
  runs none of them until each is ported; a kernel that answers Linux's
  calls runs them only once it answers every call they make.
- **The network and the disks.** A TCP/IP stack and ext4 are each years
  of other people's work in Linux.
- **Nobody else reviews it.** Linux is read by thousands and has an
  authority that numbers its flaws. A kernel we write has our own review
  and nothing else — and this repository's rule is that "a claim only its
  author can check is not evidence" (FLT-1). Rust rules out one class of
  mistake; it does not show the kernel is right. That is what seL4's
  proof shows, and seL4 is already ruled as the guard under the machine
  (STZ-OS-RULING-20).
- **Real time.** `PREEMPT_RT` took Linux about twenty years to merge. A
  small kernel can make firm timing simpler than Linux does, but every
  number it promises is ours to measure, on a board.

## 6. Three shapes, smallest first

### Shape A — our code inside Linux

Write in Rust, inside the Linux tree we already build, the parts that are
Harobanda's own: for example one security module that holds every world
to its declaration, in place of four separate mechanisms. Linux is now
built to take Rust code. Cheapest; keeps every program and every pin; does
not give us our own kernel.

### Shape B — our kernel, answering the calls harb makes

A kernel written in Rust that answers exactly the calls and files of
section 2, and no others. `harb`, the court, the machine files, the
fifteen pinned machines and the ten pinned scenes stay as they are, and **the pins become the new
kernel's test**: a machine boots on the new kernel and must say, line for
line, what it says on Linux. Each pinned machine is one step:
`qemu_egress` (one network, one program), then a disk, then users, then
reserved time, then two machines on one wire. The emulator first, and the
Pi 4 last. Programs such as Caddy run once their calls are answered.

### Shape C — our kernel, whose interface is the machine file

A kernel in the Hubris shape: worlds, cores, ports and disks are things
the kernel makes from the machine file when the image is built, and
nothing else can ever exist on it. The most tailored, and the hardest to
run anybody else's program on: programs are written for it, starting with
the Haro runtime. It fits first where Linux fits worst — the body of the
real-time ladder (rungs 5 and 6, a motor's controller), which is the edge
desk's, and the guard role, which seL4 holds today.

## 7. Recommendation

**Shape B first, toward shape C, with Linux the shipped kernel until a
board boots on ours and the author rules.** B is the one that can be
judged from its first day, because this repository already holds its test:
fifteen pinned machines, ten pinned scenes, and a court whose verdicts do
not depend on the kernel. It also keeps every program the floor runs today, so the cloud and
real-time ladders do not stop while it grows. Once B boots the pinned
machines, C is a narrowing of B (remove what no declaration grants), not
a second kernel. Shape A is not needed for this and is left aside.

Written from scratch, in Rust, with Asterinas, Hubris and Redox read and
none of their code taken — the "own" verdict of `doc/ARCHITECTURE.md`.

## 8. What is the author's to rule

- **(a) The direction.** Reopen `doc/VISION.md`'s "a kernel is written
  where no Linux fits, and nowhere else", and take shape B toward C — or
  keep the sentence and take shape A only.
- **(b) The name.** The kernel is Harobanda's own part and needs a name of
  its own on the pages, or none until it boots a board.
- **(c) harb's language.** `harb` stays Zig while the kernel is written;
  moving it to Rust is a separate ruling, after the engine's own move
  shows what it costs.

## 9. A way to find out, in the order things depend on each other

Each step ends with something judged; none is started by this study.

1. **The contract.** Write down, from the source, every call and file of
   section 2 and which machine needs which, as `doc/KERNEL-CONTRACT.md`:
   the list the new kernel answers, and the list the seL4 guard needs
   too.
2. **The toolchain.** The Rust compiler for bare metal, pinned by version
   and digest in `vendor/PIN.md` (the download band of 10 to 500 MB).
3. **The first boot.** A Rust kernel on QEMU's PC prints one line on the
   serial port, judged by a pin like any machine's.
4. **harb as PID 1.** The kernel loads the static `harb` and answers the
   calls of its first lines; the boot's first lines match the
   `qemu_egress` pin, and the transcript says honestly where the kernel
   stopped.
5. **Each pinned machine in turn**, then the Pi 4 with OS-5.
