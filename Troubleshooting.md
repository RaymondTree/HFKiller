# Troubleshooting

## “Execution failed”

If `main.exe` prints an execution-failed banner, common causes include:

- The token query function cannot be resolved (`NtQueryInformationToken`).
- The code failed to retrieve a kernel pointer for the current token.
- The target process (`winlogon.exe`) PID could not be found.
- The race did not succeed in obtaining a privileged handle.

## Antivirus / EDR interference

Because this repository includes:

- a local privilege escalation PoC style flow
- a SYSTEM-launched cleanup script

Security software may block or quarantine it. If you are testing in a lab environment, consider a clean VM snapshot.

## Script side effects

If you ran `kill.bat` (directly or through `main.exe`), it may have:

- Created a local `admin` account with password `123456`
- Enabled one-time auto-logon for that account

Review and revert these changes if they are not desired.
