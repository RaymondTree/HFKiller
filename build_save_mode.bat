@echo off
echo [*] Compiling SaveModeExploit.cs + SaveModeKillLogic.cs ...
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /nologo /optimize /unsafe /target:exe /platform:x64 /out:x64\main.exe SaveModeExploit.cs SaveModeKillLogic.cs
if %errorlevel% neq 0 (
    echo [-] Compilation failed
    exit /b %errorlevel%
)
echo [OK] Build success: x64/main_save_mode.exe
