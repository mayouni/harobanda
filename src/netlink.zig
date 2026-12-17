//! netlink.zig -- the two conversations with the kernel that a sealed link
//! needs (doc/SEALED.md, rung 1). harb brings a network up with ioctl calls
//! (netcfg.zig); a WireGuard interface cannot be made or keyed that way:
//!
//!   route netlink    RTM_NEWLINK of kind "wireguard" makes the interface,
//!                    RTM_DELLINK removes it
//!   generic netlink  the "wireguard" family: WG_CMD_SET_DEVICE gives the
//!                    interface its private key, its port and its peers,
//!                    WG_CMD_GET_DEVICE reads them back
//!
//! Every act here is read back before anyone says it was done (CON-1): the
//! test asks the kernel for the device after setting it, and holds the
//! public key the KERNEL derived from the private key to the one this
//! program derives. Messages are built in one fixed buffer, in the host's
//! byte order as netlink wants, attributes padded to four bytes and nests
//! marked as nests. No daemon, no library: a socket, a message, an answer.
//!
//! Linux-only where it touches a socket, by comptime gate; the message
//! building is judged on every host.

const std = @import("std");
const builtin = @import("builtin");
const linux = std.os.linux;

const is_linux = builtin.os.tag == .linux;
const native = builtin.cpu.arch.endian();

pub const Error = error{ NoSocket, SendFailed, RecvFailed, Refused, Malformed, NoFamily, TooLong };

// ---- the numbers, from the kernel's own headers (uapi/linux/netlink.h,
// rtnetlink.h, if_link.h, genetlink.h, wireguard.h of the pinned 6.12) ----

pub const F_REQUEST: u16 = 0x1;
pub const F_MULTI: u16 = 0x2;
pub const F_ACK: u16 = 0x4;
pub const F_EXCL: u16 = 0x200;
pub const F_CREATE: u16 = 0x400;
pub const F_DUMP: u16 = 0x300;

const MSG_ERROR: u16 = 2;
const MSG_DONE: u16 = 3;
const A_NESTED: u16 = 0x8000;
const A_TYPE_MASK: u16 = 0x3fff;

const RTM_NEWLINK: u16 = 16;
const RTM_DELLINK: u16 = 17;
const IFLA_IFNAME: u16 = 3;
const IFLA_LINKINFO: u16 = 18;
const IFLA_INFO_KIND: u16 = 1;
const IFLA_NET_NS_FD: u16 = 28;

const GENL_ID_CTRL: u16 = 0x10;
const CTRL_CMD_GETFAMILY: u8 = 3;
const CTRL_ATTR_FAMILY_ID: u16 = 1;
const CTRL_ATTR_FAMILY_NAME: u16 = 2;

pub const WG_GENL_NAME = "wireguard";
const WG_GENL_VERSION: u8 = 1;
const WG_CMD_GET_DEVICE: u8 = 0;
const WG_CMD_SET_DEVICE: u8 = 1;
const WGDEVICE_A_IFNAME: u16 = 2;
const WGDEVICE_A_PRIVATE_KEY: u16 = 3;
const WGDEVICE_A_PUBLIC_KEY: u16 = 4;
const WGDEVICE_A_FLAGS: u16 = 5;
const WGDEVICE_A_LISTEN_PORT: u16 = 6;
const WGDEVICE_A_PEERS: u16 = 8;
const WGDEVICE_F_REPLACE_PEERS: u32 = 1;
const WGPEER_A_PUBLIC_KEY: u16 = 1;
const WGPEER_A_FLAGS: u16 = 3;
const WGPEER_A_ENDPOINT: u16 = 4;
const WGPEER_A_ALLOWEDIPS: u16 = 9;
const WGPEER_F_REPLACE_ALLOWEDIPS: u32 = 2;
const WGALLOWEDIP_A_FAMILY: u16 = 1;
const WGALLOWEDIP_A_IPADDR: u16 = 2;
const WGALLOWEDIP_A_CIDR_MASK: u16 = 3;

pub const key_len = 32;
const AF_INET: u16 = 2;

