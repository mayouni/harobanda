# Provenance — what was read, what stands in the way, the name

*2026-09-12. The assessment memo is `softanza/memos/2026-09-12.md`
(stamp 11:02); this file is its repository-side record.*

## What was read before a line was written

- The Vision Corpus (`softanza/vision/01..06`) and the memos
  2026-08-29 → 09-12, the Ring++ design charter and the S3 decision.
- `ringpp/CLAUDE.md`, `docs/DESIGN_BUILD.md`, `docs/BUILD-OPTIONS.md`,
  `docs/SIBLINGS.md` — Ring++ is a sovereign register VM and compiler in
  Zig; Haro is its destination; bare metal is MicroRing's by design.
- `microring/` — the device runtime: tiers, the Zig substrate, "not an
  RTOS", the gpio-sim proof, the Ed25519 identity finding.
- `restolean/livrable/makeen/` — the Makeen box, MakeenOS as "a posture,
  never a marriage", the B9 verdict to enslave commodity Android.
- `stzlib/libraries/stzlib/base/system` and
  `base/doc/design/SOFTANZA_SYSTEM_FOUNDATION.md` — the OS model as a
  virtual twin, complete, 335 assertions.
- `zin/doc/vision/ZIN_OS_VISION_v1_0.md`,
  `zin/doc/architecture/ZINOS_ARCHITECTURE_v1_0.md`,
  `zin/doc/design/ZINOS_EDGE_DESIGN.md`, `ZIN_AGENTIC_OS.md`,
  `zin/doc/vision/ZIN_HARDWARE_VISION_v1_0.md`, the Zos pillar spec.
- Omarchy (basecamp/omarchy), adios (adityarajIITj/adios), Arch Linux.

## Three standing refusals the OS turn reverses or must live beside

| where | ruling | this repository's stance |
|---|---|---|
| `ringpp/docs/DESIGN_BUILD.md:226` | bare-metal DROPPED from Ring++'s brief | kept: the edge profile is MicroRing's, `harb init` refuses it by name |
| `microring/docs/vision.md` §3 | "Not an RTOS" | kept: the loop is the scheduler; the edge kernel, if ever, follows ZinOS Edge's cooperative design |
| `restolean/livrable/makeen/B9-LE-MATCH.md` | enslave commodity Android; MakeenOS a posture, no custom box | partly reversed: the hosted profile declares the box; whether a box ships is the author's ruling, not this repository's |

Each reversal is the author's to make by name (STZ-OS-REVERSALS-01 in
the memo). This repository builds the mechanism either way.

## The name

**Harobanda** is the system. **`harb`** is what you type. **`harobanda`**
is the repository, its GitHub name and its directory. Ruled by the author
on 2026-09-20 — STZ-OS-RULING-02 below — replacing the provisional
`stzos` recorded underneath.

Harobanda is the bridge across the Niger at Niamey, which joins the two
banks of the city; the machine joins a solution's promises to the
hardware that keeps them. The one-meaning-per-word discipline now has to
hold across three words rather than one, because a rename is where it is
most easily lost: a sentence about the SYSTEM says Harobanda, a sentence
about what a reader TYPES says `harb`, and a path says `harobanda`. They
are not interchangeable, and `experiment/PROTOCOL.md` under NAME-1 says
what it cost to learn that.

The `STZ-OS-` prefix on the ruling ids does NOT change. It names the
register the ruling was issued under — the estate's — not this
repository, and the estate's memos cite those ids by name.

### As first chosen, 2026-09-12 — superseded, kept as the record

`stzos` — chosen 2026-09-12 by the session on the author's instruction
to choose, under the estate's registers: `stz` is the distribution, the
suffix says which floor. It was PROVISIONAL: the author said the
landscape's final shape, structure and naming are decided at a later
critical point. Names already in the estate for adjacent things, so the
ruling can be one-meaning-per-word:

- **ZinOS** — zin's May 2026 OS (Edge + Touch); its designs are this
  repository's donors for two of the three profiles.
- **Zos** — zin's pillar 19, Platform Capabilities ("declares what the
  platform IS") — the same idea as `DEFINE MACHINE`, at zin's altitude.
- **MakeenOS** — RestoLean's posture over a host OS; the hosted profile
  is what would make it real.
