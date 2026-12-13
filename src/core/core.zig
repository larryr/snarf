//! Browser-free editor core. Imports: `draw`, `ninep` (client|mount|msg), `std`
//! (S-07 §6). MUST NOT import `dev` or `shim` — the module graph in build.zig
//! withholds them, so a violating import is a compile error (R-CON-02).
const std = @import("std");

pub const Editor = @import("Editor.zig");
/// The mouse gesture machine (`mousethread`, acme.c:576-672) — carved out of
/// `Editor.zig` in phase 12e; `Editor` forwards `handleMouse`/`hitTest` to it.
pub const Gesture = @import("Gesture.zig");
/// `textselect` + its chord loop (text.c:1001-1384), the half of the gesture
/// machine that runs against one Text. Entered only via `Gesture.handleMouse`.
pub const textselect = @import("textselect.zig");
/// The snarf buffer's single-Text `cut`/`paste` cores (exec.c:947-1073).
pub const snarf = @import("snarf.zig");
/// `acmeputsnarf`/`acmegetsnarf` (acme.c:1088-1138): the snarf buffer synced
/// with `/dev/snarf`, the host clipboard on native (#12).
pub const clipboard = @import("clipboard.zig");
pub const Buffer = @import("Buffer.zig");
pub const File = @import("File.zig");
pub const Text = @import("text/Text.zig");
pub const Window = @import("Window.zig");
/// Window tag composition (`parsetag`/`winsettag1`/`winsettag`, wind.c:437-593)
/// — carved out of `Window.zig` in phase 16a; `Window` forwards to it.
pub const wintag = @import("wintag.zig");
pub const Palette = @import("Palette.zig");
pub const Chrome = @import("Chrome.zig");
pub const Column = @import("Column.zig");
pub const Row = @import("Row.zig");
pub const boot = @import("boot.zig");
/// Ending a session: Editor then window tree, freed for real (#58; #13 Exit).
pub const shutdown = @import("shutdown.zig");
pub const look = @import("look.zig");
pub const warp = @import("warp.zig");
/// Pointer image — acme's `setcursor`, a write to `/dev/cursor` (R-GFX-08).
pub const cursor = @import("cursor.zig");
/// Return-after-Del warp — acme `savemouse`/`restoremouse`/`clearmouse`
/// (util.c:383-408, cols.c:150/178), issue #9, R-EDIT-25.
pub const restoremouse = @import("restoremouse.zig");
test {
    _ = @import("restoremouse_test.zig"); // #9 acceptance (SnarfDev2)
    _ = @import("warp_focus_test.zig"); // #45 acceptance (SnarfDev2)
}
test {
    _ = @import("restoremouse_paths_test.zig"); // #9 review: clear paths (SnarfDev1)
}
test {
    _ = @import("restoremouse_layout_test.zig"); // #53 layout clears + #45 button guard (SnarfDev1)
}
test {
    _ = @import("clipboard_core_test.zig"); // #12 core sync (SnarfDev2)
}
/// Directory windows — `textload`'s QTDIR arm and `textcolumnate`
/// (text.c:121-275), phase 13b, R-EDIT-03.
pub const dirwin = @import("dirwin.zig");
/// One in-flight window load — the asynchronous `textload` (text.c:192-317).
pub const Load = @import("Load.zig");
/// The `:addr` tail of a load (look.c:874-897) — pure-moved out of `Load.zig`
/// in phase 17.
pub const loadaddr = @import("loadaddr.zig");
/// `Get`'s line+rune dot/origin bookkeeping (exec.c:623-665) — phase 17.
pub const getaddr = @import("getaddr.zig");
/// One in-flight Put — the asynchronous `putfile` (exec.c:697-836), phase 17.
pub const Put = @import("Put.zig");
/// `$home` + the in-flight Dump/Load (rows.c:465-844) — phase 17.
pub const Session = @import("Session.zig");
/// `rowdump`/`rowdump1` (rows.c:317-512) — phase 17.
pub const RowDump = @import("RowDump.zig");
/// `rowload` (rows.c:559-844) — phase 17.
pub const RowLoad = @import("RowLoad.zig");
/// The dump file's line codecs, shared by RowDump/RowLoad — phase 17.
pub const dumpfmt = @import("dumpfmt.zig");
/// TEST FIXTURE: a writable in-memory 9P tree (phase 17) — test-only.
pub const MemTree = @import("MemTree.zig");
/// `openfile` (look.c:810-905) + `readfile` (acme.c:285-300) — phase 13b.
pub const openfile = @import("openfile.zig");
/// `expandfile` (look.c:592-729) + the asynchronous existence check (R-P13b-2).
pub const expand = @import("expand.zig");
/// The parked half of the B3 look (R-P13b-2) — `expandfile`'s asynchronous
/// existence check, its own file since phase 16a.
pub const pendinglook = @import("pendinglook.zig");
/// Window placement (`makenewwindow`, util.c:449-495) + the shared window mint
/// helper — phase 12b, R-EDIT-23.
pub const place = @import("place.zig");
/// The `+Errors` window and the warning flush (util.c:79-258) — phase 12b,
/// R-EDIT-21. Named for the C's concept, not for `ninep.errors`.
pub const errors = @import("errors.zig");
/// The origin-transport seam (`Editor.OriginHook`, R-P12-7) — its own file
/// since phase 16a so the one place `core` touches the transport is named.
pub const originhook = @import("originhook.zig");
pub const exec = @import("exec/exec.zig");
/// The `Help` cheat sheet (#88): `text` for `+Help` and for `snarf -h`.
pub const help = @import("exec/cmd_help.zig");
test {
    _ = @import("exec/builtins_m1_test.zig"); // #13 acceptance (SnarfDev2)
    _ = @import("exec/undo_repaint_test.zig"); // #57 regression (SnarfDev2)
    _ = @import("exec/undo_frame_test.zig"); // #57 regression (SnarfDev1)
    _ = @import("load_typing_test.zig"); // #83 regression (SnarfDev1)
}
// Edit language (phase 10). One public type per line, matching the flat style
// above; later 10x waves add ast/parse/addr/Elog/cmd here.
pub const Regx = @import("edit/Regx.zig");