/// how long one receive on a netlink socket may wait for the kernel
pub const recv_limit_s = 5;

// ---- a message, built in one buffer ----

pub const Msg = struct {
    buf: [4096]u8 align(4) = undefined,
    len: usize = 0,
    nests: [8]usize = undefined,
    depth: usize = 0,
    overflow: bool = false,

    /// the 16-byte header; its length is written by `finish`
    pub fn begin(m: *Msg, typ: u16, flags: u16, seq: u32) void {
        m.len = 0;
        m.depth = 0;
        m.overflow = false;
        m.int(u32, 0);
        m.int(u16, typ);
        m.int(u16, flags);
        m.int(u32, seq);
        m.int(u32, 0);
    }

    pub fn int(m: *Msg, comptime T: type, v: T) void {
        var b: [@sizeOf(T)]u8 = undefined;
        std.mem.writeInt(T, &b, v, native);
        m.bytes(&b);
    }

    pub fn bytes(m: *Msg, b: []const u8) void {
        if (m.overflow or m.len + b.len > m.buf.len) {
            m.overflow = true;
            return;
        }
        @memcpy(m.buf[m.len..][0..b.len], b);
        m.len += b.len;
    }

    fn pad(m: *Msg) void {
        while (m.len % 4 != 0 and !m.overflow) m.bytes(&.{0});
    }

    /// one attribute: its length (header included, padding not), its type,
    /// its bytes, padded to four
    pub fn attr(m: *Msg, typ: u16, payload: []const u8) void {
        if (payload.len > 0xffff - 4) {
            m.overflow = true;
            return;
        }
        m.int(u16, @intCast(4 + payload.len));
        m.int(u16, typ);
        m.bytes(payload);
        m.pad();
    }

    pub fn attrInt(m: *Msg, comptime T: type, typ: u16, v: T) void {
        var b: [@sizeOf(T)]u8 = undefined;
        std.mem.writeInt(T, &b, v, native);
        m.attr(typ, &b);
    }

    /// a string with its terminating zero, as the kernel's NLA_NUL_STRING wants
    pub fn attrStr(m: *Msg, typ: u16, s: []const u8) void {
        if (s.len > 0xffff - 5) {
            m.overflow = true;
            return;
        }
        m.int(u16, @intCast(4 + s.len + 1));
        m.int(u16, typ);
        m.bytes(s);
        m.bytes(&.{0});
        m.pad();
    }

    /// a nest: its length is written by `end`
    pub fn nest(m: *Msg, typ: u16) void {
        if (m.depth == m.nests.len) {
            m.overflow = true;
            return;
        }
        m.nests[m.depth] = m.len;
        m.depth += 1;
        m.int(u16, 0);
        m.int(u16, typ | A_NESTED);
    }

    pub fn end(m: *Msg) void {
        if (m.depth == 0) {
            m.overflow = true;
            return;
        }
        m.depth -= 1;
        // after an overflow the nest may begin where nothing was written:
        // unwind it and write nothing (found by the test of a message too
        // long, which wrote a length past the buffer's end)
        if (m.overflow) return;
        const at = m.nests[m.depth];
        const n = m.len - at;
        if (n > 0xffff) {
            m.overflow = true;
            return;
        }
        std.mem.writeInt(u16, m.buf[at..][0..2], @intCast(n), native);
    }

    pub fn finish(m: *Msg) Error![]const u8 {
        if (m.overflow or m.depth != 0) return error.TooLong;
        std.mem.writeInt(u32, m.buf[0..4], @intCast(m.len), native);
        return m.buf[0..m.len];
    }
};

// ---- attributes, read ----

pub const Attr = struct { typ: u16, data: []const u8 };

pub const Attrs = struct {
    rest: []const u8,

    pub fn next(it: *Attrs) Error!?Attr {
        if (it.rest.len == 0) return null;
        if (it.rest.len < 4) return error.Malformed;
        const len = std.mem.readInt(u16, it.rest[0..2], native);
        const typ = std.mem.readInt(u16, it.rest[2..4], native) & A_TYPE_MASK;
        if (len < 4 or len > it.rest.len) return error.Malformed;
        const a = Attr{ .typ = typ, .data = it.rest[4..len] };
        const step = std.mem.alignForward(usize, len, 4);
        it.rest = if (step >= it.rest.len) it.rest[it.rest.len..] else it.rest[step..];
        return a;
    }
};

