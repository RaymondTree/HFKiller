# Usage

## Running

1. Run `main.exe`.
2. The console will show progress and attempt counts while trying to obtain a privileged handle.
3. After success, it will:
   - Extract `kill.bat` into `%TEMP%`.
   - Launch it **as SYSTEM**.
   - Wait for the script to finish.
   - Remove the temporary `kill.bat` file.

## What you should expect

- A console banner referencing **CVE-2024-30088 PoC**.
- A “race” / spinning progress indicator until it can open a privileged handle.
- A forced reboot at the end of `kill.bat` (see details in `Cleanup-Script.md`).

## Warnings

- This project can modify services, registry keys, accounts, and login settings.
- Running it on a personal or production machine may cause serious side effects.
- Use only in an environment where you fully understand (and accept) the consequences.
