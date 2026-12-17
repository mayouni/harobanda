# fleet v0.6 — pinning and the conformance scoreboard

## The pin

`fixtures.json` sha256:

```
c6331556e34b4966ce91758d9108b7a5c3f6775d0ef9c377aa8db0f6b9b341ce
```

(Before the sealed link of 2026-12-17 (SEALED-1, rung 3):
`64f81ce0edbf324c7dd4d9c6d46f2fdc9e390c2c91a5399dac2778d2e4e8a94f`,
114/114; the widening added FA22 and FR94-FR106 -- `SEALED [links]` on
the FLEET and `SEAL` on a MEMBER (the box's enrolled sealing key, never
its device KEY, one key one box, only on a member whose machine makes
one), and `checkSeal`: every member on a sealed link seals it, as one
network, its sealed address ending as the plain address it has there; the
link has a server; the server seals with every enrolled member and with
no key nobody enrolls; each member names the server's own key and
address. One case (FR99) was refused for the wrong reason before its first
run was counted -- a sealing key that is no Ed25519 key, offered as a
device KEY -- and enrols a valid one now.
Before the mirror of 2026-10-19 (MIR-1, fleet v0.5):
`097850a29eed81c4d385b0c15eee2df9f8599b3d1a66967119631e95b551e0cc`,
89/89; the widening added FA17-FA21 and FR74-FR93 and gave the fleet its
seventh kind, `MIRROR` -- the member that gives a directory of a world
and the member that keeps it. Each reject is a case where every machine
of the fleet is faultless alone: the keeper asks a port or an address the
source does not give on, takes the word of a key that is not the source's,
or is not the device the source gives to; either end is not enrolled, or
has no way to the other; a machine gives or takes a copy no MIRROR names;
and a keeper in another territory than the one the data stays in is
refused by the RESIDENCY that already holds every member that keeps a
disk (FR91) -- a mirror needed no new rule for it. The first run of the
new cases was green at once, which is when a court deserves doubt, and
got a probe: each rule's mutant is convicted by the case named for it
(`experiment/mirror_probe.sh`).
Before where the data stays of 2026-10-19 (TERR-1, fleet v0.4):
`eecc9ced012e51138a71cd71404d3cf3de2bfdafddd5dc18576ded0ca7e0547a`,
79/79; the widening added FA14-FA16 and FR67-FR73, gave `MEMBER` its
`TERRITORY` and the fleet its sixth kind, `RESIDENCY` -- the territory
every member that keeps a disk stands in -- and regenerated FA7 from the
real files, which carry the territories and the residency now. The first
run of the new cases was green at once, which is when a court deserves
doubt, and got a probe: each rule's mutant is convicted by the case named
for it (`experiment/territory_probe.sh`).
Before the door of 2026-10-19 (FRONT-2, fleet v0.3):
`247b8f5ed72517d878d1aba7a3c89f93485aa3f4e7378134837362e4508a417a`,
71/71; the widening added FA13 and FR60-FR66, gave the fleet its fifth
kind, `FRONT` -- the member that ends TLS for the devices of one link, the
name it answers to there, derived and never written twice, and the root it
signs under, by its fingerprint -- and regenerated FA7 from the real files,
which carry the door now; each reject is a case where every machine is
faultless alone, and FA7 was green at once because the court's rule and
the files' author were the same desk, which is when a court deserves doubt
and got the probe of a real boot instead.
FR59 moved within the same seat, before it was ever committed: its asker
now names a GATEWAY, because the machine court refuses a question to an
address a machine has no way to (R168), and an asker with no gateway was
refused there, for the wrong reason, before the fleet could say that no
ROUTE joins its link to the authority's. Found by the probe's first
production run on the widened machine court.
Before the time authority of 2026-10-05 (TIME-1):
`5920f74c1f0fd971179ae6addc856a15fd793034a12a9856221b6ba83cfb2e91`,
60/60; the widening added FA12 and FR50-FR59 -- a fleet takes the time
from ONE member it enrolls, whose machine answers on a port from a clock
it has (FR50-FR54), and every member that asks takes that member's word:
the address and port it answers on (FR56, FR57), the key it is enrolled
as (FR58), and a way there (FR59); a question nobody was declared to
answer is refused (FR55). Each is a case where every machine in the fleet
is faultless alone.
Before the ROUTE seat of 2026-10-04 (FWD-1, fleet v0.2):
`9c5e200f0167bdbb61cf0894580fe919f56b13398ceac0c45535b75576c3ac6b`,
32/32; the widening added FA7-FA11 and FR27-FR49, gave the fleet its
fourth kind and `FLEET` its `LINKS`, and took FA7 verbatim from the real
files of the smallest cloud. Before the RETIREMENT seat of 2026-09-26 (RET-1):
`bb1f8349ec64fc458b5a4c6a80dbd30a8ab400cf853640080ae134c4730e4c3b`,
22/22; the widening added FA5-FA6 and FR19-FR26, gave the fleet its
third kind, and made FR5 compare keys rather than their spelling.
Before the HARDWARE clause of 2026-09-14 (HDW-1):
`caafed59342bc87c75efe291696eb4c493ff7a6a1af72048fa1aadb9454c0dee`,
16/16; the widening added FA4 and FR14-FR18, and gave MEMBER its
`HARDWARE`.)

