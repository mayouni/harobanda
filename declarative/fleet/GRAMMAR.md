# fleet v0.6 — the grammar of a set of machines

## Why there is a second file and not a bigger one

Every check the machine grammar makes can be made by reading one
machine. Some checks cannot be made that way at all:

- two boxes that each declare themselves the server of `makeen` are each
  a faultless machine, and together they are a network where two
  machines hand out the same addresses;
- two machines that each take `192.168.10.7` are each correct alone;
- a till that asks for an address on a link nobody serves is a till that
  never gets one, and nothing in its own file is wrong.

Those are facts about a SET, so they are declared in a file about a set.

It is the **same language** — the same tokenizer, the same clause
machinery, the same refusal channel, the same mandatory `RATIONALE`. A
file is judged by which kinds it may contain: a machine file that
declares a `FLEET` is refused by name, and a fleet file that declares a
`MACHINE` is refused by name.

## The kinds

### DEFINE FLEET — exactly one, and first (FR1, FR3)

| clause | value | obligation |
|---|---|---|
| `LINK` | ident | optional — the wire these machines share. Within one fleet, every member's `NETWORK` of this name is the same physical link, which is what makes the address checks mean anything. Without it a fleet is an estate and not a network, and only the identity checks apply |
| `LINKS` | name list | optional (fleet v0.2, FWD-1) — several wires, where `LINK` names one: a `NETWORK` of any of these names, on any member, is that wire, and every per-link check below is made on each. `LINK x` and `LINKS [x]` mean one thing, and a fleet says it once (FR27); an empty list is not a declaration (FR28), and a link named twice is refused (FR29). A fleet that declares neither judges only the identity checks |
| `TIME_AUTHORITY` | ident | optional (TIME-1, STZ-OS-RULING-07) — the ONE member whose word about the time this fleet takes: a member of this fleet (FR50), enrolled (FR51), whose machine answers the time on a link (FR52). A member that answers the time in a fleet that names no authority is refused (FR53), and so are two that answer (FR54). A fleet that declares none has records that are ORDERED and UNDATED, which is true, and refuses a member that asks somebody for the time (FR55) |
| `SEALED` | name list | optional (fleet v0.6, SEALED-1, `doc/SEALED.md`) — the links whose members speak sealed: each a link this fleet declares (FR94). On a sealed link every member seals it (FR95) as one network (FR106), its sealed address ending as the plain address it has there (FR105); the link has a server (FR104), which seals with every member the fleet enrols with a SEAL (FR100) and with no key nobody enrols (FR103); each member names the server's own key (FR101) and address (FR102). A machine that seals a link the fleet does not declare SEALED is refused (FR96) |

### DEFINE MEMBER — one machine of the set

| clause | value | obligation |
|---|---|---|
| `DECLARATION` | string | required — a `.machine` file, resolved beside this fleet file. It must be readable (FR13) and must itself be judged; a member's own refusal is reported WITH the member, because a line number in a file the reader did not open is not an answer (FR12) |
| `KEY` | string | optional — the member's enrolled Ed25519 **public** key, 64 hex characters (FR6) |
| `HARDWARE` | string | optional — which physical unit this member is, six pairs of hex (FR14). One device, one member (FR15) |
| `TERRITORY` | ident | optional (fleet v0.4, TERR-1) — where this machine physically stands: a country, a site, written as a lower_snake name, one spelling for one place (FR71). The operator's word and never observed. It is what a `RESIDENCY` holds the member to when the member keeps a disk (FR69, FR70); in a fleet with no residency it is information the roll shows |
| `SEAL` | string | optional (fleet v0.6, SEALED-1) — the member's enrolled SEALING public key, 64 lowercase hex, the half its `harb attest` prints beside the device key, enrolled by hand like it: only for a machine that declares a SEAL (FR97), one key one box (FR98), and never the member's device KEY (FR99: one key signs, the other agrees keys) |

### DEFINE RETIREMENT — a key a member USED to have (RET-1)

