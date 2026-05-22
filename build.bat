@echo off
windres resource.rc -o resource.o
if %errorlevel% neq 0 exit /b %errorlevel%
g++ -static -o x64/main.exe main.cpp resource.o -lntdll
if %errorlevel% neq 0 exit /b %errorlevel%
echo [OK] Build success: x64/main.exe
