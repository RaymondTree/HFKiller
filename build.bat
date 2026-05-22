@echo off
windres resource.rc -o resource.o
if %errorlevel% neq 0 exit /b %errorlevel%
g++ -static -o main.exe main.cpp resource.o -lntdll
if %errorlevel% neq 0 exit /b %errorlevel%
echo [OK] Build success: main.exe