fn readU16(d: []const u8) Error!u16 {
    if (d.len < 2) return error.Malformed;
    return std.mem.readInt(u16, d[0..2], native);
}

// ---- the requests, built (judged on every host) ----

/// RTM_NEWLINK: an interface of `kind` named `name`, made only if none has
/// the name (EXCL), acknowledged
pub fn newLink(m: *Msg, seq: u32, name: []const u8, kind: []const u8) Error![]const u8 {
    m.begin(RTM_NEWLINK, F_REQUEST | F_ACK | F_CREATE | F_EXCL, seq);
    m.bytes(&([_]u8{0} ** 16)); // struct ifinfomsg, every field 0
    m.attrStr(IFLA_IFNAME, name);
    m.nest(IFLA_LINKINFO);
    m.attrStr(IFLA_INFO_KIND, kind);
    m.end();
    return m.finish();
}

/// RTM_NEWLINK on an interface that exists: moves it into the network namespace `ns_fd`
/// names (doc/SEALED.md section 3: the plain wire into the carrier, seal0 out of it)
pub fn moveLink(m: *Msg, seq: u32, name: []const u8, ns_fd: i32) Error![]const u8 {
    m.begin(RTM_NEWLINK, F_REQUEST | F_ACK, seq);
    m.bytes(&([_]u8{0} ** 16));
    m.attrStr(IFLA_IFNAME, name);
    m.attrInt(u32, IFLA_NET_NS_FD, @bitCast(ns_fd));
    return m.finish();
}

/// this process's network namespace, as a descriptor another act can name
pub fn openNetns() ?i32 {
    if (!is_linux) return null;
    const rc = linux.open("/proc/self/ns/net", .{ .ACCMODE = .RDONLY, .CLOEXEC = true }, 0);
    if (linux.E.init(rc) != .SUCCESS) return null;
    return @intCast(rc);
}

/// enter the network namespace `fd` names; this process is single-threaded where it asks
pub fn enterNetns(fd: i32) bool {
    if (!is_linux) return false;
    return linux.E.init(linux.syscall2(.setns, @as(usize, @bitCast(@as(isize, fd))), linux.CLONE.NEWNET)) == .SUCCESS;
}

pub fn delLink(m: *Msg, seq: u32, name: []const u8) Error![]const u8 {
    m.begin(RTM_DELLINK, F_REQUEST | F_ACK, seq);
    m.bytes(&([_]u8{0} ** 16));
    m.attrStr(IFLA_IFNAME, name);
    return m.finish();
}

fn genlHeader(m: *Msg, cmd: u8, version: u8) void {
    m.bytes(&.{ cmd, version, 0, 0 });
}

/// the generic family's number, asked of the controller by name
pub fn getFamily(m: *Msg, seq: u32, name: []const u8) Error![]const u8 {
    m.begin(GENL_ID_CTRL, F_REQUEST | F_ACK, seq);
    genlHeader(m, CTRL_CMD_GETFAMILY, 1);
    m.attrStr(CTRL_ATTR_FAMILY_NAME, name);
    return m.finish();
}

/// one peer: its public key, where to send to, and the one address range it
/// may speak for
pub const Peer = struct {
    public_key: [key_len]u8,
    endpoint: [4]u8,
    port: u16,
    allowed: [4]u8,
    cidr: u8,
};