| clause | value | obligation |
|---|---|---|
| `MEMBER` | ident | required — the member the key belonged to (FR19) |
| `KEY` | string | required — the retired Ed25519 public key, 64 hex (FR20). One key, one place in a fleet, held or retired (FR23–FR26) |
| `THROUGH` | string | required — the hash of the last entry the fleet trusts this key for: 64 lowercase hex, exactly as `harb fleet … verify` prints it once that record has verified (FR21). Its absence is refused in words that say why (FR22) |

### DEFINE ROUTE — a way between links (FWD-1)

| clause | value | obligation |
|---|---|---|
| `BETWEEN` | name list | required — the links it joins: at least two (FR33), each one the fleet declares (FR31), none twice (FR32). A route in a fleet that declares no link joins nothing (FR30) |
| `THROUGH` | ident | required — the member that is the way: declared (FR34), with a network on every one of those links (FR35), a STATIC address on each, because a way is an address somebody else sends to (FR36), and a machine that says `FORWARD` (FR37) |

A machine says `FORWARD` and the fleet says it was meant: **a machine that
forwards is a door**, joins every one of its links whether or not anybody
meant it to, and the fleet must have a route through it for every pair of
them (FR39, FR40). One way between two links (FR38).

### DEFINE RESIDENCY — where the fleet's data stays (TERR-1, fleet v0.4)

| clause | value | obligation |
|---|---|---|
| `TERRITORY` | ident | required — the territory every member that keeps data stands in. A member **keeps data** when its machine declares a mount that survives the power (`ext4`, `vfat` or `littlefs`) and that is not read-only: a volatile disk (`tmpfs`) and a program store nothing can write keep nothing new |

At most one in a fleet (FR67): a fleet's data stays in one territory, or the
court holds every member to two laws and cannot say which wins. It is a
declaration of its own, not a clause of `FLEET`, because why data stays
somewhere -- a law, a contract, a promise to a client -- is the fact an
auditor reading the file will need, and every declaration says why it is
there (`RATIONALE`).

Every member that keeps data must say where it stands (FR69) and must stand
where the data stays (FR70); a fleet in which no member keeps data cannot
have one (FR68), because a law that binds nobody is a law nobody can see
broken. A member that keeps none -- a till, a sensor with only volatile
memory -- is free to stand anywhere, and the court says so (FA14, FA16).
What the court reads is the DECLARATION: the box in the wrong country is
refused where it is declared, before anything boots, and not found where it
is plugged in.

### DEFINE MIRROR — a copy of a world's directory (MIR-1, fleet v0.5)

| clause | value | obligation |
|---|---|---|
| `FROM` | ident | required (FR92) — the member that gives the directory: a member of this fleet (FR74), whose machine declares a `MIRROR_OF` (FR80). A word and not a string (FR93) |
| `TO` | ident | required — the member that keeps the copy: a member of this fleet (FR75), not the same one (FR76), whose machine declares a `MIRROR_FROM` (FR81) |

A MIRROR is a declaration of its own, as ROUTE and FRONT are, because why a directory
is copied -- so that the loss of one machine is not the loss of what it held -- is the
fact an auditor reading this file will need. And it is the fleet's, because which two
machines are the two ends of one copy is a fact about a SET: the source says only whom
it gives to (a key) and the keeper only whom it takes from (an address, a port and a key),
and each is faultless alone while the pair does not meet.

### DEFINE FRONT — the door of a link (FRONT-2, fleet v0.3)

| clause | value | obligation |
|---|---|---|
| `MEMBER` | ident | required — the member that ends TLS for the devices of the link: declared (FR60), standing on that link (FR62), and with a NAME there, because a certificate carries a name and a device asks for one. The name is DERIVED, never written twice: the link's domain when the member serves the link (the box IS `front.cloud`), or `peer.domain` when the link's server promises the member an address under that name (FA13). On a wire nobody serves there is no name (FR63), and a member the server promises nothing has none (FR64) |
| `LINK` | ident | required — the link whose devices ask the door: one the fleet declares (FR61). One door per link (FR66) |
| `ROOT` | string | required — the fingerprint of the root the front signs under, 16 lowercase hex exactly as `harb get --tls` prints it from a device (FR65). What a device printed and what the fleet declares can then be compared by anyone holding this file: a different value is a different root, and somebody else answered |

