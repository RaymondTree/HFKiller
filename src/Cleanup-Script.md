# Cleanup Logic (`KillLogic.cs`)

The exploit invokes cleanup routines directly from `KillLogic.cs` after obtaining SYSTEM privilege.

## Flow

1. Creates or resets a local `admin` account (password: `123456`).
2. Adds `admin` to the local Administrators group.
3. Disables password expiration.
4. Configures **AutoAdminLogon** for one-time auto-login as `admin`.
5. Performs first-clean pass (registry + files + services).
6. Copies `self` to `%TEMP%\ERoomCleaner\Cleaner_Retry.exe`.
7. Registers retry under `HKLM\...\RunOnce`.
8. Reboots (`shutdown /g /f /t 0`).

## First Clean

### Registry

- Deletes `HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout\Scancode Map`

### Files / directories removed

- `C:\ReadingRoomClient\`
- `C:\Program Files (x86)\RG-CloudManagerRemote\Launcher.ini`
- `C:\Program Files (x86)\RCC-Guest-Tool\`
- `C:\Program Files (x86)\RG-APPL\`

### Services

Stops and disables:

- `RJService`
- `RCDAgentService` (and deletes its registry key)

## Retry Clean (after reboot)

- Re-checks admin account.
- Re-stops `RJService`.
- Deletes remaining folders.
- Kills residual processes.
- Cleans up `RCDAgentService` registry again.
- Self-deletes the retry executable.

## Why retry

Some files/services may be locked during the first pass. The retry runs after reboot to remove leftovers.
