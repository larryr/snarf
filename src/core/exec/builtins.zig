//! The B2 builtin command table (`exectab`, acme/exec.c:59-130), v1 subset
//! (R-P9-7). namespace module (S-07 P-1): a `lowercase.zig` holding the comptime
//! dispatch table, not a struct-file. Ported from larryr/plan9port@337c6ac; cite
//! as `exec.c:NN`.
//!
//! The C's 28-entry table reduces to: Cut, Del, Delcol, Delete, Dump, Get,
//! Load, Look, New, Newcol, Paste, Put, Putall, Redo, Snarf, Undo (exec.c:98-130,
//! alphabetical; Dump/Load/Put/Putall since phase 17), plus the port's own
//! Reconnect, Help (#88), Markdown (ADR-0008), and the Edit language, plus
//! Exit, Kill and Sort (#13, `cmd_session.zig`) and Zerox (#13,
//! `cmd_window.zig`, over `File.texts`). Deferred per R-P9-7: the external
//! `run` path (unknown word ⇒ silent no-op). The command functions live in
//! the sibling `cmd_*.zig` files.
//!
//! The `mark` column mirrors exec.c exactly: only Cut/Paste mark here (Send is
//! deferred); Snarf does NOT mark (no edit); Undo/Redo manage seq themselves;
//! Del/Look/New/Newcol/Delcol/Help never mark.
//!
//! `lookup` (exec.zig:111-119) is the C's LINEAR scan (exec.c:141-145), so table
//! order is presentation only — it is kept alphabetical to match exec.c, not
//! because any search depends on it (verified for R-P12b, §3a "verify").
//!
//! Imports: `std` + sibling core files only (S-07 §6 — never dev/shim).
const std = @import("std");
const Editor = @import("../Editor.zig");
const Text = @import("../text/Text.zig");
const cmd_edit = @import("cmd_edit.zig");
const cmd_dump = @import("cmd_dump.zig");
const cmd_get = @import("cmd_get.zig");
const cmd_help = @import("cmd_help.zig");
const cmd_look = @import("cmd_look.zig");
const cmd_markdown = @import("cmd_markdown.zig");
const cmd_origin = @import("cmd_origin.zig");
const cmd_put = @import("cmd_put.zig");
const cmd_window = @import("cmd_window.zig");
const cmd_session = @import("cmd_session.zig");
const edit = @import("../edit/edit.zig");

/// One `exectab` row (exec.c:59-67). `fn_` is the C's `void (*fn)(Text*, Text*,
/// Text*, int, int, Rune*, int)` reshaped to the port's call convention: `ed` is
/// the explicit Editor context (P-3, no globals), `et` is the Text where B2
/// happened, `t` is `ed.seltext` (execute's default target), `argt` is the 2-1
/// chord argument source, and `arg` is the UTF-8 remainder of the executed text
/// after the command word (the C's `(Rune*, int)`).
pub const Entry = struct {
    name: []const u8,
    fn_: *const fn (
        ed: *Editor,
        et: *Text,
        t: ?*Text,
        argt: ?*Text,
        flag1: bool,
        flag2: bool,
        arg: []const u8,
    ) Text.Error!void,
    mark: bool,
    flag1: bool,
    flag2: bool,
};