/// WG_CMD_SET_DEVICE: the device's private key and port, and its peers,
/// replacing any it had
pub fn setDevice(m: *Msg, family: u16, seq: u32, ifname: []const u8, private_key: [key_len]u8, port: u16, peers: []const Peer) Error![]const u8 {
    m.begin(family, F_REQUEST | F_ACK, seq);
    genlHeader(m, WG_CMD_SET_DEVICE, WG_GENL_VERSION);
    m.attrStr(WGDEVICE_A_IFNAME, ifname);
    m.attr(WGDEVICE_A_PRIVATE_KEY, &private_key);
    m.attrInt(u32, WGDEVICE_A_FLAGS, WGDEVICE_F_REPLACE_PEERS);
    m.attrInt(u16, WGDEVICE_A_LISTEN_PORT, port);
    m.nest(WGDEVICE_A_PEERS);
    for (peers, 0..) |p, i| {
        m.nest(@intCast(i));
        m.attr(WGPEER_A_PUBLIC_KEY, &p.public_key);
        m.attrInt(u32, WGPEER_A_FLAGS, WGPEER_F_REPLACE_ALLOWEDIPS);
        // struct sockaddr_in: family (host order), port (network order), address, eight zeros
        var sa = [_]u8{0} ** 16;
        std.mem.writeInt(u16, sa[0..2], AF_INET, native);
        std.mem.writeInt(u16, sa[2..4], p.port, .big);
        @memcpy(sa[4..8], &p.endpoint);
        m.attr(WGPEER_A_ENDPOINT, &sa);
        m.nest(WGPEER_A_ALLOWEDIPS);
        m.nest(0);
        m.attrInt(u16, WGALLOWEDIP_A_FAMILY, AF_INET);
        m.attr(WGALLOWEDIP_A_IPADDR, &p.allowed);
        m.attr(WGALLOWEDIP_A_CIDR_MASK, &.{p.cidr});
        m.end();
        m.end();
        m.end();
    }
    m.end();
    return m.finish();
}

pub fn getDevice(m: *Msg, family: u16, seq: u32, ifname: []const u8) Error![]const u8 {
    m.begin(family, F_REQUEST | F_ACK | F_DUMP, seq);
    genlHeader(m, WG_CMD_GET_DEVICE, WG_GENL_VERSION);
    m.attrStr(WGDEVICE_A_IFNAME, ifname);
    return m.finish();
}

/// what the kernel says a WireGuard device holds
pub const Device = struct {
    public_key: ?[key_len]u8 = null,
    port: u16 = 0,
    peers: usize = 0,
    peer_keys: [16][key_len]u8 = undefined,
};

/// read a WG_CMD_GET_DEVICE answer's attributes (after its 4-byte genl header)
pub fn readDevice(attrs: []const u8, d: *Device) Error!void {
    var it = Attrs{ .rest = attrs };
    while (try it.next()) |a| switch (a.typ) {
        WGDEVICE_A_PUBLIC_KEY => {
            if (a.data.len != key_len) return error.Malformed;
            d.public_key = a.data[0..key_len].*;
        },
        WGDEVICE_A_LISTEN_PORT => d.port = try readU16(a.data),
        WGDEVICE_A_PEERS => {
            var ps = Attrs{ .rest = a.data };
            while (try ps.next()) |p| {
                var fs = Attrs{ .rest = p.data };
                while (try fs.next()) |f| if (f.typ == WGPEER_A_PUBLIC_KEY) {
                    if (f.data.len != key_len) return error.Malformed;
                    if (d.peers == d.peer_keys.len) return error.TooLong;
                    d.peer_keys[d.peers] = f.data[0..key_len].*;
                    d.peers += 1;
                };
            }
        },
        else => {},
    };
}

// ---- the socket (Linux) ----

