# A sealed link between boxes — the design

*Written 2026-12-16, on STZ-OS-RULING-21 (`doc/PROVENANCE.md`): the first of
the Maqeen set's seven needs, "sealing between two boxes". Read for it that
day: the pinned kernel's own source (linux-6.12.119,
`drivers/net/Kconfig`, `include/uapi/linux/wireguard.h`,
`drivers/net/wireguard/`), this repository's two grammars, and the Maqeen
desk's `docs/DISTRIBUTED.md` (maqeen dba437d). Nothing is built yet; each
rung of section 7 ends with something judged.*

## 1. What is asked

Maqeen sets a Core and its Posts on one site, over cable, Wi-Fi, long-range
radio or a mobile network, and makes one rule: **the carrier is never
trusted** -- no box speaks over a radio before its messages are sealed. On
this floor today, between two machines:

- the mirror's copy is **signed**, so it cannot be changed unseen, and "the
  bytes cross the link in the clear" (MIR-1's named seam);
- a time statement and a fleet's records are signed too, and readable;
- what programs say to each other (a server and its clients) is plain
  unless the program brings its own TLS, as the front does (FRONT-1).

Sealed means: **a box on the wire that is not a member reads nothing, and
can change nothing unseen, whatever program sent it.**

## 2. The mechanism: the kernel's own WireGuard

WireGuard is a sealed tunnel built into the pinned kernel (since 5.6):
5,156 lines of C in `drivers/net/wireguard/`, one generic-netlink family
(`wireguard`, two commands), keys of 32 bytes, and a peer is nothing but a
public key, an address to send to, and the addresses it may speak for.
It seals every packet a box sends to a peer -- the floor's and every
program's -- over any carrier that carries IP.

Chosen over sealing each of the floor's exchanges in harb because the
programs' traffic is the larger half: a Post's world asking the Core's
server is the set's daily traffic, and no program should have to remember
to seal it. Chosen over a userspace tunnel because the floor runs no
daemon it can avoid (SRV-1), and the kernel's needs no process at all once
configured.

What it is not: post-quantum by itself (its key exchange is Curve25519);
its pre-shared-key slot is where RADAR-PQNOW-01's direction lands, a later
rung. And it carries IP only: a long-range radio without IP needs sealing
per message, a later step of need 7.

## 3. The one decision that matters: the clear wire is absent, not unrouted

A tunnel beside a working plain network is a fence: a program can still
address the peer's plain address, and the floor has no packet filter to
stop it (EGR-1's named seam). So the plain wire is taken out of every
program's sight with the mechanism the floor already uses for isolation,
a **network namespace** (NS-1, MNT-1):

- PID 1 makes one namespace, **the carrier**, and moves the physical
  interface (`eth0`, later `wlan0`) into it;
- it creates the WireGuard interface (`seal0`) inside the carrier, so the
  tunnel's own UDP socket lives there, then moves `seal0` back into the
  machine's namespace -- a WireGuard interface keeps its socket in the
  namespace it was born in (the kernel's documented behaviour, wireguard.com
  "Routing & Network Namespace Integration");
- every world, and PID 1's own services that are not about the wire, see
  `lo` and `seal0` and nothing else.

Then "every packet between two boxes is sealed" is not a policy to keep:
**there is no plain interface for a program to use.** This is section 10.2
of `doc/OWNKERNEL.md` ("from fences to absence") done on Linux today.

What stays in the carrier, outside the seal, by necessity: the tunnel's
own UDP, the address service that gives Posts their plain address (NAM-1),
and, with need 4, the joining door, which must hear a box that has no key
in the set yet. Each is the floor's own code, named in the transcript.

## 4. What is declared, and where

Following the shape the time authority and the mirror already use: what a
**machine** does is in its machine file; who the **peers** are is a fact
of the deployment, held to the machine by the fleet court.

**The machine** (`declarative/machine/`):

- `SEAL "<path>"` on the MACHINE: where the box keeps its sealing key, a
  Curve25519 private key made at first boot like `IDENTITY`, on a declared
  persistent mount, never leaving the box. A separate key from the device
  key, on purpose: one key signs, the other agrees keys, and a weakness in
  one use never reaches the other.
- on a NETWORK: `SEALED "<prefix>"` -- the sealed addresses this link's
  members speak on (for example `10.66.10.0/24`), and the member's own one;
  the plain address stays the carrier's.
- on each PEER the link's server already declares (NAM-1's register):
  `SEAL "<64 hex>"`, the peer's sealing public key; a box that is not a
  server names its server's key (`SEAL_WITH`), as `TIME_KEY` names the
  time authority's.