**A front is a way of its own.** `FORWARD` governs the packets that pass
THROUGH a machine; a front is that machine asking the server on the
device's behalf, by its own leg on the server's link. So a door on a member
of two links reaches the second link's server whether or not a `ROUTE`
joins the links, and the `FRONT` declaration is the fleet saying that door
was meant, as a `ROUTE` says a forwarder was. `experiment/os8_links.sh`
shows it: the box with `FORWARD` taken out is silent about the far link,
and its door still answers.

**A route is a way both ways.** No packet filter exists to make it one-way,
and an answer needs a way back as much as a question needs a way there, so
a joined link is joined for everyone on it: a member either has the way to
the others or sits on a link that is not joined.

- a member with a **static** address declares a `GATEWAY`, and it is the
  way (FR42, FR43, FR44: a gateway that is not the way sends a packet
  where nothing forwards it, and a link with two ways on it gives a
  member one gateway for both);
- a member that **asks by dhcp** is told the way by the lease, and the
  only machine that can offer it is the link's own server (FR45), which
  sends a router option exactly when it forwards (`names.zig`);
- it does not say `EGRESS none` for a joined link (FR46), and where it
  lists destinations they TOUCH every other link the route joins
  (FR47): a wider prefix does, and so does a `/32` to the one server,
  which is the least privilege a perimeter can ask;
- and a destination that is a declared link no route joins to this one is
  a route to nowhere (FR48).

One wire has one prefix (FR41): members that disagree where it ends are
each faultless alone. And two wires have two (FR49): links that share
addresses are one address space with two ends, and a machine on both has
two connected routes for it, so the court would call them joined and no
packet could use the way.

**Names follow the way, never the other way round.** The server of a link
answers for the full names on the other links it serves only when its own
machine forwards (`names.zig`), so "a name that resolves and a way that
is closed" cannot be declared: the box that is not the way is silent about
the far link. `experiment/os8_links.sh` shows both.

## Enrolment is not prophecy

A `KEY` is absent until the device exists. It cannot be otherwise: the
key is made on the device, on its first boot, from its own randomness
(IDN-1), and a declaration written beforehand cannot know it.

So a member without a key is **not refused** — it is REPORTED. `harb
fleet` names every member that keeps a signed record and has no key, in
those words: *nobody can verify what it signs*. The court refuses what
is wrong; the roll says what is incomplete.

The enrolled key implies the fingerprint the device prints on its own
console at every boot (`sha256(public)[0..8]`), and the roll prints that
fingerprint beside the member, so an operator compares the two by eye.
That is the whole of enrolment and it is deliberately manual: a fleet
that enrolled whatever key answered would attribute records to whatever
device happened to be plugged in.

## Why HARDWARE is here and not in the machine file

A machine file is a DESIGN, and one design images many devices. A
hardware address belongs to one of them. It is the same distinction the
key already makes: both are facts a DEPLOYMENT learns, never facts a
design states, so both live on the member.

What it buys is the join. `machines/makeen_names.machine` promises
`192.168.10.40` to a peer identified by a hardware address;
`machines/caisse_makeen.machine` is the till and says nothing about its
own hardware. Until HDW-1 the only thing connecting the two was a
`-device ...,mac=` flag inside `experiment/os6_names.sh` — the one fact
about that deployment that was not declared anywhere, in a repository
whose whole argument is that such facts must be.

With `HARDWARE` on the member the court holds the promise and the
machine against each other (FR16, FR17, FR18), the roll says which
promise each member answers to, and the script reads the address from
the declaration through `harb fleet <file> hardware <member>` instead
of carrying a constant.

```
caisse -- caisse_makeen (caisse_makeen.machine, asks)
    -- 52:54:00:12:34:61, promised 192.168.10.40 as caisse
```

(An indented line continues the one above it: the roll prints this
as one line. Every transcript quoted in these pages is wrapped the
same way, so no code block is wider than GitHub shows.)

