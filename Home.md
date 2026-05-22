# HFKiller Wiki

Welcome to the **HFKiller** wiki.

> **Disclaimer / Legal**: This project is provided for **educational and communication purposes only**. Do not use it for illegal activities. Use at your own risk.

## What it does

HFKiller is a Windows utility that:

- Uses a local privilege-escalation proof-of-concept (PoC) flow to obtain a privileged context.
- Launches an embedded cleanup script (`kill.bat`) with **SYSTEM** privileges.
- Attempts to remove/disable components commonly found in the Huahua / “electronic reading room management system” environment (reading-room client, remote management tools, keyboard locks, background services, etc.).

## Quick start

1. Download or build `main.exe`.
2. Run `main.exe`.
3. The program will extract `kill.bat` into your `%TEMP%` directory, run it as **SYSTEM**, then delete the temporary batch file.

See:

- **Installation**: `Installation.md`
- **Usage**: `Usage.md`
- **What the cleanup script changes**: `Cleanup-Script.md`

## Pages

- Installation
- Usage
- Build
- Cleanup Script
- Security Notes
- Troubleshooting
- License
