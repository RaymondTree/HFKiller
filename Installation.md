# Installation

## Requirements

- **Windows** (the program uses Windows APIs and targets Windows internals).
- Administrator privileges are strongly recommended (the embedded script also requests elevation).

## Get the binary

### Option A: Download from Releases

If the repository provides a Release build, download the `main.exe` artifact for your architecture.

### Option B: Build from source

See `Build.md`.

## Files in this repository

- `main.cpp` — main program logic.
- `kill.bat` — cleanup logic (also embedded into the executable as a resource).
- `resource.rc`, `resource.h` — Windows resource definition for embedding `kill.bat`.
- `build.bat` — a simple build script.
- `x64/main.exe` — expected output path for the build script.