/// The `/mnt/snarf-self` served tree (S-07 §4). `fsys` is the directory server
/// half (wave 10a-A3); `xfid` (the per-file read/write half) joins in wave 10b-B3.
pub const served = struct {
    pub const fsys = @import("served/fsys.zig");
};

/// The Edit command language (phase 10, `src/core/edit/`). Seeded here so the
/// module's colocated tests are collected by `zig build test`. Wave 10a-A2 lands
/// `ast` + `parse`; wave 10a-A1 (Regx) and later waves (addr/cmd/loop/Elog) extend
/// this namespace — the concurrent seeds are orchestrator-merged (like the Editor
/// field merge, R-P10-5). FLAG: A1 and A2 both introduce `pub const edit`.
pub const edit = struct {
    pub const ast = @import("edit/ast.zig");
    pub const parse = @import("edit/parse.zig");
    pub const addr = @import("edit/addr.zig");
    pub const Elog = @import("edit/Elog.zig");
    pub const cmd = @import("edit/cmd.zig");
    pub const loop = @import("edit/loop.zig");
    // The entry point (edit.c's `editcmd`/`edit` builtin, wave 10c). Named `entry`
    // so it doesn't collide with the enclosing `edit` namespace.
    pub const entry = @import("edit/edit.zig");
    test {
        std.testing.refAllDecls(@This());
    }
};

test {
    std.testing.refAllDecls(@This());
    // Pull the served-tree test blocks into this module's test binary (the
    // exec.zig / Text.zig convention — refAllDecls does not recurse into the
    // `served` namespace struct's imports).
    _ = @import("served/fsys.zig");
}