Born at 16/16 with the fleet court of 2026-09-14 (FLT-1). Re-pin this
digest in the same commit that changes `fixtures.json`, as the machine
grammar's own `PINNING.md` requires of itself.

## Scoreboard

| runtime | how | conformance |
|---|---|---|
| Zig (`src/fleet.zig`) | `zig build court` / `harb court --fleet` | **128/128** — 22 accepts, 106 rejects (114/114 before the sealed link; 89/89 before MIRROR; 79/79 before RESIDENCY; 71/71 before FRONT; 32/32 before ROUTE; the first run of the ROUTE widening was 56/58, and the two it refused were MY fixtures, each for the wrong reason, so the court convicted its own author twice before it was green) |

`zig build court` runs BOTH grammars: the machine fixtures first, the
fleet fixtures after. One step, two courts, because a fleet is no better
than the machines in it and a change to either can break the other.

## What is different about a fleet fixture

A machine fixture is one source string. A fleet fixture is a SET, so
each case carries the machine files it names **inside itself**:

```json
{
  "id": "FR8",
  "source": "DEFINE FLEET ... MEMBER box ... MEMBER autre ...",
  "files": { "box.machine": "...", "autre.machine": "..." },
  "refusal": "already serves salle"
}
```

The parser takes a `Resolver` rather than reading the disk: the court
hands over the fixture's own texts, the CLI reads files beside the fleet
file. A fixture stays one self-contained case and the court needs no
scratch directory.

## The join, and the constant it replaced (HDW-1)

`HARDWARE` on a MEMBER says which physical unit it is, and five
refusals hold the promise against the machine: hardware that is not an
address (FR14), two members claiming one device (FR15), a device that
asks on a served link and is in nobody's register (FR16), a device
promised one address that takes another (FR17), and a server that
appears in its own register (FR18). **22/22**, from 16/16.

What it removed is worth more than what it added. The correspondence
between the address `makeen_names` promises and the device that claims
it lived in a `-device ...,mac=` flag in `experiment/os6_names.sh`.
That script now reads both addresses through `harb fleet <file>
hardware <member>`, and the proof is that **the 66-line names pin
matched unchanged** on the first run afterwards: the declaration
supplies exactly what the constants did, and now the court can check it.

## The ways between links: ROUTE (FWD-1, fleet v0.2)

`LINKS [front, core]` names several wires where `LINK` named one, and
`ROUTE` says two of them are joined and through whom. Twenty-four cases
hold it (FA7-FA11, FR27-FR49), and the interesting ones are the ones no
single machine can fail:

- **the door** (FR39, FR40): a machine that says `FORWARD` joins every one
  of its links, whether or not anybody meant it to. The fleet must say it
  was meant, for EVERY pair, or the box is a door nobody agreed to;