- **Device** — the L2 language (ex-MicroRing's seam); PIN here is its
  first seat, and the two must converge or one must yield.
- **MicroHaro** — the edge substrate's name on the public pages, by the
  author's word of 2026-10-13 ("nothing should be related to Ring"),
  while the repository and the desk are still `microring` in the estate.
  Two names for one thing, recorded here so that they never coexist
  silently; the desk's rename is his to order.

## The ruling of 2026-12-16 (the author's own words)

He read this desk's answer to the Maqeen desk's seven needs for a set of
boxes on one site -- a main box, Maqeen Core, and small boxes, Maqeen Posts
(maqeen `docs/DISTRIBUTED.md` section 8, `MAQEEN-DISTRIBUTED-NEEDS-01`) --
and answered: *"push, and go with the order as proposed"*.

**STZ-OS-RULING-21 -- the Maqeen set's needs are built in this order, and
before the rest of the queue** (`HAROBANDA-MAQEEN-ORDER-01`):

1. **sealing between two boxes** -- the kernel's own WireGuard, declared
   in the fleet file, each member's sealing key enrolled beside its
   device key; a carrier that does not carry IP is a second step;
2. **a copy for each Post** -- a source gives several copies, each one
   directory to one device (MIR-1's "one mirror per machine" widened);
3. **the set's file adopted while the set runs** -- by the Core, after
   its own court accepts the file and a person says yes, the adoption
   written in its record;
4. **a new Post asks to join** -- a door that hears only a kind and a
   public key; enrolment stays a person's act (FLT-1), and the yes is the
   enrolment;
5. **an encrypted Post disk** -- dm-crypt, the key held by the Core and
   given over the sealed link at boot, or a key-holding chip on Maqeen's
   own board;
6. **Wi-Fi on a box** -- after sealing;
7. **the other carriers** -- through the device clause the robotics
   partner asked for (IRIS-NEED-HAROBANDA-01 (f)), with the sealing of 1
   over every carrier.

This desk read "the order as proposed" as the order above AND its place
in the queue the answer named: these seven before the robotics partner's
remaining points ((c) first among them) and before any step of the own
kernel, whose question (a) stays open (`doc/OWNKERNEL.md` section 8).

## The ruling of 2026-11-13 (taken on the author's behalf, at his word)

He read `doc/SEL4.md` and answered in one line: *"Your allowed in
answering (a) and (b) on my behalf. Now, push, and go (a)"*. (a) was step
1 of its section 8, one download of the Microkit kit and a first emulated
boot; it is done (SEL4-1). (b) is ruled here.

**STZ-OS-RULING-20 -- a guard kernel under the machine may be built and
judged; it is studied as a guard, never as a product, until a board has
shown it.** The question was whether step 3 of `doc/SEL4.md` -- the
Harobanda machine booted as the one guest of seL4 -- may reopen two
sentences: "no second kernel" (`doc/REALTIME.md` §5) and "No hypervisor in
the product" (`doc/CLOUD.md` §6). Ruled yes, narrowly, because neither
sentence was written against this:

- "no second kernel" refuses an RTOS beside Linux whose interface
  applications would program against (thread APIs, priorities a solution
  sets). A guard kernel under Linux gives a solution no new interface:
  its worlds are declared as before, and what moves out of Linux is the
  floor's own -- the device key, the packet filter, the watchdog, the
  record. That refusal stands for applications.
- "No hypervisor in the product" refuses virtual machines as the unit of
  density or of tenancy (more worlds on one machine, more owners on one
  box). A guard runs ONE guest, the machine itself, and adds no density
  and no tenant. That refusal stands for both.

Both sentences are amended beside their text, never rewritten. What this
ruling does NOT give: a public page claiming seL4 or a proof (nothing on
a page until a board has booted it and the author has read it); a guard
in any shipped image (a product decision, after OS-5); or a change to the
hosted kernel, which stays Linux (`doc/VISION.md`: "a kernel is written
where no Linux fits, and nowhere else"). Steps 2 to 5 of `doc/SEL4.md`
may now be taken in their order, each judged like any seat here.

## The rulings of 2026-10-18 (the author's own words)

Asked two things after the first blog post (*Data centers at war*) and
its subject page (`site/resilience.html`): which program terminates TLS
in front of a cloud, a choice `STZ-OS-RULING-17` had reserved for him;
and whether any of the five declarations the page names as missing is to
be built. He answered both in one line: *"Caddy, and go ahead with
implementing them all."*

**STZ-OS-RULING-18 — Caddy terminates TLS at the front.** The estate's
rule (RingServ's `docs/TLS.md`, ruled by the Principal 2026-08-21: no
repository vendors a TLS or crypto stack, and TLS ends at a proxy in
front) stands; the proxy is Caddy. It is vendored the way the kernel is
-- a release pinned by the sha256 of its archive in `vendor/PIN.md`,
fetched and verified by a script, never committed -- staged like
RingServ, and placed by a front pack on a machine of the fleet with the
ports it needs (`PORTS [80, 443]`, PORT-1), an identity of its own, and
its keys and certificates on a directory it owns (`STATE`). What it
fronts is what the fleet declares. The licence (Apache-2.0) is attached
to the pin as the kernel's is. Not decided by this: whether the front is
the gateway box of `cloud_links.fleet` or a machine of its own on the
front link, which the seat decides by what the scene can judge.

**STZ-OS-RULING-19 — the five declarations of the resilience page are
ordered, all of them.** `TERRITORY` on a fleet member (where a machine
physically is, so a localisation law is a line the court reads); a
`MIRROR` (a declared copy of a world's own directory on another member,
over a link the fleet names, verified by the fleet's keys -- the floor
copies and verifies files between declared places, and what a consistent
copy is stays the application's); the roll call (the cloud's witness read
as who has written a record since, with a time on it); a source mirror
(the kernel, the toolchain and every pinned program restored from a
mirror inside the estate, the shape `STZ-OS-RULING-04` already rules);
and the loss drill (a scene that destroys a member while the fleet runs,
and shows the rest serve, re-judge themselves and say what was lost).
The mirror reverses one sentence of `doc/CLOUD.md` ("no distributed
filesystem at the floor"): a mirror of declared directories is ordered,
a distributed filesystem is still not, and the sentence is amended beside
its text, never rewritten. The order this desk takes, open to his
reversal: the front first, because it was the ladder's next rung before
the post was written; then territory, the mirror, the roll call, the
loss drill, and the source mirror last, because it needs a place to hold
a private release.

*Amended 2026-11-08: all five are built.* The loss drill (LOSS-1) and the
source mirror (SRCMIRROR-1) were the last two. The source mirror's place
was ruled by the author the same day, in two words: "go (a)" -- the
public release on this repository, since everything in it is software its
makers publish openly, so the "private release" above was never needed --
and "(b) leave them out and say so" for the host's build tools (gcc,
make, flex, bison, bc) and QEMU, whose compiled packages would owe their
GPL source beside them. The release is `vendor-mirror-2026-11-08`; the
record is `vendor/PIN.md`.

Not touched by these rulings: the Pi kit and OS-5, parked.

## The ruling of 2026-10-13 (taken on the author's behalf, at his word)

The author opened a direction: allow Harobanda to support real-time
systems, so that any RTOS-like solution -- autonomous robots and systems
among them -- can be built on it, the OS foundation deepened and the
other layers delegated to Haro (programming), Softanza (application
design) and Aïcha (intelligence). This desk wrote the analysis
(`doc/REALTIME.md`), he asked how to continue, and answered the suggested
order with *"take decisions on my behalf and continue."* Ruled, open to
his reversal; each item is the analysis's recommendation taken as read.

**STZ-OS-RULING-17 — a timed machine in two tiers, never an RTOS; and
the floor's refusals name the scheduling calls first.**

1. **Scope: both tiers, one declaration.** Firm real time on the hosted
   profile (a timed kernel, worlds with reservations, a latency that is
   measured and never proven) and hard real time at the edge (a declared
   schedule on MicroRing's substrate, a cyclic executive in compiled
   code). The hosted tier first, because the emulator can judge it. The
   word "RTOS" stays refused, on every page: *the loop is the scheduler*
   (the refusal of 2026-09-12, kept), and the loop gains a schedule.
   *Amended by the author, 2026-10-13 evening, on reading the first
   real-time page:* "It is not a real-time operating system" is
   technically true and misleading -- it hurts the reader who asks whether
   Harobanda can help in building a real-time operating system, and
   weakens the truth that it can, by providing the host foundation for it.
   So the pages say that, affirmatively, and the refusal stands only for
   the floor itself: it is not an RTOS and carries no RTOS interface. His
   general advice, kept beside this item: *do not let the tendency to be
   transparent and fair make the statements elusive.*
2. **MicroRing's scope: declared here, built there.** The kHz loop is
   the substrate's compiled code, named by the machine file and never
   written by it -- the split `robotics.md` already draws ("in hardware
   or Zig"). What widens is that desk's "hard-real-time control loops --
   out of scope", and that is routed to it through Central with this
   ruling, as a seat it is asked to take.
3. **The reservation's shape: `SCHED_DEADLINE` only.** A reservation is
   refused by the kernel when it does not fit; a priority is accepted and
   starves the rest. Declared priorities (`SCHED_FIFO`) stay refused.
4. **The timed kernel is derived, never declared.** A machine with any
   reservation is built `PREEMPT_RT`, with high-resolution timers and
   isolation, the way `MEMORY` derives the cgroup controllers (SEE-1's
   rule: derive while the declaration already knows).
5. **The floor's refusals name the scheduling calls, now.** A repair of
   today's floor, taken before any rung: a world that runs as the machine
   could take a real-time priority nobody granted. Built the same day
   (PRI-1).
6. **Haro's profile.** One constraint handed to its desk with this
   ruling: the kernel refuses a reserved task that forks or spawns a
   thread unless its children fall back to normal scheduling, so the
   reservation is the world's main thread's and a control loop lives
   there; a runtime whose workers do the timed work gets nothing from the
   floor. The compiled, allocation-free subset and `mlockall` as the
   runtime's own act are that desk's.
7. **The board.** The first latency number needs hardware; the Pi kit is
   a purchase and stays his. This ruling gives OS-5 a second reason and
   cannot un-park it.
8. **The robot's declaration.** zin's Zrb pillar is the Softanza-altitude
   declaration a robot projects from; Aïcha's worlds stay outside the
   deadline path by construction.

The order of work that follows: the repair (PRI-1), then the reservation
(TIM-1: the grammar fixtures-first, the derived kernel, PID 1 setting the
reservation between the gate and the exec, a pinned `qemu_deadline`),
then the witness (`harb tick`), then the edge half with MicroRing's desk
and the robot as a set. The cloud's rung 3b, the front, follows them
unless the author says otherwise; it waits on a ruling of its own in any
case, which proxy terminates TLS.

Not touched by this ruling: the Pi kit (item 7), and MicroRing's
repository, which this desk never edits.

## The ruling of 2026-10-05 (taken on the author's behalf, at his word)

With the smallest cloud built, this desk put two things to the author:
whether to publish six commits that were still local, and which work to
take first. He answered both at once: *"take whatever decision pending
on my behalf and then continue."* Ruled, open to his reversal.

**STZ-OS-RULING-16 — publish the smallest cloud, then take the first
server off root, then time, then the front.**

1. **The six commits are published.** `e481f0c` to `761ebc7`: a loopback
   is not a way to be found (EGR-2), RingServ placed on a declared
   machine and booted (SRV-2), a machine that is the way between links
   and a fleet that declares two (FWD-1, with the six things an
   independent review found), and `/dev/watchdog` close-on-exec
   (WDG-1). What decided it: each is authored by his noreply address; a
   scan of the lines they add found no machine path, no e-mail address,
   nothing shaped like a key, and none of Central's files; and each
   message names what it was judged by and what could not be. The push
   redeploys the site, because one page of it (`threats.html`) quotes the
   court's fixture count.
2. **The first server comes off root before anything is built on it.**
   `doc/CLOUD.md` names it under rung 1: *the world runs as root*. It does
   because its READY path sits in root's `/run` and its database on a disk
   only root can write, so a world with a declared identity (USR-1) could
   not start it. Rung 3 puts more worlds on a machine, a clock authority
   and a TLS front, and each would copy the shape of the first one; the
   shape is cheapest to change while there is one. This hardens a seat
   that exists. It is not a new rung and adds no rung's worth of claim.
3. **Then rung 3, in the order the ladder gives.** Time first, *because a
   certificate is a dated claim and the floor has no date*
   (STZ-OS-RULING-07, unchanged: attested, never assumed), then the front
   (TLS at a proxy, ruling 14). Nothing new is decided about either: the
   seats are named and are not built.

Not touched by this ruling: the Pi kit, which is a purchase, and the
OS-5 board it is for, which stays parked.

## The rulings of 2026-10-04 (the author's own words)

Asked how the declared machine could be composed into an industry-grade
cloud for solutions built on the Softanza platform, this desk answered with
a ladder (`doc/CLOUD.md`) and two open points. The author ruled on both.

**STZ-OS-RULING-14 — the Enterprise page's cloud sentence stays, and the
ladder makes it true.** `site/enterprise.html` says *"the same declared
machine can run the cloud too. Enterprise-cloud, made easy."* Today no
server is a declared service, a fleet has one link, no machine forwards,
there is no front and no clock; the page's own opening covers it as a
direction. The author's word: *"this ladder makes it true."* So the
sentence is not softened; `doc/CLOUD.md` is the plan that pays for it, in
the order its dependencies allow, and the doc carries a status per rung so
that the sentence and the code can be read against each other at any
time. The first rung is the Commons as the first declared server world.
*Amended 2026-10-04, the same day (SRV-2, FWD-1): the sentence "no server
is a declared service, a fleet has one link, no machine forwards" is the
state at the morning. A real server (RingServ, standing in for the
Commons) is now a declared service, and a fleet can declare several links
and the ways between them, judged by the court and booted on two wires;
there is still no front and no clock, and a placed server can be asked
only from the links of its own cloud. `doc/CLOUD.md` carries the status
per rung.*

**STZ-OS-RULING-15 — two names for two things: Harobanda Cloud, Softanza
Cloud.** *Harobanda Cloud* is what this repository composes: a fleet that
spans several links and places solutions' server packs on its members,
judged by the court, with no control-plane service. *Softanza Cloud* is
that cloud with Haro, Softanza, Aïcha and the customer's own solution
stack enabled: the whole stack, from the operating system to the
application, ready for a solution maker to deploy a solution on as an
industry-grade cloud platform. The author's words: *"like we helped
solution makers to get each component ready, from OS to application, we
offer him the full stack ready to deploy his solution."* The first name is
this repository's; the second is an offer at the estate's altitude, which
belongs in the Vision Corpus's product chapter (`03-PRODUCTS.md`), a file
this desk never edits: it is recorded here from his word and routed by a
log line. Both names are provisional, like every name here (ruling 01),
and they are recorded so that they never coexist silently with a third.

## The ruling of 2026-09-30 (taken on the author's behalf, at his word)

The author asked whether committing an internal file with paths on his
machine to a public repository was an infraction, and delegated the remedy:
*"make what you think necessary."*

**STZ-OS-RULING-13 — Central's files are not published.** `WHATS-NEXT.md`
and `.central/` (the inbox, the outbox and a status page) were committed on
2026-09-28, a day after the repository went public, at Central's request and
with nobody raising that it was public. They hold absolute paths on one
machine and the estate's internal coordination. A scan of the 193 tracked
files found no Windows profile name, no e-mail address but the noreply one
and nothing shaped like a key; the only machine root is `D:\GitHub`, which
the tour prints by design. So it broke no rule of the platform and exposed
nothing secret, but it broke this repository's own line in `.gitignore`:
machine-specific files stay out. Ruled: the four files are untracked and
ignored, and stay on disk, where Central and the sessions read them, and
`harb docs --check` no longer judges them. Three things are NOT done, each
open to his reversal. **History is not rewritten**: six commits (f31dd8e to
6ade3a0) still hold the files, and a rewrite would change every hash after
them and could not recall a copy already taken, for files with nothing
secret in them. **`CLAUDE.md` keeps Central's block**, which is generated
and cannot be made public-safe from here; Central is asked for a version
that is. **Other public repositories** that carry the same files are not
touched: they are other desks', and Central is told. The two citations of a
private client folder that ruling 09 and GROUND.md 4.2 carried were cut to
the fact they were written for.

## The rulings of 2026-09-29 (taken on the author's behalf, at his word)

The author delegated again: *"do what is open for me on my behalf."* What
was open was a handful of sentences on the public site that ran ahead of
the estate's own records, and one act no delegation reaches. Each ruling is
open to his reversal, and each was settled from a record, not from memory.

**STZ-OS-RULING-09 — DIKO is won, and in its study phase.** The status
page said the engagement "is won and now entering development". DIKO's own
situation note of 2026-09-29 records a contract and a study phase under
way. Ruled: "won" stands; "entering development" becomes "in its study
phase". Nothing else from the note is published -- a client's timetable
and scope are the client's. GROUND.md 4.2 carries an Amended
block: its "a preliminary proposal" was true of the machine, never of the
engagement. A flag put to the author earlier the same day ("one of the two
is stale") misread that sentence, and is corrected in Central's log.

**STZ-OS-RULING-10 — the Haro tools are stated at the level their own
READMEs state.** `build.html` said five times, and `status.html` once, that
HaroServ, HaroScript and MicroHaro are "already usable in real projects"
or "proven and in use today". Their records say less, and different
things. RingServ is 0.9, "ready to use, not finished". RingScript is 0.9,
"complete in function ... already carrying real work". MicroRing has
closed phase 1 (the desktop runtime, with a simulated device); phase 2,
the Raspberry Pi, is "underway and mostly proven", with the physical
loopback and the week-long soak still to run. Ruled: the pages say that,
and MicroHaro's tag goes from "usable today" to "underway". The versions
are those of the Ring-based tools the Haro names stand for today, as the
same page already says.

**STZ-OS-RULING-11 — "the restaurant app is delivered" is "the first
iteration is delivered".** GROUND.md 4.1: iteration 1 in July 2026, and
a demo on 15 August on the real catalogue, without payment, RestoPay
untouched.

**STZ-OS-RULING-12 — "foundation of the course" stands, and ESPA-MT is not
a high school.** The concept note for the IGF Niger panel
(`zin/doc/business/igf-niger/`) says the programme builds on ("s'appuie
sur") the declarative language the author designed: our work is its
foundation, as the site says. The school is an École supérieure, a school
of higher education, and the site says so.

**Not done on anyone's word.** The security contact. There is no address
to publish and none to invent; the author's account address is not
published without his say; and private vulnerability reporting is a
repository security setting that no delegation reaches. Two steps, both
his: switch it on (Settings, Code security), and name the address a
`SECURITY.md` should carry. The Security page already says that a private
way to report is the next thing to publish.

## The rulings of 2026-09-27 (taken on the author's behalf, at his word)

The author delegated what waited on him: *"do what waits on me on my
behalf."* Ruled, each open to his reversal -- and one row left for him
with its reason, and two acts no delegation reaches.

**STZ-OS-RULING-03 — retirement, as built at RET-1.** Its three open
choices confirmed. A declaration of its own, `DEFINE RETIREMENT`, and not
a clause on the member, because each retirement must say WHY: a card
that failed and a card that went missing are the same mechanism and
different stories. The word *retirement*, not *revocation*: revocation
promises the key is dead, and what the fleet can say is how far it is
still trusted. And a record that never reaches the head is refused even
when every entry in it verifies, because a shorter record and a chain
the key's holder wrote since cannot be told apart.

**STZ-OS-RULING-04 — the mirror.** `vendor/PIN.md` routed this errand to
the author because it "needs storage he picks". Picked: a release on
this repository, `vendor-mirror-2026-09-27`, private while the
repository is. It carries the kernel, the Linux Zig and the Pi firmware,
each verified against its pin before it left this machine, and a
`SHA256SUMS`; the pins in git stay the authority. It was judged by what
CONSUMES a mirror -- a restore: downloaded whole into scratch, every file
checked against the mirror's list and the two tarballs against the
digests git pins, all four OK. Integrity was already ours; availability
is now ours too, for as long as the account is.

**STZ-OS-RULING-05 — the licence: MIT, (c) 2026 Mansour Ayouni.** The
licence every code repository of the estate that carries one already
carries -- stzlib, Ring++, MicroRing, zin; a floor with its own would be
a second answer to one question. `LICENSE` says what it covers and what
it does not: a machine is built from Linux, which is GPL-2.0 and is
fetched and pinned, never contained here, and an IMAGE that carries the
kernel carries the kernel's obligations. Adding it changes nothing about
who can read the repository. *Amended 2026-09-28: what it covers and
what it does not moved from `LICENSE` to `LICENSING.md`, on the author's
word. With those notes after the MIT text, GitHub did not recognise the
file and labelled the repository's licence "Other"; `LICENSE` is now the
MIT text alone. The terms did not change.*

**STZ-OS-RULING-06 — everywhere has one spelling.** EGR-2 left open
whether the grammar should refuse the explicit spelling of an
unrestricted reach. Refused: a list of EGRESS destinations is a
perimeter, and one whose destinations together cover every address is
refused however it is spelled -- `0.0.0.0/0`, `10.0.0.0/0`, or
`0.0.0.0/1` with `128.0.0.0/1`. A machine that may go anywhere says so
by declaring no EGRESS at all. Ruling it found a live defect: EGR-2's
fix looked for a prefix of 0, and printed "and nowhere else" over the
two-piece spelling while the machine reached 8.8.8.8 (EGR-3 in
`experiment/PROTOCOL.md`).

**STZ-OS-RULING-07 — where the trust in time comes from.** Time is
ATTESTED, never assumed.
1. The floor's journal stays clock-free. The sequence is the order, and
   a time nothing attests is the epoch wearing a date's authority
   (JRN-1).
2. A time enters a record only as a signed statement bound to a chain
   head -- "the chain ending at H existed no later than T" -- made by a
   time authority the fleet DECLARES and enrolls like any member, so it
   is checked the way every record is: with a public key, holding no
   secret, by anyone who has the fleet file (FLT-1).
3. What that authority stands on is its own declaration: a
   battery-backed clock declared as hardware, or AUTHENTICATED network
   time (NTS, RFC 8915) through a declared EGRESS -- never plain NTP,
   which is a claim the wire makes about itself.
4. A machine with no declared source says its records are ORDERED and
   UNDATED, in those words, rather than print a date it cannot stand
   behind.

For the Makeen box, `EGRESS none` turns the consequence into hardware: a
clock module the box declares, or a member of its fleet that has one. A
till's business records need dates -- the world's to keep, the floor's to
make trustworthy -- so this is the box's next hardware question after
the board itself. The mechanism is a seat, not built.
*Amended 2026-10-05 (TIME-1, rung 3a): the seat is built for the first
source item 3 names, a battery-backed clock declared as hardware, and
judged in the emulator; items 1 and 2 hold as written and are what it
does, and item 4 holds for a machine that runs the record's witness
(`harb journal`), from its second boot on -- a machine that keeps a
record and runs no witness says nothing of time yet. One refinement of item 2, found by an independent review: the
statement names the digest of the entry's whole written line, signature
included, and not the entry's own hash -- that hash is made of public
bytes, so anybody could have asked an authority its time before the device
had written the entry. Authenticated network time (NTS) is not built, and
a board's real clock is OS-5's to show.*

**STZ-OS-RULING-08 — chapter 07 ratified; 06 and 08 left for the
author.** `softanza/vision/07-SYSTEM.md`, the floor's own chapter, is
ratified in session by delegation. What it asks is the direction the
author has ordered for two weeks: that the floor is part of the vision,
that it is built by the kernel act and judged by the court, and that
sovereignty there means what it means everywhere else. Its facts carry
Amended blocks where they have moved (the name), and every chapter that
named the floor `stzos` carries one beside it.

Chapters 06 and 08 are NOT ratified on his behalf, and not for want of
reading them. 06 holds a choice on which his own proposal and the draft
disagree -- **X or A** for the algorithm letter; the draft counter-
proposes A because X collides with `stzx`, the external door -- and its
ratification starts a rename across four runtimes and three
repositories this session does not work in. 08 draws the alphabet with
A in it and hands adaptations to fifteen other works, so it cannot be
ratified apart from 06. Both wait on that one word.

*Amended 2026-09-27, later: the author ruled A ("go with A"). The
sentence above overstated what one word frees. 06 also carries the N
proposal seam and the zin-register question, and ratifying it gives the
go for the ZQL -> Z rename in three repositories; 08 follows 06. Both
remain drafts, and ratifying 06 is the author's.* *Ratified by him the
same day, as drafted; the go is routed through Central; 08 is no longer
blocked and awaits his word.* *And 08 ratified by him the same day: every
chapter of the corpus is ratified.* *Amended again: the go was NOT routed
by what this desk wrote -- a line in dashboard/CONCLUSIONS.md is a log Central records, not a channel it routes from, and this desk was never adopted into protocol/REPOS.md, so Central could not see it at all. Checked at the author's
request and found still waiting; relayed to Central's live session
directly, 2026-09-27 05:49, with his go to route it and to ADOPT this desk.*

**Not done on anyone's word.** The board's kit (`STZ-OS-HARDWARE-01`) is
a purchase, and physical. *Amended 2026-09-27: PUBLISHED on the author's
word the same day, after two findings put to him first -- his address is
the author of every commit (kept, his choice; this repository's future
commits use his GitHub noreply address), and the mirror's firmware needed
its licence to travel with it (LICENCE.broadcom attached before the
release went public). Verified from outside with no credentials.*
Publishing the repository, private to public,
was held by the author on 2026-09-20; it is PREPARED -- the licence is
in, and no secret, key or personal address was found in any tracked file
or in any of the 142 commits of its history -- and not done, because a
copy made public cannot be recalled from the caches that take it. It
waits on his yes.

## The ruling of 2026-09-20

**STZ-OS-RULING-02 — Harobanda, and `harb` as the command.** The author
ruled the landscape point that STZ-OS-RULING-01 deferred: *"you must
rename everything harobanda instead of stzos, including the repo name,
and use harb effectively as a command."*

What each name now covers, and what settled it:

| the name | what it names | judged by |
|---|---|---|
| **Harobanda** | the system, in every sentence a reader reads | the docs and `site/` |
| **`harb`** | the binary, the command, the in-image `/harb`, the kernel cmdline namespace `harb.slot`/`harb.expect`/`harb.watchdog` | `zig build court`, `harb learn --check`, the boot transcripts |
| **`harobanda`** | the repository, its GitHub name, its directory | every absolute path in the tour and the scripts |

Two things this ruling does NOT do. It does not rewrite the record of
STZ-OS-RULING-01, which chose `stzos` and is kept above as what was
ruled on the day. And it does not touch the `STZ-OS-` ruling ids, which
name the issuing register.

The machines' `.expected` files were re-pinned by this rename: every one
of them carries the machine's own words, and the machine now says
`harb`. A pin is a claim that what happened was right (SYS-1), so the
claim was settled by booting `qemu_hello` and reading the diff, not by
the rename script's say-so.

*Amended 2026-09-26 (RET-1): that sentence was true of ONE pin and read
as true of fourteen. `qemu_hello` keeps no journal, so its boot never
ran the line the rename had corrupted and never printed a declaration
digest. When the fleet arc was next run, four things surfaced that the
rename had left: three pins naming the pre-rename machine files
(`fleet.expected`, `fleet_temoin.expected`, `qemu_identity.expected` --
the digest of a file whose `RUN ["/stzos", ...]` became `RUN ["/harb",
...]`), one byte lost from `experiment/os2_image.sh`, and the machine
grammar's own `PINNING.md`, which named the file as it stood before the
rename. All five were settled by booting and reading each diff, and are
recorded under RET-1 and PIN-1 in `experiment/PROTOCOL.md`. The pins the
rename touched that no boot has settled since -- `qemu_budget`,
`qemu_confine`, `qemu_egress`, `names`, `makeen_box`, `makeen_qemu` --
carry no digest and changed only in text; they are claims until booted.*

*Settled 2026-09-27: all six booted and matched their pins unchanged
(EGR-3). The rename is now booted everywhere it touched.*

## The rulings of 2026-09-12 (taken on the author's behalf, at his word)

The author delegated the three waiting rows to the session
("take decision on my behalf"). Ruled, and open to his reversal:

**STZ-OS-RULING-01 — the name.** `stzos` stands, for the repository and
the binary, until the landscape ruling; it names THE FLOOR, one word
for one thing. *Amended 2026-09-20 by STZ-OS-RULING-02: the landscape
ruling came, and the name is Harobanda. The sentence above is kept as
what was ruled on the day, not as what is true now.* The adjacent names
resolve so:
- **ZinOS** is retired as a name; its two profiles live on as the edge
  and touch profiles of a `.machine`, and zin's documents are their
  donors. Zin's product story keeps "the device is the job" — that is
  experience, not a second OS.
- **Zos** (zin's pillar 19, platform facts declared) stays zin's, at
  zin's altitude: a Zos declaration describes the platform an
  organization is deployed on; a `.machine` declares the machine
  itself. Different word, different thing.
- **MakeenOS** is retired as a name: the posture became a declaration,
  `machines/makeen_box.machine`. RestoLean's guarantee sheet is what
  that file's fixtures will judge.
- **Device** (the L2 language, ex-MicroRing's seam) keeps the pins. The
  PIN kind of `.machine` is provisional: when Device is declared in
  stzu, a `.machine` names the Device it carries and Device declares
  the peripherals. One language per altitude.

**STZ-OS-REVERSALS-01 — the three refusals.**
- Ring++ bare-metal dropped: **KEPT.** Ring++ stays Linux-class; the
  edge profile is MicroRing's substrate; this repository never asks
  Ring++ for a freestanding target.
- MicroRing "Not an RTOS": **KEPT.** The loop is the scheduler; an edge
  kernel, if ever, is ZinOS Edge's cooperative design written in
  MicroRing's repository.
- RestoLean B9 "asservir; MakeenOS a posture; no custom box":
  **REVERSED IN ONE CLAUSE ONLY.** The box exists — as a declared,
  imaged machine on COMMODITY aarch64 hardware (B9's own demoted
  OpenWrt-class €100 board, "never designed by us"), never a custom
  PCB. Phones stay enslaved commodity Android (the touch profile). The
  posture did not lose; it gained a file.

**STZ-OS-BOARD-01 — the board (ruled on the author's delegation, OS-4).**
The Makeen box is a **Raspberry Pi 4 Model B**. Because: mainline Linux
6.12 carries its device tree (`bcm2711-rpi-4-b.dts`) and every driver the
box needs (SD via sdhci-iproc, Ethernet via bcmgenet, the mini-UART, the
watchdog that restarts it), so the vendored kernel boots it with no
vendor tree; QEMU 10.2 emulates the same board (`raspi4b`) with an SD
card, so the flashable image is judged before the hardware arrives;
MicroRing's tier 1 already runs on the Pi, so the device seam converges;
it is a commodity board sold everywhere the estate's customers are, at
B9's price, and exactly B9's "never designed by us". What is borrowed
with it: the board's boot firmware (`start4.elf`, `fixup4.dat`, a vendor
blob pinned by digest, not shipped in the repository) and the SoC. The
Wi-Fi firmware is a second blob and is NOT taken: the box speaks
Ethernet. A later board changes one entry in `src/image.zig`'s target
table and one BOARD word in the machine file; the declaration otherwise
stands.

**STZ-OS-REGISTER-01 — registration with Central.** A mailbox
(`softanza/mailbox/harb.md`) opened in the estate's format; the
CLAUDE-BLOCK re-stamp (`central.ps1 -Install`) is Central's own act at
its next fold, not this session's.

## What this repository is NOT

Not a kernel project. Not a distribution of packages. Not a fork of
Arch or Omarchy. Not a product. It is the mechanism by which a machine
becomes a declared, judged, narrated world — the capability line of the
rule of three; the projection (stzp) and the experience (commercial)
stay outside.
