//! `coldragwin` (cols.c:476-556) — drag a window tag's button to grow the
//! window, move it, or resize it against the window above. Namespace module
//! (S-07 P-1). Ported from larryr/plan9port@337c6ac.
//!
//! Acme blocks in `readmouse`. Snarf is edge-triggered: one sample is one
//! `Editor.handleMouse`, and `Gesture` routes every sample here until the
//! gesture ends. While the tracked button is down the pointer is acme's box
//! (`cursor.box`, cols.c:485); it returns to the arrow when that button
//! changes (cols.c:490), before any layout. Layout moves only on a clean
//! button-up.
//!
//! Imports: `draw` and sibling core files. Does not import `Gesture`.
const draw = @import("draw");
const Editor = @import("Editor.zig");
const Column = @import("Column.zig");
const Window = @import("Window.zig");
const Chrome = @import("Chrome.zig");
const restoremouse = @import("restoremouse.zig");
const cursor = @import("cursor.zig");
const warp = @import("warp.zig");

const Point = draw.Point;
const Rect = draw.Rect;
const MouseEvent = Editor.MouseEvent;

/// Pinned window drag. `win == null` means idle.
pub const Drag = struct {
    win: ?*Window = null,
    /// Column captured at the press (cols.c's `c`).
    col: ?*Column = null,
    /// `b` (cols.c:486): the button set that started the drag.
    buttons: u8 = 0,
    /// Acme's `but` (acme.c:596-600): 1, 2, or 3. Not the bitmask.
    but: i32 = 0,
    /// `op` (cols.c:487): the press point.
    op: Point = .{},
    /// A sample arrived with a different non-zero button set (cols.c:491-494).
    draining: bool = false,
};

const Release = enum { inert, painted };

/// Press on a window tag's button (cols.c:484-487). No layout.
pub fn begin(ed: *Editor, d: *Drag, c: *Column, w: *Window, buttons: u8, but: i32, pt: Point) void {
    restoremouse.clear(ed); // cols.c:484 clearmouse()
    cursor.set(ed, cursor.box); // cols.c:485 setcursor2(boxcursor)
    d.* = .{
        .win = w,
        .col = c,
        .buttons = buttons,
        .but = but,
        .op = pt,
    };
}

/// One sample of a drag that `begin` already pinned. `true` means the gesture
/// is over and the caller drops `d`.
pub fn step(ed: *Editor, d: *Drag, ev: MouseEvent) Column.Error!bool {
    const c = d.col orelse return true;
    const w = d.win orelse return true;
    const b = ev.buttons;
    if (d.draining) {
        if (b != 0) return false; // cols.c:492 while(mouse->buttons)
        if (w.col) |wc| ed.activecol = wc; // acme.c:639-640, after the drag
        return true;
    }
    if (b == d.buttons) return false; // cols.c:488 while(buttons == b)
    cursor.arrow(ed); // cols.c:490 setcursor(nil), before layout or the drain
    if (b != 0) {
        d.draining = true;
        return false;
    }
    switch (try release(ed, c, w, d.but, d.op, .{ .x = ev.x, .y = ev.y })) {
        .inert => {
            if (w.col) |wc| ed.activecol = wc;
        },
        .painted => {
            if (w.col) |wc| ed.activecol = wc;
            ed.barttext = &w.body; // acme.c:636-637
            ed.needs_flush = true;
        },
    }
    return true;
}

fn release(ed: *Editor, c: *Column, w: *Window, but: i32, op: Point, p_in: Point) Column.Error!Release {
    const i = indexOf(c, w) orelse return .inert;
    if (w.tagexpand) w.taglines = 1; // cols.c:503-504
    var p = p_in;

    if (deadzone(p.x, op.x, 5) and deadzone(p.y, op.y, 5)) { // cols.c:506-509
        try c.growBut(w, but);
        winmousebut(ed, w);
        return .painted;
    }

    const row = c.row orelse return .inert;
    // Flick to the right: toss into the next column (cols.c:511-513).
    if (deadzone(p.y, op.y, 10) and p.x > op.x + 30 and row.whichCol(p) == c)
        p.x = op.x + dx(w.r);

    if (row.whichCol(p)) |nc| {
        if (nc != c) {
            try c.close(ed, w, false); // cols.c:516
            try nc.adopt(w, p.y); // cols.c:517
            winmousebut(ed, w);
            return .painted;
        }
    }

    const nw = c.w.items.len;
    if (i == 0 and nw == 1) return .inert; // cols.c:521-522

    const prev_above = i > 0 and p.y < c.w.items[i - 1].r.min.y;
    const past_this = (i + 1 < nw and p.y > w.r.max.y) or (i == 0 and p.y > w.r.max.y);
    if (prev_above or past_this) { // cols.c:523-528 shuffle
        try c.close(ed, w, false);
        try c.adopt(w, p.y);
        winmousebut(ed, w);
        return .painted;
    }
    if (i == 0) return .inert; // cols.c:531-532

    // Resize against the window above (cols.c:533-555).
    const v = c.w.items[i - 1];
    if (p.y < v.tagtop.max.y) p.y = v.tagtop.max.y;
    const floor = w.r.max.y - dy(w.tagtop) - Chrome.border;
    if (p.y > floor) p.y = floor;

    var r = v.r;
    r.max.y = p.y;
    if (r.max.y > v.body.fr.r.min.y) {
        const fh = v.body.fr.font.height;
        if (fh > 0) r.max.y -= @mod(r.max.y - v.body.fr.r.min.y, fh);
        if (v.body.fr.r.min.y == v.body.fr.r.max.y) r.max.y += 1;
    }
    const screen = &c.chrome.display.image;
    r.min.y = try v.resize(r, c.safe, false);
    r.max.y = r.min.y + Chrome.border;
    try screen.draw(r, c.chrome.rule, null, .{});
    r.min.y = r.max.y;
    if (i + 1 == nw)
        r.max.y = c.r.max.y
    else
        r.max.y = c.w.items[i + 1].r.min.y - Chrome.border;
    _ = try w.resize(r, c.safe, true);
    c.safe = true;
    winmousebut(ed, w);
    return .painted;
}

/// `winmousebut` (wind.c:292-296): warp onto the tag button.
fn winmousebut(ed: *Editor, w: *Window) void {
    const s = w.tag.scrollr;
    const fh = w.chrome.font.height;
    warp.to(ed, .{
        .x = s.min.x + @divTrunc(s.max.x - s.min.x, 2),
        .y = s.min.y + @divTrunc(fh, 2),
    });
}

fn indexOf(c: *Column, w: *Window) ?usize {
    for (c.w.items, 0..) |v, j| if (v == w) return j;
    return null;
}

fn dx(r: Rect) i32 {
    return r.max.x - r.min.x;
}

fn dy(r: Rect) i32 {
    return r.max.y - r.min.y;
}

/// True when the distance on one axis is `< lim` (cols.c:506, 512).
fn deadzone(a: i32, b: i32, lim: i64) bool {
    const delta: i64 = @as(i64, a) - @as(i64, b);
    const mag: i64 = if (delta < 0) -delta else delta;
    return mag < lim;
}

test {
    _ = @import("dragwin_test.zig");
}
