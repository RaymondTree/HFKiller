# Build

This repository is primarily C++ and is built into a Windows executable.

## Build script

The repo includes `build.bat`:

- Compiles resources (`resource.rc`) into an object file.
- Builds a **static** executable at `x64/main.exe`.

## Toolchain

`build.bat` assumes you have:

- `windres` (GNU binutils) available in `PATH`
- `g++` available in `PATH`

For example, you can use MinGW-w64.

## Steps

From a command prompt:

```bat
build.bat
```

If successful, you should see:

- `x64/main.exe`

## Notes

- The build links against `ntdll` (see `-lntdll` in `build.bat`).
- The executable embeds the cleanup batch script as a resource.
