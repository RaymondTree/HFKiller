# Security Notes

## About the privilege escalation flow

The `main.exe` code is labeled as a modified **CVE-2024-30088 PoC**.

From a high-level perspective, the program:

- Queries token security attributes in a tight loop.
- Races a thread that modifies a computed address within the token information buffer.
- Attempts to gain access to a privileged process (targets `winlogon.exe`) and then uses that handle to spawn a process as SYSTEM.

## Risk

This is inherently risky code:

- It targets low-level Windows internals.
- It can crash the system or trigger security products.
- It may behave differently across Windows versions and patches.

## Recommendations

- Run only on disposable test machines / VMs.
- Disconnect from networks if required.
- Inspect `kill.bat` before running.
- Do not run on machines you do not own/control.