- **the way is a machine of the set** (FR34-FR38): on every link it joins,
  with an address others can send to, and it forwards -- a way that does
  not forward is a wall, and a route over it is a promise nothing keeps.
  One way between two links (FR38): a member has one gateway, and cannot
  be sent through two;
- **everyone takes the way, or leaves the link** (FR42-FR47): a route is
  a way BOTH ways, because no filter exists to make it one-way and an
  answer needs a way back as much as a question needs a way there. So a
  member of a joined link has a gateway that IS the way (FR42, FR43,
  FR44), is told the way by a lease from the one machine that can offer it
  -- the link's own server (FR45) -- and does not say there is none
  (FR46), and its perimeter reaches the other links (FR47). A till whose
  route is right and a server with no way back are each faultless alone;
- **a route to nowhere** (FR48): a destination that is a declared link no
  route joins to this one is a claim that a way exists, and the fleet is
  the one place that knows it does not;
- **one wire has one prefix** (FR41), because machines that disagree where
  a wire ends are each faultless alone.

FA7 is `machines/cloud_links.fleet` and the three machine files it names,
VERBATIM, taken mechanically from the files: the court judges the real
smallest cloud, and `experiment/os8_links.sh` boots it. FA9 is the
other half: a link no route joins asks nothing of its members.

The first run of this widening was 56/58, and the two cases the court
refused were the fixtures' own -- FR44 and FR45 each tripped an EARLIER
rule (a forwarder on the link is itself a member that must take the
other route; a server of a joined link is itself a member that must
declare its gateway), so each refused for a reason that was true and was
not the one the case was written for. A court that refuses for the wrong
reason is not a court of that rule, and its author is the first thing it
convicts.

## The door: FRONT (FRONT-2, fleet v0.3)

`FRONT` names the member that ends TLS for the devices of one link, and
the root it signs under. Eight cases hold it (FA13, FR60-FR66), and what
they judge is what no machine can: that the door is a machine of the set
(FR60) standing on a link the fleet declares (FR61, FR62); that it HAS a
name there -- a certificate carries a name, and a device asks for one --
which is the link's domain when the member serves the link, or the name
the link's server promises it (FA13), and which does not exist on a wire
nobody serves (FR63) or for a member nobody names (FR64); that the root is
written as the device prints it, 16 lowercase hex (FR65); and that a link
has one door (FR66). The name is DERIVED, so FA7 and FA13 say what it must
be (`front_host`): a derivation that silently changed would leave the
fleet accepted and every device asking the wrong name.

What it buys is the join, as HARDWARE did: `machines/cloud_links.fleet`
says `ROOT`, `experiment/os8_links.sh` makes the root at every run, writes
its fingerprint into a copy of the fleet, and holds the till's own line --
`signed under the root fingerprint ...` -- to what that copy declares. The
root that signed for the door and the root the fleet names are one value
read twice, and the pin says so by giving both the same `FP1`.

## Where the data stays: RESIDENCY and TERRITORY (TERR-1, fleet v0.4)

`TERRITORY` on a MEMBER says where that machine physically stands, and
`RESIDENCY` says where the fleet's data stays; the court refuses, before
anything boots, a member that keeps a disk and stands anywhere else. Eleven
cases hold it (FA14-FA16, FR67-FR73 and FA7 regenerated), and what they
judge is what no machine can: a box with a disk is faultless alone, in
whatever country somebody put it.

