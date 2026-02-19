const std = @import("std");
const Sha256 = std.crypto.hash.sha2.Sha256;

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 2) {
        std.debug.print("Usage: {s} <file> [file2 ...]\n", .{args[0]});
        return;
    }

    var out_buf: [4096]u8 = undefined;
    var out_writer = std.fs.File.stdout().writer(&out_buf);
    const out = &out_writer.interface;

    var file_buf: [64 * 1024]u8 = undefined;

    var i: usize = 1;
    while (i < args.len) : (i += 1) {
        const path = args[i];

        var f = try std.fs.cwd().openFile(path, .{});
        defer f.close();

        var h = Sha256.init(.{});

        while (true) {
            const n = try f.read(&file_buf);
            if (n == 0) break;
            h.update(file_buf[0..n]);
        }

        var digest: [32]u8 = undefined;
        h.final(&digest);

        const hex = std.fmt.bytesToHex(digest, .lower);
        try out.print("{s}  {s}\n", .{ hex, path });
    }

    try out.flush();
}
