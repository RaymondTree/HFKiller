# Cleanup Script (`kill.bat`)

The program embeds and runs `kill.bat` with elevated privileges.

> This page is a *behavior overview* based on reading the script. The exact behavior depends on Windows version, installed software, and environment.

## High-level flow

1. Requests Administrator privileges (UAC elevation) if not already elevated.
2. Creates or resets a local `admin` account.
3. Adds `admin` to the local Administrators group.
4. Configures **AutoAdminLogon** for the `admin` account (one-time auto logon).
5. Performs a “first clean” pass (registry + files + services).
6. Writes a second-stage retry script into `%TEMP%\ERoomCleaner\Cleaner_Retry.bat`.
7. Registers that retry script under `HKLM\...\RunOnce`.
8. Forces a reboot.

## Notable changes

### Accounts

- Creates (or resets password for) local user: `admin`
- Sets password: `123456`
- Attempts to disable password expiration for that account

### Auto logon (Winlogon)

The script sets values under:

- `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon`

Including:

- `AutoAdminLogon=1`
- `DefaultUserName=admin`
- `DefaultPassword=123456`
- `AutoLogonCount=1`

### Registry (keyboard mapping)

Deletes:

- `HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout\Scancode Map`

### Files / directories removed (best effort)

Attempts to delete:

- `C:\ReadingRoomClient\`
- `C:\Program Files (x86)\RG-CloudManagerRemote\Launcher.ini`
- `C:\Program Files (x86)\RCC-Guest-Tool\`
- `C:\Program Files (x86)\RG-APPL\`

### Services

Stops and disables:

- `RJService`
- `RCDAgentService` (and removes a service registry key)

### RunOnce persistence for cleanup

Adds a `RunOnce` value to run the retry script after reboot:

- `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce\CleanRemaining`

### Reboot

Forces a reboot:

- `shutdown /g /f /t 0`

## Why there is a retry script

Some files/services may be locked during the first pass. The second script runs after reboot to remove leftovers and re-apply service disabling.