- **the law binds the members that keep data** (FA14, FR70, FR72, FR73): a mount that
  survives the power (ext4, vfat or littlefs: a FAT partition, FR72, and an edge sensor's flash, FR73) and that something can write.
  A member that keeps none is free to stand elsewhere (FA14's till), and so
  is one whose only disk is read-only (a program store) or volatile (tmpfs):
  a disk that keeps nothing new is not data (FA16);
- **a member that keeps data must say where** (FR69): a disk nobody can
  place is one the fleet cannot hold to the law, and "no territory" is
  refused, never read as "wherever the law wants";
- **a law that binds nobody is refused** (FR68): the residency of a fleet in
  which no member keeps a disk is a law nobody can see broken -- usually a
  machine file that lost its mount, which nothing else would notice;
- **one fleet, one place for its data** (FR67): two residencies would leave
  the court holding every member to two laws with no way to say which wins;
- **one spelling for one place** (FR71): a territory is a lower_snake name,
  and the tokenizer that already refuses every other word spelled two ways
  refuses `TN` beside `tn`;
- **a territory with no residency is information** (FA15): the roll shows it
  and nothing holds the members to anything. A fleet is not forced to
  declare a law to say where its machines are.

What it does not do, stated: the territory is the operator's word and is
never observed (the floor has no way to tell a country), so what the court
judges is the declaration; and the law is the fleet's, whole, because a fleet
does not yet name which world runs on which member, so "this solution's data"
is read as "every member's disk".

## The court judges this pin (PIN-1)

A pin is a claim that these verdicts are about ONE file, and until
2026-09-26 nothing received it: the rule "re-pin in the same commit that
changes `fixtures.json`" was kept by people remembering, and the rename
of 2026-09-20 forgot it for the machine grammar. The court now hashes the
fixtures before it judges a case and refuses to call the result
conforming when the pin names another file -- the verdict reaches the
exit code (VDCT-1), so `zig build court` fails on a stale pin even when
every case passes.

## Retirement: a key a member USED to have (RET-1)

`RETIREMENT` names a member, a key it held, and the one entry that key is
trusted THROUGH. Eight refusals hold it (FR19-FR26):

- a retirement of nobody (FR19), a key that is not a key (FR20), a head
  that is not the hash exactly as the journal writes it (FR21 -- a head
  differing only in case would never be reached, and the refusal would
  come at verify time, years later, for the wrong reason);
- **a retirement with no head at all (FR22)** -- the refusal that is the
  whole design: a retired key with no entry it is trusted through
  vouches for whatever its holder signs next;
- a key both held and retired (FR23), retired while it is another
  member's (FR24), or retired twice (FR25);
- and FR26, which is FR5 corrected: one key, one place, compared as a
  KEY. FR5 compared the text, so `aa..` and `AA..` -- one key -- passed
  as two, and a retirement check built on the same comparison would
  have inherited the hole.

## The checks these fixtures exist for

Every reject is a case where **each machine is faultless alone**. That
is the whole justification for a second file, and FR8 is the clearest:
two boxes that each declare themselves the server of `makeen` both pass
`harb check`, and the network they make is broken. `src/fleet.zig`'s
third unit test states it by declaring both machines successfully and
then refusing the fleet.

## Attribution, judged beside the code

Three unit tests in `src/fleet.zig`:

- a box verifies another device's record holding **nothing but its
  public key** — three chained entries, signed by a key the verifier
  does not have, verified;
- a member with no key enrolled is `not_enrolled`, never guessed; a name
  that is not a member is `no_such_member`;
- one word changed in an entry (the verdict) is caught with its
  position, and the same record offered as another device's is refused.

And the arc end to end on a real device, pinned at **26 lines**
(`machines/fleet.expected`, `experiment/os7_fleet.sh`): a key made on
first boot, published with `attest --export`, enrolled by hand, and the
record verified by a process that never held the secret — then the same
three negatives against the real artifacts.

The device makes a NEW key on every run of that script, and the pin
still holds, which is the point: each distinct key becomes `KEY1`,
`KEY2`, … in order of appearance, so the persistence claim survives the
normalisation and only the randomness is erased.

## The defect the first run of that script exposed

The normaliser matched `fingerprint [0-9a-f]+` and the transcript
contained `fingerprint after its next boot` — so it read the `af` of
`after` as a fingerprint and wrote a normalised token into the middle of
an English word. Values are now MARKED by `sed` at their exact lengths
(64 hex for a key, 16 for a fingerprint) before `awk` maps the distinct
ones. The same fragility was in `experiment/os2_image.sh` since IDN-1,
unexposed only because no line there put a word after `fingerprint`.