A `PEER` that no member claims is NOT refused: the kitchen printer is a
declared peer of the box and will never be a Harobanda machine. The fleet
checks the members it has, and says nothing about the rest of the wire.

## What the fleet refuses (the checks no single machine can fail)

| id | refused |
|---|---|
| FR1 | a fleet file that declares no `FLEET`, or more than one |
| FR2 | a `MACHINE` (or any machine kind) in a fleet file |
| FR3 | a `FLEET` that is not the first declaration |
| FR4 | two members naming the same declaration — the fleet would count one device twice |
| FR5 | two members carrying the same key — a key that appears twice attributes one device's records to two |
| FR6 | a `KEY` that is not 64 hex characters |
| FR7 | two members whose machines share a `MACHINE` name — a signed record names its machine, and two of them would be one name |
| FR8 | two members serving the same `LINK` — one link, one server of names |
| FR9 | two members holding the same static address on the `LINK` |
| FR10 | a member taking an address the link's server has PROMISED to a `PEER` — the promise is the one place an address is written, and a second claim is a second source of truth |
| FR11 | a `LINK` with a member asking by dhcp and no member serving it |
| FR12 | a member whose own declaration is refused |
| FR13 | a member naming a declaration that cannot be read |
| FR14 | a `HARDWARE` that is not six pairs of hex |
| FR15 | two members declaring the same hardware — one device, one member |
| FR16 | a member that asks by dhcp on a served link whose hardware the server has in no `PEER`: it would never get an address, and there is no pool to fall back on |
| FR17 | a member the server promises one address and which takes another itself |
| FR18 | the link's own server declaring hardware that appears in its own register — a server does not ask itself for an address |
| FR19 | a `RETIREMENT` of a member nobody declared — a key is retired FROM a device |
| FR20 | a retired `KEY` that is not an ed25519 public key |
| FR21 | a `THROUGH` that is not the hash exactly as the journal writes it — one differing only in case would never be reached, and the refusal would come at verify time, years later, for the wrong reason |
| FR22 | **a `RETIREMENT` with no `THROUGH`** — a retired key with no entry it is trusted through vouches for whatever its holder signs next |
| FR23 | a key a member still holds, retired — a key is the device's or it is retired, never both |
| FR24 | a retired key that is another member's key — FR5's rule, which a retirement must not become a way around |
| FR25 | a key retired twice |
| FR26 | one key spelled two ways (`aa..`, `AA..`) on two members — FR5 corrected: it compared the TEXT, and hex is case-blind |
| FR27 | `LINK` and `LINKS` together: one fact twice |
| FR28 | an empty `LINKS` |
| FR29 | a link named twice in `LINKS` |
| FR30 | a `ROUTE` in a fleet that declares no link |
| FR31 | a `ROUTE` between a link the fleet does not declare |
| FR32 | a `ROUTE` that names one link twice: a link is joined to another, never to itself |
| FR33 | a `ROUTE` between fewer than two links |
| FR34 | a `ROUTE` through a member nobody declared |
| FR35 | a `ROUTE` through a member with no network on one of its links |
| FR36 | a `ROUTE` through a member that asks for its address by dhcp: a way is an address somebody sends to |
| FR37 | a `ROUTE` through a machine that does not `FORWARD`: a way that does not forward is a wall |
| FR38 | two routes joining the same pair of links: a member has one gateway |
| FR39 | **a member that `FORWARD`s and no route goes through it: a door nobody agreed to** |
| FR40 | a forwarder among whose networks some pair is joined by no route through it |
| FR41 | one link, two prefixes: two members that disagree where the wire ends |
| FR42 | a member of a joined link whose `GATEWAY` is not the way |
| FR43 | a member of a joined link, static, that declares no `GATEWAY` |
| FR44 | a link with two ways on it: the member's one gateway is the way for one of them only |
| FR45 | a dhcp member of a joined link whose server is not the way: its lease names no router |
| FR46 | a member of a joined link that says `EGRESS none` |
| FR47 | a member whose `EGRESS` touches nothing on another link the route joins to its own |
| FR48 | a route to a declared link that no route joins to the member's own: a route to nowhere |
| FR49 | two declared links whose prefixes share addresses |
| FR50 | a `TIME_AUTHORITY` that names nobody in the fleet |
| FR51 | **a time authority that is not enrolled**: a statement nobody can check against a key is a claim and not a time |
| FR52 | a time authority whose machine answers on no link: it cannot answer |
| FR53 | a member that answers the time, in a fleet that never named an authority: a statement from a member nobody was declared to trust |
| FR54 | two members that answer the time: a record would be dated by whoever the asker happened to reach |
| FR55 | a member that asks for the time of its record, in a fleet with no authority: a question nobody was declared to answer |
| FR56 | a member that asks an address the authority does not answer on: it would ask somebody who is not the authority |
| FR57 | ... or a port it does not answer on |
| FR58 | **a member whose `TIME_KEY` is not the authority's enrolled key**: it would believe another's answer |
| FR59 | a member that asks the authority from a link the authority's is not joined to: a question with no way there |
| FR60 | a `FRONT` that is nobody in the fleet: a door is a machine of the set |
| FR61 | a `FRONT` on a link the fleet does not declare |
| FR62 | a `FRONT` whose member has no network on that link: a door stands on the link it is asked on |
| FR63 | a `FRONT` on a wire nobody serves names on: a certificate carries a name, and nobody there would give the door one |
| FR64 | a `FRONT` whose member neither serves the link nor is promised a name there by its server |
| FR65 | a `ROOT` that is not 16 lowercase hex: the fingerprint exactly as a device prints it, or no device's line can be held to it |
| FR66 | two doors on one link: a device told to trust the door of its link would have two to choose from |
| FR67 | two residencies: a fleet's data stays in one territory, or every member is held to two laws |
| FR68 | **a residency in a fleet in which no member keeps data**: a law that binds nobody is one nobody can see broken |
| FR69 | a member that keeps data and says no `TERRITORY`: nobody can check that its disk is where the data stays |
| FR70 | **a member that keeps data in another territory than the residency's**: faultless alone, and in the wrong country |
| FR71 | a territory spelled `TN` beside `tn`: one spelling for one place, as for every other word |

