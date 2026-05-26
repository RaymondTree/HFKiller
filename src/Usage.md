# Usage

## Running

```
main.exe          Escalate then clean and reboot
main.exe --cmd    Escalate and open SYSTEM cmd
main.exe --ps     Escalate and open SYSTEM powershell
```

1. Run `main.exe` with the desired option.
2. The console shows progress while attempting to obtain a SYSTEM handle.
3. After success:
   - **Default**: Runs cleanup routines, then reboots.
   - **--cmd**: Opens a SYSTEM `cmd.exe` window.
   - **--ps**: Opens a SYSTEM `powershell.exe` window.

## What you should expect

- A console banner.
- A spinning progress indicator with attempt count.
- Cleanup output or a new SYSTEM shell window.

## Warnings

- Modifies services, registry keys, accounts, and login settings.
- Triggers a forced reboot in default mode.
- Use only in environments where you understand the consequences.
