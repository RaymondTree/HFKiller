@echo off
echo [*] Compiling Exploit.cs + KillLogic.cs ...
C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /nologo /optimize /unsafe /target:exe /platform:x64 /out:x64\main.exe Exploit.cs KillLogic.cs
if %errorlevel% neq 0 (
    echo [-] Compilation failed
    exit /b %errorlevel%
)
echo [OK] Build success: x64/main.exe