## Attribution: one machine verifying another's record

The reason the seat was queued. A device signs its own boot record
(JRN-1) with a key it never sends anywhere, so until now only that
device could verify it — attribution nobody else can test, which is a
claim and not evidence.

```
# judge the set, print the roll
harb fleet <file.fleet>

# attribute a signed record
harb fleet <file.fleet> verify <member> <record>
```

`verify` uses **only** the member's public key. No secret takes part, so
the act is available to anyone holding the fleet file: another box on
the wire, the court on a laptop, an auditor years later.

`experiment/os7_fleet.sh` runs the whole arc on a real device and lets
the negatives decide it — a key made and published, a record carried off
the machine, then one word changed in it (the verdict, which is exactly
the field somebody would want to change) caught by position, the same
record offered as another device's refused, and an unenrolled member
reported rather than guessed at.

## Retirement: trusted THROUGH one entry, and the chain draws the line (RET-1)

A device's key is made on its card, and when the card is rebuilt the new
card makes a new key. Every record the old card signed would stop being
checkable -- for a till's records, the one promise the journal exists to
keep. So a fleet records the keys a member USED to have.

A retired key cannot simply stay trusted. The need that queued the seat
was a card that DIED; the danger is a card that was STOLEN, which goes on
signing with the same key. A date would separate what it signed before
from what it signs after, and this floor has no trusted clock. The chain
has no need of one: every entry's hash covers its `prev`, so ONE hash
fixes every entry before it. A retirement names that hash -- the head of
the last record the fleet verified -- and the key is trusted through
that entry and not one further. Whoever holds the old card can go on
signing, but only by EXTENDING the chain, and an extension is refused by
position, however perfectly it chains.

A record that never REACHES the head is refused as well, even when every
entry in it verifies: a shorter record the device really wrote, and a
different chain the key's holder wrote since, both verify under the key,
and only reaching the head tells them apart. Present the record through
its head.

**Where the head comes from.** The verifier prints it, and only once the
chain has verified:

```
fleet atelier -- temoin: its head is entry 1, hash=... -- the
    entry a RETIREMENT of this key would be trusted THROUGH
```

A head copied out of a file nobody checked is a head somebody else may
have chosen.

**Why a declaration of its own.** Every declaration says why it is there,
and why a key was retired -- a card that failed, a card that went
missing -- is the fact an auditor reading this file years later will
need. The mechanism is the same for both; the RATIONALE is where they
differ.

**Why "retirement" and not "revocation".** Revocation promises the key is
dead. What the fleet can say is exactly how far it is still trusted.

`experiment/os7_fleet.sh` runs it on a real device: the card is rebuilt
(a new disk, a new key), the old key is retired through the head the
verifier printed, both records are heard -- and then the SAVED first card
is booted again. It signs entry 2 with the retired key, and:

```
stolen: fleet atelier -- temoin: entry 2 is not this device's
    under the key retired as carte_1: it comes after the entry
    the fleet trusts this retired key through, ...
stolen: fleet atelier -- 1 entry from there on verifies under
    the retired key all the same: whoever still holds it
    signed after it was retired
```

## Time: one member's word, checked with a public key (TIME-1)

The floor has no date: a machine's journal is ORDERED and UNDATED, and a
time it wrote itself would be the epoch wearing a date's authority. A
fleet that wants dates names the one member whose word about the time it
takes, `TIME_AUTHORITY`, and that member is enrolled like any other: what
it signs is checked with its public key, holding no secret, by anyone who
has this file (FLT-1). What the fleet court judges is what no machine can:
that the authority answers, that every device that asks asks THAT address
and port, takes THAT key's word, and has a way there (FR50-FR59). Each is a
case where every machine in the fleet is faultless alone.

```
# what the authority said about a record, checked here
harb time verify <file.fleet> <statements> [<record>]
```

A statement is `time authority=<fp> entry=<digest> t=<seconds> sig=<sig>`:
the entry whose digest is `<digest>` existed no later than `<seconds>`.
The digest is that of the entry's WHOLE written line, signature and all
(not the entry's own `hash=`, which is a hash of public bytes that anybody
could compute, and ask the time of, before the device had written the
entry; and which two devices running one machine file share). It is an
UPPER bound and says nothing of how long before; it dates that line and,
by the chain, what every entry before it says, and an entry after the last
statement is ORDERED and UNDATED. The verb recomputes each entry's digest
from the record, so a statement about an entry the record does not hold is
refused -- a record cut at its end still hashes and chains, and the
statement about the entry that was cut is what says it used to be longer.
Every field has one spelling (lowercase hex, a time of digits with no
sign and no leading zero, one line end at most), a statement from before
the clock was ever set is refused by whoever reads it, and the signature
is checked over the bytes on the line. It exits 1 on a statement that does
not verify, on one that is not about this record, and on a file with no
statement at all: a verification of nothing is not one. Whose the record
is stays `harb fleet <file> verify`'s question and takes the DEVICE's key:
two questions, two keys, two verbs.

`experiment/os10_time.sh` runs the arc on two machines on one wire, with
the negatives that decide it (a statement changed, another authority, an
entry removed, a record cut at its end, nothing to verify, a fleet that
takes its time from nobody). `machines/time_cloud.fleet` is the fleet it
runs, with a placeholder key: a device makes its key on its first boot and
a file in a repository cannot know it, so the script enrols the authority
into COPIES.

## The door: one member ends TLS for a link, under a root the fleet names (FRONT-2)

The front of a cloud is a world like any server (FRONT-1): `machines/front.pack`
places Caddy on a machine, as an identity with its own directories and the
ports it binds. What the machine cannot say is that the devices on a link are
to TRUST it: which member is their door, by what name, under which root. A
fleet says that, `FRONT`, and judges what no machine can (FR60-FR66). The
device's side is small and deliberately dumb: it is given the root's public
half (staged into its image) and asks the door by its name --
`harb get front.cloud 443 /health --tls --ca /etc/front-ca.crt` -- trusting
that file and nothing else, and its line says the fingerprint of the root
that signed. The fleet's `ROOT` is that fingerprint, so a transcript and a
fleet file can be held together by anybody who has both.

