# Security Notes

## How it works

The exploit queries token security attributes in a tight loop while a race thread modifies a computed address within the token information buffer. When the race wins, it obtains a handle to `winlogon.exe` and uses it to spawn processes as SYSTEM or invoke cleanup routines directly.

## Risk

- Targets low-level Windows internals.
- May crash the system or trigger security products.
- Behavior varies across Windows versions and patch levels.

## Recommendations

- Run only on disposable test machines / VMs.
- Disconnect from networks if required.
- Review `KillLogic.cs` before running.
- Do not run on machines you do not own or control.
