# Troubleshooting

## "Execution failed"

Common causes:

- `NtQueryInformationToken` cannot be resolved (wrong OS / patch level).
- Failed to retrieve kernel pointer for current token.
- `winlogon.exe` PID not found.
- Race did not succeed.

## Antivirus / EDR interference

Security software may block or quarantine this tool. Test in a clean VM if needed.

## Cleanup side effects

`KillLogic.cs` may have:

- Created a local `admin` account with password `123456`.
- Enabled one-time auto-logon for that account.
- Disabled services (`RJService`, `RCDAgentService`).

Review and revert these changes if not desired.