pub const Socket = struct {
    fd: i32,
    seq: u32 = 1,
    rx: [8192]u8 align(4) = undefined,

    pub fn open(protocol: u32) Error!Socket {
        if (!is_linux) return error.NoSocket;
        const rc = linux.socket(linux.AF.NETLINK, linux.SOCK.RAW | linux.SOCK.CLOEXEC, protocol);
        if (linux.E.init(rc) != .SUCCESS) return error.NoSocket;
        const fd: i32 = @intCast(rc);
        // PID 1 asks this socket at boot: a kernel that never answers must cost five
        // seconds and a line, never the machine (a wait for an answer that does not come
        // is a hang of PID 1). A receive that times out is RecvFailed.
        const tv = linux.timeval{ .sec = recv_limit_s, .usec = 0 };
        if (linux.E.init(linux.setsockopt(fd, linux.SOL.SOCKET, linux.SO.RCVTIMEO, std.mem.asBytes(&tv), @sizeOf(linux.timeval))) != .SUCCESS) {
            _ = linux.close(fd);
            return error.NoSocket;
        }
        return .{ .fd = fd };
    }

    pub fn close(s: *Socket) void {
        if (is_linux) _ = linux.close(s.fd);
    }

    /// the negative errno of the kernel's last refusal, for a reader to say
    pub var last_errno: i32 = 0;

    /// send one request and read until its acknowledgement, keeping a copy
    /// of the first data message's payload (after the netlink header) in
    /// `got`, which is a slice of `rx`
    pub fn request(s: *Socket, msg: []const u8, got: *?[]const u8) Error!void {
        got.* = null;
        var to = linux.sockaddr.nl{ .pid = 0, .groups = 0 };
        const sent = linux.sendto(s.fd, msg.ptr, msg.len, 0, @ptrCast(&to), @sizeOf(linux.sockaddr.nl));
        if (linux.E.init(sent) != .SUCCESS or sent != msg.len) return error.SendFailed;
        const seq = std.mem.readInt(u32, msg[8..12], native);
        var kept: usize = 0;
        while (true) {
            const n = linux.recvfrom(s.fd, s.rx[kept..].ptr, s.rx.len - kept, 0, null, null);
            if (linux.E.init(n) != .SUCCESS) return error.RecvFailed;
            var off: usize = kept;
            const stop = kept + n;
            while (off + 16 <= stop) {
                const hdr = s.rx[off..][0..16];
                const len = std.mem.readInt(u32, hdr[0..4], native);
                const typ = std.mem.readInt(u16, hdr[4..6], native);
                const hseq = std.mem.readInt(u32, hdr[8..12], native);
                if (len < 16 or off + len > stop) return error.Malformed;
                const body = s.rx[off + 16 .. off + len];
                if (hseq == seq) switch (typ) {
                    MSG_ERROR => {
                        if (body.len < 4) return error.Malformed;
                        const code = std.mem.readInt(i32, body[0..4], native);
                        if (code == 0) return; // the acknowledgement
                        last_errno = code;
                        return error.Refused;
                    },
                    // the end of a dump: the kernel sends no acknowledgement after it (it answers
                    // a dump request with its parts and DONE), so DONE ends the request. Found by
                    // the Linux test, which waited for an acknowledgement for an hour and a half.
                    MSG_DONE => return,
                    else => if (got.* == null) {
                        got.* = body;
                        // keep this message: read the rest after it
                        kept = off + std.mem.alignForward(usize, len, 4);
                    },
                };
                off += std.mem.alignForward(usize, len, 4);
            }
            if (kept > s.rx.len - 1024) return error.TooLong;
        }
    }

    pub fn next(s: *Socket) u32 {
        s.seq +%= 1;
        return s.seq;
    }
};

/// the generic family's number for `name`, or NoFamily: a kernel without
/// WireGuard has no family of that name
pub fn familyOf(s: *Socket, name: []const u8) Error!u16 {
    var m = Msg{};
    var got: ?[]const u8 = null;
    s.request(try getFamily(&m, s.next(), name), &got) catch |e| switch (e) {
        error.Refused => return error.NoFamily,
        else => return e,
    };
    const body = got orelse return error.NoFamily;
    if (body.len < 4) return error.Malformed;
    var it = Attrs{ .rest = body[4..] };
    while (try it.next()) |a| if (a.typ == CTRL_ATTR_FAMILY_ID) return readU16(a.data);
    return error.NoFamily;
}

// ---- judged beside the code ----

const testing = std.testing;

