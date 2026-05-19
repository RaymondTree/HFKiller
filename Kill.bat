@echo off
chcp 936 >nul
title Fucker HFLibrary - By Zxi2233 -Fixed by Harry20120330
echo 操你妈的华附阅览室
echo.

:: ---------------------------
:: 提升管理员权限
:: ---------------------------
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo 正在请求管理员权限...
    powershell start -verb runas '%0'
    exit /b
)
echo [OK] 已获得管理员权限
echo.

:: ---------------------------
:: 定义路径
:: ---------------------------
set SCRIPT_PATH=%~f0
set RUNONCE_KEY=HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce
set WORKDIR=%TEMP%\ERoomCleaner
if not exist "%WORKDIR%" mkdir "%WORKDIR%"
echo [OK] 工作目录: %WORKDIR%
echo.

:: ---------------------------
:: 第一次清理
:: ---------------------------
echo ========== 第一次清理开始 ==========
echo.

echo [1/6] 清理键盘映射注册表...
echo 执行命令: reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout" /v "Scancode Map" /f
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout" /v "Scancode Map" /f
echo.

echo [2/6] 清理 RG-CloudManagerRemote 配置...
echo 执行命令: del /f /q "C:\Program Files (x86)\RG-CloudManagerRemote\Launcher.ini"
del /f /q "C:\Program Files (x86)\RG-CloudManagerRemote\Launcher.ini"
echo.

echo [3/6] 删除 ReadingRoomClient...
if exist "C:\ReadingRoomClient\" (
    echo 执行命令: takeown /f "C:\ReadingRoomClient" /r /d y
    takeown /f "C:\ReadingRoomClient" /r /d y
    echo 执行命令: icacls "C:\ReadingRoomClient" /grant administrators:F /t
    icacls "C:\ReadingRoomClient" /grant administrators:F /t
    echo 执行命令: rd /s /q "C:\ReadingRoomClient"
    rd /s /q "C:\ReadingRoomClient"
) else (
    echo [SKIP] C:\ReadingRoomClient 不存在
)
echo.

echo [4/6] 删除 RCC-Guest-Tool 和 RG-APPL...
for %%i in ("C:\Program Files (x86)\RCC-Guest-Tool" "C:\Program Files (x86)\RG-APPL") do (
    if exist "%%i" (
        echo 处理目录: %%i
        echo 执行命令: takeown /f "%%i" /r /d y
        takeown /f "%%i" /r /d y
        echo 执行命令: icacls "%%i" /grant administrators:F /t
        icacls "%%i" /grant administrators:F /t
        echo 执行命令: rd /s /q "%%i"
        rd /s /q "%%i"
    ) else (
        echo [SKIP] %%i 不存在
    )
)
echo.

echo [5/6] 停止 RJService 服务...
echo 执行命令: sc stop RJService
sc stop RJService
echo 执行命令: sc config RJService start= disabled
sc config RJService start= disabled
echo.

echo [6/6] 清理 RCDAgentService 服务及注册表...
echo 执行命令: sc stop RCDAgentService
sc stop RCDAgentService 2>nul
echo 执行命令: sc config RCDAgentService start= disabled
sc config RCDAgentService start= disabled 2>nul
echo 执行命令: reg delete "HKLM\SYSTEM\ControlSet001\Services\RCDAgentService" /f
reg delete "HKLM\SYSTEM\ControlSet001\Services\RCDAgentService" /f 2>nul
echo [OK] RCDAgentService 已停止、禁用并删除注册表项
echo.

:: ---------------------------
:: 创建二次清理脚本
:: ---------------------------
echo ========== 创建二次清理脚本 ==========
set RETRY_SCRIPT=%WORKDIR%\Cleaner_Retry.bat
(
echo @echo off
echo chcp 936 ^>nul
echo title Fucker HFLibrary - 二次清理
echo echo ========== 二次清理开始 ==========
echo echo.
echo echo :: 再次停止并禁用 RJService 服务
echo echo [1/4] 停止并禁用 RJService 服务...
echo echo 执行命令: sc stop RJService
echo sc stop RJService
echo echo 执行命令: sc config RJService start= disabled
echo sc config RJService start= disabled
echo echo.
echo echo [2/4] 删除残留文件夹...
for %%i in ("C:\ReadingRoomClient" "C:\Program Files (x86)\RG-CloudManagerRemote" "C:\Program Files (x86)\RCC-Guest-Tool" "C:\Program Files (x86)\RG-APPL") do (
    echo if exist "%%i" (
    echo     echo 删除: %%i
    echo     echo 执行命令: rd /s /q "%%i"
    echo     rd /s /q "%%i"
    echo ^) else (
    echo     echo [SKIP] %%i 不存在
    echo ^)
)
echo echo.
echo echo [3/4] 强制结束残留进程...
echo echo 执行命令: taskkill /f /im RJService.exe
echo taskkill /f /im RJService.exe 2^>nul
echo if errorlevel 1 echo [INFO] RJService.exe 进程不存在或已停止
echo echo.
echo echo [4/4] 再次清理 RCDAgentService 注册表项...
echo echo 执行命令: reg delete "HKLM\SYSTEM\ControlSet001\Services\RCDAgentService" /f
echo reg delete "HKLM\SYSTEM\ControlSet001\Services\RCDAgentService" /f 2^>nul
echo echo [OK] RCDAgentService 注册表项已删除
echo echo.
echo echo ========== 二次清理完成 ==========
echo echo 注意：RJService 及 RCDAgentService 服务已被禁用
echo timeout /t 3 /nobreak ^>nul
echo del /f /q "%RETRY_SCRIPT%" 2^>nul
) > "%RETRY_SCRIPT%"
echo [OK] 二次清理脚本已创建: %RETRY_SCRIPT%
echo.

:: ---------------------------
:: 注册 RunOnce
:: ---------------------------
echo ========== 注册开机启动项 ==========
echo 执行命令: reg add "%RUNONCE_KEY%" /v "CleanRemaining" /t REG_SZ /d "\"%RETRY_SCRIPT%\""
reg add "%RUNONCE_KEY%" /v "CleanRemaining" /t REG_SZ /d "\"%RETRY_SCRIPT%\"" /f
echo.

:: ---------------------------
:: 自动重启（原为注销）
:: ---------------------------
echo ========== OK ==========
echo 系统将重启以释放占用文件...
echo 注意：RJService 及 RCDAgentService 服务已被禁用，妈妈再也不怕我被管理员远程关机啦！
echo 达成成就：Perfect Windows10
echo.
echo 3秒后自动重启...
timeout /t 3 /nobreak
echo 执行命令: shutdown /r /f /t 0
shutdown /r /f /t 0
