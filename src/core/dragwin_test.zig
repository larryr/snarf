//! Window-tag drags (`coldragwin`). Same 600×400 boot as `dragcol_test.zig`.
const std = @import("std");
const testing = std.testing;
const draw = @import("draw");
const Frame = draw.Frame;
const proto = draw.proto;
const Editor = @import("Editor.zig");
const boot = @import("boot.zig");
const place = @import("place.zig");
const Window = @import("Window.zig");

const B1: u8 = 1;
const B2: u8 = 2;
const B3: u8 = 4;

const Scene = struct {
    fx: Frame.TestFixture,
    tree: boot.Tree,
    ed: Editor,

    fn deinit(h: *Scene) void {
        h.ed.deinit();
        h.tree.deinit();
        h.fx.deinit();
        testing.allocator.destroy(h);
    }
};

fn open() !*Scene {
    const a = testing.allocator;
    const h = try a.create(Scene);
    errdefer a.destroy(h);
    h.fx = try Frame.TestFixture.init();
    errdefer h.fx.deinit();
    h.tree = try boot.boot(a, h.fx.disp, h.fx.font, proto.Rect.make(0, 0, 600, 400), .{
        .win_name = "file.txt",
        .body = "alpha\n",
    });
    errdefer h.tree.deinit();
    h.ed = Editor.init(a);
    h.ed.row = h.tree.row;
    return h;
}

fn ev(h: *Scene, x: i32, y: i32, buttons: u8) !void {
    try h.ed.handleMouse(Editor.mev(x, y, buttons));
}

fn tagBtn(w: anytype) proto.Point {
    return Editor.center(w.tag.scrollr);
}

/// Two windows in the only column. Returns the lower one.
fn dy(r: proto.Rect) i32 {
    return r.max.y - r.min.y;
}

fn split(h: *Scene) !*Window {
    const c = h.tree.row.col.items[0];
    const top = c.w.items[0];
    const y = top.body.fr.r.min.y + @divTrunc(dy(top.body.fr.r), 2);
    return place.mintWindow(&h.ed, c, y, "other.txt");
}

test "dragwin: a click on the box grows the window a little" {
    const h = try open();
    defer h.deinit();
    const lower = try split(h);
    const before = dy(lower.r);
    const p = tagBtn(lower);
    try ev(h, p.x, p.y, B1);
    try ev(h, p.x, p.y, 0);
    try testing.expect(dy(lower.r) > before);
    try testing.expect(h.ed.activecol == lower.col);
}

test "dragwin: button 2 gives the window the column and leaves the neighbour a tag" {
    const h = try open();
    defer h.deinit();
    const c = h.tree.row.col.items[0];
    const lower = try split(h);
    const upper = c.w.items[0];
    const p = tagBtn(lower);
    try ev(h, p.x, p.y, B2);
    try ev(h, p.x, p.y, 0);
    try testing.expectEqual(@as(usize, 0), upper.body.fr.maxlines);
    try testing.expect(lower.body.fr.maxlines > upper.body.fr.maxlines);
}

test "dragwin: button 3 makes the window the whole column" {
    const h = try open();
    defer h.deinit();
    const c = h.tree.row.col.items[0];
    const lower = try split(h);
    const p = tagBtn(lower);
    try ev(h, p.x, p.y, B3);
    try ev(h, p.x, p.y, 0);
    try testing.expectEqual(lower, c.w.items[0]);
    try testing.expectEqual(c.r.max.y, lower.r.max.y);
    try testing.expectEqual(@as(usize, 0), c.w.items[1].body.fr.maxlines);
    try testing.expect(!c.safe);
}

test "dragwin: dragging past the neighbour reorders the column" {
    const h = try open();
    defer h.deinit();
    const c = h.tree.row.col.items[0];
    const upper = c.w.items[0];
    const lower = try split(h);
    const file = upper.body.file;
    const p = tagBtn(upper);
    try ev(h, p.x, p.y, B1);
    try ev(h, p.x, lower.r.max.y + 4, 0);
    try testing.expectEqual(lower, c.w.items[0]);
    try testing.expectEqual(upper, c.w.items[1]);
    try testing.expectEqual(file, upper.body.file);
}

test "dragwin: a vertical drag inside the window moves the boundary" {
    const h = try open();
    defer h.deinit();
    const c = h.tree.row.col.items[0];
    const upper = c.w.items[0];
    const lower = try split(h);
    const before = upper.r.max.y;
    const p = tagBtn(lower);
    try ev(h, p.x, p.y, B1);
    try ev(h, p.x, p.y + 36, 0);
    try testing.expect(upper.r.max.y > before);
    try testing.expectEqual(@as(usize, 2), c.w.items.len);
    try testing.expectEqual(lower, c.w.items[1]);
}

test "dragwin: a chord cancels" {
    const h = try open();
    defer h.deinit();
    const w = h.tree.row.col.items[0].w.items[0];
    const before = w.r;
    const p = tagBtn(w);
    try ev(h, p.x, p.y, B1);
    try ev(h, p.x + 40, p.y, B1 | B2);
    try ev(h, p.x + 40, p.y, 0);
    try testing.expectEqual(before, w.r);
}

test "dragwin: the only window stays put on a short in-column drag" {
    const h = try open();
    defer h.deinit();
    const w = h.tree.row.col.items[0].w.items[0];
    const before = w.r;
    const p = tagBtn(w);
    try ev(h, p.x, p.y, B1);
    try ev(h, p.x + 10, p.y, 0);
    try testing.expectEqual(before, w.r);
}