/// `exectab` (exec.c:98-130), v1 subset in the C's alphabetical order. The `XXX`
/// enum value is 2 (dat.h:488-493 `enum{FALSE,TRUE,XXX}`) — TRUTHY where it
/// reaches a flag test. Genuinely-unused XXX flags are ported as `false` with a
/// `// XXX` comment; the ONE truthy-XXX-that-matters (Paste.flag2 ⇒ `tobody`) is
/// `true` with the dat.h cite.
pub const exectab = [_]Entry{
    .{ .name = "Cut", .fn_ = cmd_edit.cut, .mark = true, .flag1 = true, .flag2 = true }, // exec.c:101
    .{ .name = "Del", .fn_ = cmd_window.del, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:102 (flag2 XXX unused)
    .{ .name = "Delcol", .fn_ = cmd_window.delcol, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:103 (flag1/flag2 XXX unused)
    .{ .name = "Delete", .fn_ = cmd_window.del, .mark = false, .flag1 = true, .flag2 = false }, // exec.c:104 (flag2 XXX unused; free twin of Del)
    // exec.c:105 — Dump and Load share `dump`, `isdump = flag1` (phase 17).
    .{ .name = "Dump", .fn_ = cmd_dump.dump, .mark = false, .flag1 = true, .flag2 = false }, // exec.c:105 (flag2 XXX unused)
    // exec.c:106 — Edit manages its own transaction (seq++ in the builtin,
    // File.mark lazily in the first Elog.apply), so mark=FALSE (R-P10-8).
    .{ .name = "Edit", .fn_ = edit.builtin, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:106
    .{ .name = "Exit", .fn_ = cmd_session.exit, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:107 (flag1/flag2 XXX unused)
    // exec.c:109 — Get reads a file or directory into the window's body (the
    // file arm since phase 17). flag1 is the C's TRUE ("require a window"),
    // flag2 its unused XXX.
    .{ .name = "Get", .fn_ = cmd_get.get, .mark = false, .flag1 = true, .flag2 = false }, // exec.c:109
    // Help is the #88 row, kept next to Get.
    .{ .name = "Help", .fn_ = cmd_help.help, .mark = false, .flag1 = false, .flag2 = false },
    .{ .name = "Kill", .fn_ = cmd_session.kill, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:113 (flag1/flag2 XXX unused)
    .{ .name = "Load", .fn_ = cmd_dump.dump, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:114 (isdump=FALSE; flag2 XXX unused)
    // exec.c:116 — Look searches the executing window's body (R-EDIT-07); both
    // flags are XXX-unused (exec.c:1080-1081 `USED(_0); USED(_1);`).
    .{ .name = "Look", .fn_ = cmd_look.look, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:116
    // ADR-0008. Snarf-only. Does not mark or edit the source window.
    .{ .name = "Markdown", .fn_ = cmd_markdown.markdownCmd, .mark = false, .flag1 = false, .flag2 = false },
    .{ .name = "New", .fn_ = cmd_window.new, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:117 (flag1/flag2 XXX unused)
    .{ .name = "Newcol", .fn_ = cmd_window.newcol, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:118 (flag1/flag2 XXX unused)
    // exec.c:119 — flag2 is the C's XXX==2, TRUTHY (dat.h:488-493): tobody=TRUE is
    // LOAD-BEARING (a tag Paste lands in the body), so it is ported as `true`.
    .{ .name = "Paste", .fn_ = cmd_edit.paste, .mark = true, .flag1 = true, .flag2 = true }, // exec.c:119
    .{ .name = "Put", .fn_ = cmd_put.put, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:120 (flag1/flag2 XXX unused)
    .{ .name = "Putall", .fn_ = cmd_put.putall, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:121 (flag1/flag2 XXX unused)
    // Snarf-only (R-P12-7): re-dial `/n/origin`. Not in exec.c — acme has no
    // droppable mount. Marks nothing and edits nothing; both flags unused.
    .{ .name = "Reconnect", .fn_ = cmd_origin.reconnect, .mark = false, .flag1 = false, .flag2 = false },
    .{ .name = "Redo", .fn_ = cmd_edit.undo, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:122 (isundo=FALSE; flag2 XXX unused)
    .{ .name = "Snarf", .fn_ = cmd_edit.cut, .mark = false, .flag1 = true, .flag2 = false }, // exec.c:124 (docut=FALSE)
    .{ .name = "Sort", .fn_ = cmd_session.sort, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:125 (flag1/flag2 XXX unused)
    .{ .name = "Undo", .fn_ = cmd_edit.undo, .mark = false, .flag1 = true, .flag2 = false }, // exec.c:127 (isundo=TRUE; flag2 XXX unused)
    .{ .name = "Zerox", .fn_ = cmd_window.zerox, .mark = false, .flag1 = false, .flag2 = false }, // exec.c:128 (flag1/flag2 XXX unused)
};

test "builtins: table shape and flags match exec.c" {
    const testing = std.testing;
    // Grew by four rows (#13): Exit (exec.c:107), Kill (:113), Sort (:125),
    // Zerox (:128).
    // Phase 17 added four: Dump (exec.c:105), Load (:114), Put (:120)
    // and Putall (:121), each in its exec.c alphabetical slot. Earlier growth:
    // Get (R-P13b-5), Look (R-P12b-1), Reconnect (R-P12-7), Edit (R-P10-8).
    // #13 added Exit, Kill, Sort, Zerox. Help (#88) and Markdown (ADR-0008)
    // stay in alphabetical order.
    try testing.expectEqual(@as(usize, 24), exectab.len);
    const names = [_][]const u8{ "Cut", "Del", "Delcol", "Delete", "Dump", "Edit", "Exit", "Get", "Help", "Kill", "Load", "Look", "Markdown", "New", "Newcol", "Paste", "Put", "Putall", "Reconnect", "Redo", "Snarf", "Sort", "Undo", "Zerox" };
    for (names, 0..) |n, i| try testing.expectEqualStrings(n, exectab[i].name);
    const E = struct {
        fn at(name: []const u8) *const Entry {
            for (&exectab) |*e| if (std.mem.eql(u8, e.name, name)) return e;
            unreachable;
        }
    };
    const at = E.at;
    // Cut marks + snarfs + cuts; Snarf marks NOT, snarfs, does not cut.
    try testing.expect(at("Cut").mark and at("Cut").flag1 and at("Cut").flag2);
    try testing.expect(!at("Snarf").mark and at("Snarf").flag1 and !at("Snarf").flag2);
    // Paste's flag2 (tobody) is the truthy XXX.
    try testing.expect(at("Paste").mark and at("Paste").flag1 and at("Paste").flag2);
    // Undo/Redo differ only in flag1 (isundo).
    try testing.expect(at("Undo").flag1 and !at("Redo").flag1);
    // Delete = Del with flag1 (skip-clean twin).
    try testing.expect(at("Delete").flag1 and !at("Del").flag1);
    // Dump/Load share `dump` and differ only in flag1 (isdump); neither marks.
    try testing.expectEqual(at("Dump").fn_, at("Load").fn_);
    try testing.expect(!at("Dump").mark and at("Dump").flag1 and !at("Load").mark and !at("Load").flag1);
    // Edit manages its own seq, so it never marks (R-P10-8).
    try testing.expect(!at("Edit").mark);
    // Get requires a window (flag1 TRUE, exec.c:109) and never marks.
    try testing.expect(!at("Get").mark and at("Get").flag1 and !at("Get").flag2);
    // Look never marks and never edits; both flags are unused (exec.c:116).
    try testing.expect(!at("Look").mark and !at("Look").flag1 and !at("Look").flag2);
    // Put/Putall never mark (exec.c:120-121).
    try testing.expect(!at("Put").mark and !at("Putall").mark);
    // Reconnect touches the session, never a buffer: it marks nothing.
    try testing.expect(!at("Reconnect").mark and !at("Reconnect").flag1 and !at("Reconnect").flag2);
    // Markdown opens a preview and does not mark the source.
    try testing.expect(!at("Markdown").mark);
    try testing.expect(!at("Help").mark);
    // #13: Exit/Kill/Sort are FALSE-marked with XXX flags (exec.c:107/113/125).
    inline for (.{ "Exit", "Kill", "Sort" }) |n| try testing.expect(!at(n).mark and !at(n).flag1 and !at(n).flag2);
}

test "builtins: Look is named in the table and resolves to cmd_look.look (T6)" {
    const testing = std.testing;
    var found = false;
    for (&exectab) |*e| {
        if (std.mem.eql(u8, e.name, "Look")) {
            found = true;
            try testing.expectEqual(&cmd_look.look, e.fn_);
        }
    }
    try testing.expect(found);
}
