const std = @import("std");

fn env(allocator: std.mem.Allocator, name: []const u8) []const u8 {
    return std.process.getEnvVarOwned(allocator, name) catch "N/A";
}

export fn plugin_collect_info(out_ptr: [*]u8, out_len: usize) callconv(.c) usize {
    var fbs = std.io.fixedBufferStream(out_ptr[0..out_len]);
    const w = fbs.writer();

    const A = std.heap.page_allocator;

    const computer = env(A, "COMPUTERNAME");
    defer if (!std.mem.eql(u8, computer, "N/A")) A.free(computer);

    const user = env(A, "USERNAME");
    defer if (!std.mem.eql(u8, user, "N/A")) A.free(user);

    const arch = env(A, "PROCESSOR_ARCHITECTURE");
    defer if (!std.mem.eql(u8, arch, "N/A")) A.free(arch);

    const procs = env(A, "NUMBER_OF_PROCESSORS");
    defer if (!std.mem.eql(u8, procs, "N/A")) A.free(procs);

    const domain = env(A, "USERDOMAIN");
    defer if (!std.mem.eql(u8, domain, "N/A")) A.free(domain);

    const os = env(A, "OS");
    defer if (!std.mem.eql(u8, os, "N/A")) A.free(os);

    const exe = std.fs.selfExePathAlloc(A) catch "N/A";
    defer if (!std.mem.eql(u8, exe, "N/A")) A.free(exe);

    w.print(
        \\=== System Info (via plugin DLL) ===
        \\User:        {s}\{s}
        \\Computer:    {s}
        \\OS:          {s}
        \\Arch:        {s}
        \\CPU Cores:   {s}
        \\Loader EXE:  {s}
        \\
    , .{ domain, user, computer, os, arch, procs, exe }) catch return 0;

    return fbs.pos;
}