test "a move names the interface and the namespace's descriptor (SEALED-1, rung 4)" {
    var m = Msg{};
    const msg = try moveLink(&m, 9, "eth0", 7);
    try testing.expectEqual(RTM_NEWLINK, std.mem.readInt(u16, msg[4..6], native));
    // no CREATE: the interface exists, and is moved, not made
    try testing.expectEqual(F_REQUEST | F_ACK, std.mem.readInt(u16, msg[6..8], native));
    var it = Attrs{ .rest = msg[32..] };
    try testing.expectEqualStrings("eth0\x00", (try it.next()).?.data);
    const ns = (try it.next()).?;
    try testing.expectEqual(IFLA_NET_NS_FD, ns.typ);
    try testing.expectEqual(@as(u32, 7), std.mem.readInt(u32, ns.data[0..4], native));
}

test "a request is built as the kernel reads it: lengths, padding and nests (SEALED-1)" {
    var m = Msg{};
    const msg = try newLink(&m, 7, "seal0", "wireguard");
    // header: total length, RTM_NEWLINK, flags, sequence
    try testing.expectEqual(@as(u32, @intCast(msg.len)), std.mem.readInt(u32, msg[0..4], native));
    try testing.expectEqual(RTM_NEWLINK, std.mem.readInt(u16, msg[4..6], native));
    try testing.expectEqual(F_REQUEST | F_ACK | F_CREATE | F_EXCL, std.mem.readInt(u16, msg[6..8], native));
    try testing.expectEqual(@as(u32, 7), std.mem.readInt(u32, msg[8..12], native));
    try testing.expectEqual(@as(usize, 0), msg.len % 4);
    // after the header (16) and the ifinfomsg (16): the name with its zero, padded
    var it = Attrs{ .rest = msg[32..] };
    const name = (try it.next()).?;
    try testing.expectEqual(IFLA_IFNAME, name.typ);
    try testing.expectEqualStrings("seal0\x00", name.data);
    const info = (try it.next()).?;
    try testing.expectEqual(IFLA_LINKINFO, info.typ);
    // the nest is marked as one on the wire, and its length covers its inside
    try testing.expect(std.mem.readInt(u16, msg[32 + 12 + 2 ..][0..2], native) & A_NESTED != 0);
    var inner = Attrs{ .rest = info.data };
    const kind = (try inner.next()).?;
    try testing.expectEqual(IFLA_INFO_KIND, kind.typ);
    try testing.expectEqualStrings("wireguard\x00", kind.data);
    try testing.expectEqual(@as(?Attr, null), try it.next());
}

test "a device's peers are written as nests the reader finds again, and a message too long is refused, never cut (SEALED-1)" {
    var m = Msg{};
    const peer = Peer{ .public_key = [_]u8{0xab} ** key_len, .endpoint = .{ 10, 0, 0, 2 }, .port = 51820, .allowed = .{ 10, 66, 0, 2 }, .cidr = 32 };
    const msg = try setDevice(&m, 0x1a, 3, "seal0", [_]u8{1} ** key_len, 51820, &.{ peer, peer });
    // read it back the way readDevice reads the kernel's answer: two peers, keys intact
    var it = Attrs{ .rest = msg[20..] };
    var peers_attr: ?Attr = null;
    var port: u16 = 0;
    while (try it.next()) |a| switch (a.typ) {
        WGDEVICE_A_PEERS => peers_attr = a,
        WGDEVICE_A_LISTEN_PORT => port = try readU16(a.data),
        else => {},
    };
    try testing.expectEqual(@as(u16, 51820), port);
    var d = Device{};
    var whole = Msg{};
    whole.len = 0;
    whole.attr(WGDEVICE_A_PEERS, peers_attr.?.data);
    try readDevice(whole.buf[0..whole.len], &d);
    try testing.expectEqual(@as(usize, 2), d.peers);
    try testing.expectEqualSlices(u8, &peer.public_key, &d.peer_keys[1]);
    // the endpoint's port is in network order inside the address
    try testing.expect(std.mem.indexOf(u8, msg, &[_]u8{ 0xca, 0x6c, 10, 0, 0, 2 }) != null);
    // too many peers for one buffer: refused as a whole, never sent cut
    var big: [200]Peer = undefined;
    for (&big) |*b| b.* = peer;
    try testing.expectError(error.TooLong, setDevice(&m, 0x1a, 4, "seal0", [_]u8{1} ** key_len, 51820, &big));
}

