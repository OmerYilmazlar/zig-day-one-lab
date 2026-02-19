# Zig Day-One Lab (DLL + SHA-256)

This repo is my **first-day adventure learning Zig** as a cybersecurity researcher: a couple of small, practical experiments that forced me to learn the "systems" side of programming.

---

## What's inside

### 1) Windows DLL Plugin Demo
- `plugin.zig` builds into a DLL exporting a function via the **C ABI** (`callconv(.c)`).
- `loader.zig` loads the DLL at runtime using `std.DynLib`, resolves the symbol, and prints a system info report returned by the plugin.

**What this demonstrates:**
- Building shared libraries in Zig
- Dynamic loading with `std.DynLib`
- C calling conventions for cross-module communication
- Safe buffer passing between loader and plugin
- Runtime symbol resolution without headers

### 2) `zhash` – SHA-256 File Hasher
- `zhash.zig` calculates SHA-256 for one or more files (streaming reads, no whole-file memory load).

**What this demonstrates:**
- Streaming file I/O
- Using `std.crypto` for cryptographic hashing
- Command-line argument handling
- Memory-efficient file processing

---

## Install Zig (Windows)

1. Download Zig (x86_64 Windows): https://ziglang.org/download/
2. Extract to `C:\zig`
3. Add `C:\zig` to your PATH
4. Open a new PowerShell and verify:
   ```powershell
   zig version
   ```

---

## Build + Run (Windows)

### DLL Plugin Demo

**Build the DLL:**
```powershell
zig build-lib plugin.zig -dynamic -femit-bin=plugin
ren plugin plugin.dll
```

**Build + run the loader:**
```powershell
zig build-exe loader.zig
.\loader.exe
```

**Expected output:**
```
=== System Info (via plugin DLL) ===
User:        DOMAIN\username
Computer:    HOSTNAME
OS:          Windows_NT
Arch:        AMD64
CPU Cores:   8
Loader EXE:  C:\Users\...\loader.exe
```

### zhash

**Build + run:**
```powershell
zig build-exe zhash.zig
.\zhash.exe loader.zig
```

**Example output:**
```
a1b2c3d4...  loader.zig
```

**Hash multiple files:**
```powershell
.\zhash.exe plugin.zig loader.zig zhash.zig
```

---

## Notes (the "what I learned the hard way" section)

- **Calling convention matters on Windows**: the loader function pointer and the exported function must match (`callconv(.c)`).
- **Zig 0.15.x CLI flags/output naming** can be a bit surprising on Windows; if you emit `plugin` you may need to rename it to `plugin.dll`.
- **Memory management**: Zig's explicit allocator system forced me to think about ownership and cleanup from day one.
- **No hidden control flow**: Coming from other languages, Zig's explicitness (no exceptions, no hidden allocations) was both challenging and refreshing.
- **Comptime is powerful**: Even in these simple examples, compile-time execution makes certain patterns elegant.

---

## Why This Matters (for a security researcher)

- **DLL injection understanding**: Building and loading DLLs manually helps understand how malware and security tools interact with the Windows loader.
- **Hashing for IOC detection**: File hashing is fundamental for incident response, malware analysis, and integrity verification.
- **Low-level control**: Zig gives C-level control without C's footguns, making it ideal for tooling and research.
- **No runtime dependencies**: Binaries are self-contained, which is crucial for portable security tools.

---

## Future Ideas

- [ ] Add JSON output mode for `zhash`
- [ ] Implement YARA-style pattern matching
- [ ] Cross-platform support (Linux/macOS)
- [ ] Proper `build.zig` for project management
- [ ] PE file parser in Zig
- [ ] Network artifact collection plugin
- [ ] Memory forensics utilities

---

## Learning Resources

- [Zig Language Reference](https://ziglang.org/documentation/master/)
- [Zig Standard Library Docs](https://ziglang.org/documentation/master/std/)
- [Zig Learn](https://ziglearn.org/)

---

## License

MIT License - Feel free to learn from and experiment with this code.

---

**Day One Status**: ✅ Successfully confused, enlightened, and hooked on Zig.