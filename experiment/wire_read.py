"""wire_read.py -- what a recording of the wire holds (SEALED-1, rung 5).

Reads one pcap file (QEMU's filter-dump: Ethernet frames, the classic libpcap format) and the
names that must not appear on the wire, and says, in lines a scene can pin:

    wire: no DNS packet crossed it            or   wire: N DNS packet(s) crossed it
    wire: the sealed tunnel carried packets   or   wire: the sealed tunnel carried nothing
    wire: <name> is nowhere on it, neither as DNS writes it nor as text
                                              or   wire: <name> is on it, readable

A name is looked for as DNS writes it (a length byte before each label) and as plain text. The
counts that vary from run to run (frames, sizes) are printed on one line the scene does not pin.
Exit 0 when it read the file; the scene judges the lines.

    python3 -I experiment/wire_read.py <file.pcap> <name> [<name> ...]
"""
import struct
import sys

SEAL_PORT = 51820


def frames(path):
    data = open(path, 'rb').read()
    if len(data) < 24:
        return []
    magic = struct.unpack('<I', data[:4])[0]
    endian = '<' if magic in (0xa1b2c3d4, 0xa1b23c4d) else '>'
    out, off = [], 24
    while off + 16 <= len(data):
        _, _, incl, _ = struct.unpack(endian + 'IIII', data[off:off + 16])
        off += 16
        out.append(data[off:off + incl])
        off += incl
    return out


def udp_ports(fr):
    # Ethernet II, IPv4 only (the wire of this floor carries nothing else between the boxes)
    if len(fr) < 14 + 20 or fr[12:14] != b'\x08\x00':
        return None
    ihl = (fr[14] & 0x0f) * 4
    if fr[14 + 9] != 17 or len(fr) < 14 + ihl + 8:
        return None
    return struct.unpack('>HH', fr[14 + ihl:14 + ihl + 4])


def dns_form(name):
    out = b''
    for label in name.split('.'):
        out += bytes([len(label)]) + label.encode()
    return out


def main():
    if len(sys.argv) < 3:
        print('usage: wire_read.py <file.pcap> <name> [<name> ...]')
        return 2
    fs = frames(sys.argv[1])
    dns = sealed = dhcp = other = 0
    for fr in fs:
        p = udp_ports(fr)
        if p is None:
            other += 1
        elif 53 in p:
            dns += 1
        elif SEAL_PORT in p:
            sealed += 1
        elif 67 in p or 68 in p:
            dhcp += 1
        else:
            other += 1
    print('wire (this run, not pinned): %d frames: %d dhcp, %d dns, %d sealed, %d other' % (len(fs), dhcp, dns, sealed, other))
    print('wire: no DNS packet crossed it' if dns == 0 else 'wire: %d DNS packet(s) crossed it' % dns)
    print('wire: the sealed tunnel carried packets' if sealed > 0 else 'wire: the sealed tunnel carried nothing')
    blob = b''.join(fs)
    for name in sys.argv[2:]:
        seen = dns_form(name) in blob or name.encode() in blob
        print('wire: %s is on it, readable' % name if seen else 'wire: %s is nowhere on it, neither as DNS writes it nor as text' % name)
    return 0


if __name__ == '__main__':
    sys.exit(main())