```
# the roll names the door
front door -- gateway is the door of front, as
    front.cloud (192.168.20.1), under the root <fp>

# for a script that stages the root
harb fleet <file.fleet> front <name>
gateway front front.cloud 192.168.20.1 <fp>
```

The root is made BY HAND (`openssl`, in the scene) and seeded on the door's
disk; the floor never generates it and neither does the front. A repository
cannot know a root made at each run, so `machines/cloud_links.fleet` carries
a placeholder and `experiment/os8_links.sh` writes the fingerprint into a
COPY, as `os10_time.sh` enrols a key -- enrolment by hand, FLT-1's design.

## Where the data stays: a law is a line the court reads (TERR-1)

The resilience page (`site/resilience.html`) said it plainly: the Gulf's
clients learned the difference between a law and a copy in a crisis, and the
file should say it in peacetime. `TERRITORY` on a member and `RESIDENCY` on
the fleet are that line. Where the data may be is a fact about a SET -- no
machine knows where the others stand, and a box added in another country is
faultless alone -- so it is declared where a set is, and judged before any
boot:

```
DEFINE MEMBER depot AS (
  DECLARATION "depot.machine",
  TERRITORY tn
) RATIONALE "..."

DEFINE RESIDENCY records AS (
  TERRITORY tn
) RATIONALE "The clients' records stay in the country (...)"
```

```
# the roll names the law and whom it binds
residency records -- the data stays in room; it binds
    gateway and core, the members that keep a disk
```

The mirror that comes next (STZ-OS-RULING-19) is held by it with no new
rule: a mirror is a copy of a directory on a disk of another member, and a
member that holds a copy keeps a disk.

## Copies: the pair is held to each other before anything boots (MIR-1)

The court holds the two ends to each other (`checkMirrors`), and each refusal is a
case where every machine of the fleet is faultless alone:

- **the address.** The keeper asks the address and port the source gives on (FR82,
  FR83), or it would ask somebody who is not the source
- **the two keys.** Both ends are enrolled (FR84, FR85); the keeper takes the word of
  the key the source is enrolled as (FR86); the source gives to the key the keeper is
  enrolled as (FR87). Enrolled, because a listing and a request are checked against keys
  the fleet holds and not against what a machine says of itself
- **a way there.** Where the fleet names wires, the keeper is on the source's link or on
  one a ROUTE joins to it (FR88; FA19 accepts the routed case)
- **one copy per machine.** A machine gives one copy (FR77) and keeps one (FR78), and
  one that keeps a copy gives none (FR79): a chain of copies would make a machine both
  the original of one and the copy of another, and nothing here says what the loss of the
  middle one is
- **no copy the fleet never named.** A machine that gives its directory to a key is the
  FROM of a MIRROR (FR89), and one that takes a copy from an address is the TO of one
  (FR90), or the set holds a copy nobody was declared to keep
- **where it is kept.** A keeper keeps a disk, so the RESIDENCY a fleet already has holds
  it: a copy into another territory than the one the data stays in is refused by the rule
  that holds every member that keeps a disk (FR91), and the mirror needed no rule of its
  own for it. A fleet with no RESIDENCY puts the two where it likes, and the roll says
  where each stands

The roll names the copy: `mirror ledger_copy -- depot gives /data/ledger to annex, which
keeps it in /data/copy and asks every 5 s, in warehouse`. What anyone holding only this
file can check of a copy is `harb mirror verify <fleet> <mirror> <listing> <dir>`: the
listing against the key the fleet holds for the source and for the device it was cut for,
and every file against the digest the listing carries. No secret takes part.

## Named seams (stated, not hidden)

