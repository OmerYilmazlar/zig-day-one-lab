const std = @import("std");

pub fn main() !void {
    var lib = try std.DynLib.open("plugin.dll");
    defer lib.close();

    const CollectFn = *const fn ([*]u8, usize) callconv(.c) usize;

    const collect = lib.lookup(CollectFn, "plugin_collect_info") orelse {
        std.debug.print("Symbol plugin_collect_info not found\n", .{});
        return;
    };

    var buf: [8192]u8 = undefined;
    @memset(&buf, 0);

    const n = collect(&buf, buf.len);

    if (n == 0 or n > buf.len) {
        std.debug.print("Plugin failed or wrote invalid length: {}\n", .{n});
        return;
    }

    // Print exactly n bytes
    try std.fs.File.stdout().writeAll(buf[0..n]);
}