/// the child's side of the Linux test: in a network namespace of its own,
/// make a WireGuard interface, key it, read it back, and remove it. The exit
/// code says which step failed; 4 is a kernel without WireGuard.
fn childSealsAndReadsBack() u8 {
    if (linux.E.init(linux.unshare(linux.CLONE.NEWNET)) != .SUCCESS) return 10;
    var route = Socket.open(linux.NETLINK.ROUTE) catch return 11;
    defer route.close();
    var m = Msg{};
    var got: ?[]const u8 = null;
    route.request(newLink(&m, route.next(), "hbseal0", "wireguard") catch return 12, &got) catch return 4;
    var gen = Socket.open(linux.NETLINK.GENERIC) catch return 13;
    defer gen.close();
    const family = familyOf(&gen, WG_GENL_NAME) catch return 4;
    const private_key = [_]u8{0x41} ** key_len;
    const peer = Peer{ .public_key = [_]u8{0x55} ** key_len, .endpoint = .{ 10, 0, 0, 2 }, .port = 51820, .allowed = .{ 10, 66, 0, 2 }, .cidr = 32 };
    gen.request(setDevice(&m, family, gen.next(), "hbseal0", private_key, 51821, &.{peer}) catch return 14, &got) catch return 15;
    gen.request(getDevice(&m, family, gen.next(), "hbseal0") catch return 16, &got) catch return 17;
    const body = got orelse return 18;
    if (body.len < 4) return 19;
    var d = Device{};
    readDevice(body[4..], &d) catch return 20;
    // the kernel derives the public key from the private one; so do we
    const want = std.crypto.dh.X25519.recoverPublicKey(private_key) catch return 21;
    const have = d.public_key orelse return 22;
    if (!std.mem.eql(u8, &want, &have)) return 23;
    if (d.port != 51821) return 24;
    if (d.peers != 1 or !std.mem.eql(u8, &d.peer_keys[0], &peer.public_key)) return 25;
    // moved into a second namespace: gone from the first, and there in the second
    const first = openNetns() orelse return 30;
    if (linux.E.init(linux.unshare(linux.CLONE.NEWNET)) != .SUCCESS) return 31;
    const second = openNetns() orelse return 32;
    if (!enterNetns(first)) return 33;
    route.request(moveLink(&m, route.next(), "hbseal0", second) catch return 34, &got) catch return 35;
    // the first namespace no longer holds it: removing it there is refused
    if (route.request(delLink(&m, route.next(), "hbseal0") catch return 36, &got)) {
        return 37;
    } else |_| {}
    if (!enterNetns(second)) return 38;
    var route2 = Socket.open(linux.NETLINK.ROUTE) catch return 39;
    defer route2.close();
    var gen2 = Socket.open(linux.NETLINK.GENERIC) catch return 40;
    defer gen2.close();
    const family2 = familyOf(&gen2, WG_GENL_NAME) catch return 41;
    gen2.request(getDevice(&m, family2, gen2.next(), "hbseal0") catch return 42, &got) catch return 43;
    const body2 = got orelse return 44;
    var d2 = Device{};
    readDevice(body2[4..], &d2) catch return 45;
    if (!std.mem.eql(u8, &(d2.public_key orelse return 46), &want)) return 47;
    route2.request(delLink(&m, route2.next(), "hbseal0") catch return 26, &got) catch return 27;
    return 0;
}

test "a WireGuard interface is made, keyed and read back from the kernel, in a namespace of its own, and moved to another (SEALED-1)" {
    if (!is_linux) return error.SkipZigTest;
    const pid = try std.posix.fork();
    if (pid == 0) linux.exit(childSealsAndReadsBack());
    var status: u32 = 0;
    _ = linux.wait4(pid, &status, 0, null);
    if (status & 0x7f != 0) return error.ChildKilled;
    const answer: u8 = @intCast((status >> 8) & 0xff);
    if (answer == 4) return error.SkipZigTest;
    try testing.expectEqual(@as(u8, 0), answer);
}