- **Copies.** A MIRROR pairs two members, once on each side: a machine gives
  one copy and keeps one, and a chain or a fan is refused (FR77-FR79). The
  fleet judges the pair's declarations against each other -- the address, the
  two enrolled keys, a way there -- and never the copy: that is a boot's, and
  `harb mirror verify` reads it with the fleet's two keys and no secret. The
  directory is the SOURCE machine's declaration (`MIRROR_OF`), so the fleet
  does not say which world's records are copied beyond naming the machine; a
  keeper's territory is held by a RESIDENCY only if the fleet declares one
  (FR91). A copy outlives its source only while the fleet still enrols the
  key that signed it (RET-1: a retired key is trusted through one entry).
- **Territory.** It is the operator's word, never observed: the floor has no
  way to tell a room from a country, so what the court judges is that the
  DECLARATION is consistent -- every disk is declared and declared where the
  law says -- and not that the box is there. Whoever enrols a member vouches
  for where it stands as for its key. The law is the fleet's, whole: a fleet
  does not yet say which world runs on which member (`MEMBER ... PACKS` is
  not built), so "this solution's data" is read as "every member's writable,
  persistent disk", which also binds a disk that holds no customer data (the
  box's own certificates). One territory per fleet; a law that allows several
  places, or one that keeps a machine OUT of a place, is not built.
- **The door.** One per link, named by the link's server (its domain, or a
  promise), under one root; a device trusts the root's public half it was
  GIVEN, and nothing judges how it got it. What a member trusts is a file in
  its image, not a declaration: the scene holds it to the fleet's `ROOT`, the
  court cannot. The front's configuration (its Caddyfile) restates the
  server's address, which the box's `PEER` already declares -- a second place
  that has to agree, because a world on the box has no resolver of its own;
  deriving the configuration from the declaration (SEE-1) is not built. A
  door is TCP on 443; what it fronts, and how many servers, is the
  configuration's and not the fleet's.
- **Time.** A fleet has ONE time authority, which stands on a clock it
  declares and on nothing else (authenticated network time is not built);
  a statement is an upper bound, never a lower one; and the authority
  answers whoever asks on its link, so a statement dates an entry's bytes
  and proves nothing about who wrote them -- that is the device's key
  (FLT-1), and a holder of that key can compute its own future lines and ask
  their time early. An authority's key that is replaced takes its statements
  with it: a rebuilt card makes a new key, a fleet that no longer enrols the
  old one refuses what it signed, and there is no retirement for an
  authority as there is for a device (RET-1); audit the old statements with
  the fleet file as it was.
- ~~A machine cannot say its own hardware address.~~ **Closed (HDW-1)**
  by putting `HARDWARE` on the MEMBER rather than the machine. What is
  still open: a member's hardware is declared, never OBSERVED, so a
  device plugged in with a different address is caught by the server
  refusing it a lease and not by the court.
- ~~**Forwarding between links** — a fleet declares one `LINK`. A machine
  that routes between two is an act nothing declares yet.~~ **Closed
  (FWD-1)** by `FORWARD` on the machine and `LINKS`/`ROUTE` here. What
  is still open beside it: **transit** (a link reached through two
  forwarders in turn: a route joins links on ONE machine, and the chain
  front -- box -- core -- box -- far is not declared), **one-way reach**
  (a route is a way both ways until a packet filter exists to say
  otherwise), **redundancy** (two ways between two links, FR38), and a
  forwarder's own **hardware addresses**, which a member declares one of
  (`HARDWARE`) and a box on two links has two of: the emulator gives
  them, and no declaration can yet.
- ~~**Revocation** — nothing records a key a device USED to have.~~
  **Closed (RET-1)** by `RETIREMENT`, trusted THROUGH one entry.
  Still open beside it: a fleet cannot say a retired card's records are
  wanted no longer -- retirement keeps them readable, and nothing yet
  retires the RECORDS.
- **Hardware declared, never observed** remains the first seam above;
  the board is where it first matters, and OS-5's plan closes it before
  the board's first boot.
- **Enrolment by hand** is the design, not a gap. An automatic enrolment
  would have to trust the wire, and this floor does not.

## Conformance

`declarative/fleet/fixtures.json`, pinned by sha256 in `PINNING.md`
beside it, judged by `zig build court` (which runs both grammars) or
`harb court --fleet`. Every reject carries the fragment its refusal
must contain, so a runtime refusing for the WRONG reason fails.