**The fleet** (`declarative/fleet/`):

- `SEALED yes` on a LINK: every member on it seals, the court refuses a
  member there that declares no sealing key, and refuses a machine whose
  declared peer key is not the one the fleet enrols for that member (the
  shape of FR58 and FR86);
- on each MEMBER, the sealing public key, enrolled by hand like its device
  key (FLT-1). One enrolment act covers both: the box prints both public
  keys in one line its device key signs (`harb attest`), so Maqeen's "one
  mark compared, one yes" stays one mark -- the fingerprint of that line.

Names (NAM-1) answer with the sealed addresses on a sealed link, so a
program asks `core.site` and reaches it through the seal without knowing
there is one.

## 5. What PID 1 says

In the order it does it, each line said only after the kernel read back
what was asked (NS-1, CON-1):

```
boot: carrier -- eth0 moved out of the machine's sight
boot: seal -- curve25519, custody a file at /data/seal.key,
    fingerprint KEY2
boot: seal0 -- 10.66.10.1/24, 2 peers, every packet to them
    sealed; the plain wire is in the carrier only
```

A peer whose handshake never completes is a fact for the transcript, not
a refusal of the boot: a Post may be switched off.

## 6. What it does not give, read before any promise

- **Traffic analysis.** A box on the wire still sees that two members
  speak, when, and how much.
- **A member that lies.** Sealing proves which enrolled box sent a packet;
  what the box says is its world's word, judged as before.
- **Post-quantum secrecy**, until the pre-shared key rung.
- **Non-IP carriers**, until need 7's second step.
- **The carrier's own services** (the address service, the joining door)
  are plain by necessity, and say so.

## 7. Rungs, in the order things depend on each other

1. **A netlink client in harb.** harb configures networks with ioctl calls
   today; WireGuard needs netlink to create `seal0` (route netlink,
   `RTM_NEWLINK` of kind `wireguard`) and to give it keys and peers
   (generic netlink, `WG_CMD_SET_DEVICE`). Small, in `src/`, with unit
   tests on Linux that read back what they set (`WG_CMD_GET_DEVICE`).
2. **The kernel and the key.** The image derives `CONFIG_WIREGUARD` for a
   machine that seals; PID 1 makes or loads the sealing key and says so.
3. **The grammars and their courts.** The clauses of section 4 and their
   fixtures in both grammars, re-pinned, each refusal carrying its
   fragment.
4. **The carrier namespace and the tunnel.** One machine boots, makes the
   carrier, `seal0` and the peers from its declaration, judged by its pin.
5. **The scene.** Two members and a stranger on one wire (QEMU's
   `filter-dump` records the wire): a world on one member asks the other's
   server by name and gets its answer; the recording of the wire holds no
   byte of that answer; the stranger reaches nothing; and a world on a
   member asked for the peer's plain address is told there is no way --
   the carrier is absent from its view. Pinned, then probed with mutants:
   the interface left in the machine's namespace, a peer key not enrolled,
   the key left in the clear on the image.
6. **The Maqeen sample.** maqeen's `machines/factory_sample/` gains the
   sealed link, and its own check (`guards/set_check.haro`) runs it.

*Amended 2026-12-17.* **Rungs 1 and 2 are built.** Rung 1
(`src/netlink.zig`, harobanda 8c0270d): the netlink client, judged on
Linux by making `seal0` in a namespace of its own, keying it and reading
it back. Its test found two defects before any boot did: a message too
long wrote past its buffer when a nest was closed, and the kernel ends a
dump with DONE and no acknowledgement, so the first loop waited for an
hour and a half -- at boot, a hang of PID 1. DONE ends a request now,
and every receive is limited to five seconds. Rung 2 (SEALED-1): `SEAL`
and `SEALED` in the machine grammar (A64, R281-R289, 353/353), the
kernel's `CONFIG_WIREGUARD` derived, and `machines/qemu_seal.machine`
booted and pinned at 14 lines -- the key created on the disk, `seal0`
with its sealed address, and the key read back from the kernel before
the line is said. The grammar's half of rung 3 (the machine's clauses)
came with it; what remains of rung 3 is the peers: `SEAL` on a PEER,
`SEAL_WITH`, and the fleet's `SEALED` link and enrolled keys.

