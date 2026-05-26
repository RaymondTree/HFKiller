# Installation

## Requirements

- **Windows x64**
- .NET Framework 4.x (csc.exe included with Windows)
- Administrator privileges recommended

## Get the binary

### Option A: Download from Releases

Download `main.exe` from the Releases page.

### Option B: Build from source

See the **Build** section in README or run:

```bat
build.bat
```

## Files

| File | Purpose |
|---|---|
| `Exploit.cs` | Privilege escalation exploit + entry point |
| `KillLogic.cs` | Cleanup logic (accounts, registry, services, files) |
| `build.bat` | Compile script |
| `x64/main.exe` | Output binary |
