# HFKiller Wiki

Welcome to the **HFKiller** wiki.

> **Disclaimer**: This project is provided for **educational purposes only**. Do not use it for illegal activities. Use at your own risk.

## What it does

HFKiller is a Windows utility that:

- Escalates to SYSTEM privilege on unpatched systems.
- Removes/disables the Huafu reading room management system components (client, remote management, keyboard locks, background services).
- Creates a local admin account with auto-login.

## Quick start

```
main.exe          Escalate then clean and reboot
main.exe --cmd    Escalate and open SYSTEM cmd
main.exe --ps     Escalate and open SYSTEM powershell
```

## Code overview

| File | Purpose |
|---|---|
| `Exploit.cs` | Privilege escalation exploit + entry point |
| `KillLogic.cs` | SYSTEM cleanup logic (accounts, services, registry, files) |
| `build.bat` | Compiles both files into `x64\main.exe` |

## Pages

- Installation
- Usage
- Cleanup Script
- Security Notes
- Troubleshooting
- License