*Amended 2026-12-17, later.* **Rung 3's machine half is built.** One
rule replaced the second address section 4 had proposed for each peer:
**a box's sealed address ends as its plain one does**, and the sealed
link is the plain one's twin, the same prefix (R298, R299). A Post at
192.168.10.20 is 10.66.10.20 on the sealed side, the court reads it off
the plain address, and nobody writes it twice. The server gives each box
it declares a sealing key (`SEAL` on a PEER, one key one box); any other
box names its server's key and plain address (`SEAL_WITH`, `SEAL_AT`).
PID 1 hands the kernel exactly the peers the expectation counts --
`expect.sealPeers`, one derivation for both -- each reached at its plain
address and speaking for its one sealed address, and reads every key back
before it says the link is sealed. A65, A66, R290-R300, 366/366, all
thirteen green on their first run. `qemu_seal`'s sealed address moved to
10.66.10.15/24 under the new rule, and its pin by that rule alone (the
boot matched it byte for byte). What remains of rung 3 is the fleet's
half: a `SEALED` link and each member's enrolled sealing key, held to the
machines' PEER and `SEAL_WITH` lines.

*Amended 2026-12-17, the fleet's half.* **Rung 3 is built.** Fleet v0.6:
`SEALED [links]` on the FLEET and `SEAL` on a MEMBER, the box's enrolled
sealing key, which is never its device KEY. `checkSeal` judges what no
single machine can: every member on a sealed link seals it as one network,
its sealed address ending as the plain address it has there -- its own,
or for a box that asks, the one its server's PEER gives the hardware the
fleet enrols; the link has a server, which seals with every member the
fleet enrols with a key and with no key nobody enrols; and each member
names the server's own enrolled key and its address. FA22, FR94-FR106,
128/128. A device that is not yet enrolled is not refused (FLT-1: a
member with no key is reported, never guessed at); the server simply does
not seal with it until its key is in the fleet and in the server's PEER.

*Amended 2026-12-17, rung 4.* **The carrier is built.** PID 1 makes a
network namespace by stepping into a new one and back, moves the sealed
link's plain interface into it, brings it up there, makes `seal0` there --
so the tunnel's own socket is born there and stays -- takes there the
address port of a link it serves, moves `seal0` home, and then keys it
(rung 2) and, on the link's server, takes the name port on `seal0`: names
are answered with sealed addresses, a lease stays plain (a box asks for
its address before it has a seal), and the resolver a lease names is the
server's sealed address. One server process holds both ports, because a
socket keeps the namespace it was made in. `qemu_seal` now runs two
witnesses as programs on the box: one asks the kernel for a way to an
address on the sealed link and has one; the other asks for the emulator's
plain gateway and has none -- the plain wire is out of every program's
sight. Pinned at 23 lines (a cache MISS for `CONFIG_NET_NS`, 508 s with
the wait). What the hidden wire cannot carry yet is refused by the court,
each a named seam: a GATEWAY, an EGRESS, a TIME_AUTHORITY or a
MIRROR_SERVER on a sealed link, and FORWARD or TIME_FROM on a machine that
seals (R301-R306, 372/372). The netlink client moves an interface between
namespaces (`moveLink`, `IFLA_NET_NS_FD`), and its Linux test moves `seal0`
and finds it gone from the first namespace and whole in the second.

*Amended 2026-12-17, rung 5.* **The scene is built and probed.** Two boxes
on one recorded wire, keys made at each run and enrolled into copies of the
files: the small box's own name answered with its sealed address by the
main box through the seal, a name nobody declared answered "no such name"
the same way, no route from a program to the main box's plain address; a
box with a key nobody enrolled gets its lease and no answer; and the
recording holds no DNS packet and neither name. Pinned at 85 lines
(`machines/sealed.expected`), matched again with new keys, and probed with
four mutants, each convicted on its line (`experiment/seal_probe.sh`). The
scene found that a main box on a sealed link halted after its verdict --
rung 4 had not recorded the service -- which is fixed. Rung 6, the Maqeen
sample, is the other desk's to run against this.
