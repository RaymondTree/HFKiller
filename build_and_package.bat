@echo off
setlocal EnableExtensions

rem ============================================================
rem HFKiller_full build & packaging script
rem
rem Flow:
rem  1. dotnet publish HFKiller.csproj -> build\
rem  2. wipe + create staging\HFkiller_full
rem  3. copy exe + pdb + full.bat into staging
rem  4. flatten ps.zip contents into staging root (no ps\ subfolder)
rem  5. zip  staging\HFkiller_full -> HFkiller_full_vX.Y.Z.zip  (user download)
rem  6. assemble web\  =  injected index.html + versioned zip     (CF Pages deploy)
rem  7. zip  web\ -> HFkiller_full_CF_upload.zip                  (convenience)
rem
rem Products:
rem  HFkiller_full_v0.1.3.zip   standalone user download
rem  web\                       <- upload this folder to Cloudflare Pages
rem      index.html
rem      HFkiller_full_v0.1.3.zip
rem  HFkiller_full_CF_upload.zip  (pre-zipped copy of web\)
rem
rem Requires .NET 9 SDK. Run from the project root.
rem ============================================================

rem ==== bump VERSION on every release; it is baked into filenames ====
set "VERSION=v0.1.3"

rem Anchor CWD to the folder containing this script (project root),
rem so every relative path below resolves correctly regardless of how
rem the batch file was launched (double-click, different CWD, etc.).
cd /D "%~dp0"

if not exist "HFKiller.csproj" (
    echo ERROR: This script must be run from the project root.
    exit /b 1
)
if not exist "index.html" (
    echo ERROR: index.html template not found in project root.
    exit /b 1
)

set "STAGE_DIR=staging\HFkiller_full"
set "ZIP_NAME=HFkiller_full_%VERSION%.zip"
set "WEB_DIR=web"
set "CF_UPLOAD=HFkiller_full_CF_upload.zip"

rem ----------------------------------------------------------------
rem 1. dotnet publish
rem ----------------------------------------------------------------
echo [1/7] dotnet publish ...
dotnet publish HFKiller.csproj -c Release -r win-x64 --self-contained true /p:PublishSingleFile=true /p:PublishTrimmed=true -o build\
if errorlevel 1 (
    echo ERROR: dotnet publish failed.
    exit /b 1
)

rem ----------------------------------------------------------------
rem 2. wipe + create staging
rem ----------------------------------------------------------------
echo [2/7] Preparing staging directory ...
if exist "staging" (
    powershell -NoProfile -Command "Remove-Item -LiteralPath 'staging' -Recurse -Force"
    if errorlevel 1 (
        echo ERROR: Failed to remove old staging directory.
        exit /b 1
    )
)
mkdir "%STAGE_DIR%" >nul 2>&1

rem ----------------------------------------------------------------
rem 3. copy published exe + pdb
rem ----------------------------------------------------------------
echo [3/7] Copying published files ...
copy /y "build\HFkiller_full.exe" "%STAGE_DIR%\HFkiller_full.exe" >nul
if not exist "%STAGE_DIR%\HFkiller_full.exe" (
    echo ERROR: build\HFkiller_full.exe not found after publish.
    exit /b 1
)
if exist "build\HFkiller_full.pdb" (
    copy /y "build\HFkiller_full.pdb" "%STAGE_DIR%\HFkiller_full.pdb" >nul
    echo       copied pdb file
) else (
    echo       INFO: pdb file not found, skipping.
)

rem 3.5: copy full.bat (--full mode target)
if exist "full.bat" (
    copy /y "full.bat" "%STAGE_DIR%\full.bat" >nul
    echo       copied full.bat
) else (
    echo       WARN: full.bat not found in project root; --full will fail at runtime.
)

rem ----------------------------------------------------------------
rem 4. flatten ps.zip contents into staging root (no ps\ subfolder)
rem ----------------------------------------------------------------
echo [4/7] Unzipping ps.zip into root ...
powershell -NoProfile -Command "Expand-Archive -Path 'ps.zip' -DestinationPath 'staging\ps_x' -Force"
if not exist "staging\ps_x\ps" (
    echo ERROR: ps.zip did not contain a ps folder after extraction.
    exit /b 1
)
rem xcopy /E is recursive, unlike "move ...\*\" which only moves top-level entries.
xcopy "staging\ps_x\ps" "%STAGE_DIR%\" /E /Y /I /Q >nul
if errorlevel 1 (
    echo ERROR: failed to copy PowerShell files into staging root.
    exit /b 1
)
rmdir /S /Q "staging\ps_x" 2>nul
if not exist "%STAGE_DIR%\powershell1.exe" (
    echo ERROR: powershell1.exe not found in staging root after extraction.
    exit /b 1
)

rem ----------------------------------------------------------------
rem 5. zip the user-download package.
rem    Prefer Windows built-in tar (fast, zip layout); fall back to
rem    PowerShell Compress-Archive if tar is unavailable.
rem ----------------------------------------------------------------
echo [5/7] Zipping user download package ...
if exist "%ZIP_NAME%" del /q "%ZIP_NAME%"
where tar >nul 2>nul
if %errorlevel%==0 (
    echo       using tar (Windows built-in, faster than Compress-Archive)
    tar -a -c -f "%ZIP_NAME%" -C "staging" "HFkiller_full"
    if errorlevel 1 (
        echo       tar failed; falling back to Compress-Archive
        powershell -NoProfile -Command "Compress-Archive -Path 'staging\HFkiller_full' -DestinationPath '%ZIP_NAME%' -Force"
    )
) else (
    echo       tar not found; using PowerShell Compress-Archive (may take a while)
    powershell -NoProfile -Command "Compress-Archive -Path 'staging\HFkiller_full' -DestinationPath '%ZIP_NAME%' -Force"
)
if not exist "%ZIP_NAME%" (
    echo ERROR: %ZIP_NAME% was not created.
    exit /b 1
)

rem ----------------------------------------------------------------
rem 6. assemble web\  -> the Cloudflare Pages deploy folder (flat):
rem      index.html (version injected from ./index.html template)
rem      HFkiller_full_vX.Y.Z.zip
rem ----------------------------------------------------------------
echo [6/7] Assembling web\ for Cloudflare Pages deployment ...
if exist "%WEB_DIR%" (
    powershell -NoProfile -Command "Remove-Item -LiteralPath '%WEB_DIR%' -Recurse -Force"
)
mkdir "%WEB_DIR%" >nul 2>&1
copy /y "%ZIP_NAME%" "%WEB_DIR%\%ZIP_NAME%" >nul
rem Inject version + zip name into the placeholder tokens of the template.
powershell -NoProfile -Command "((Get-Content -Raw 'index.html') -replace '__VERSION__','%VERSION%' -replace '__ZIP__','%ZIP_NAME%') | Set-Content -NoNewline -Encoding UTF8 '%WEB_DIR%\index.html'"
if not exist "%WEB_DIR%\index.html" (
    echo ERROR: failed to generate web\index.html.
    exit /b 1
)
rem Guard: after injection, no placeholder tokens may remain in web\index.html.
rem If one is left, the deployed page would show __VERSION__/__ZIP__ verbatim.
powershell -NoProfile -Command "if ((Get-Content -Raw '%WEB_DIR%\index.html') -match '__VERSION__|__ZIP__') { Write-Error 'placeholder not injected'; exit 1 }"
if errorlevel 1 (
    echo ERROR: web\index.html still contains __VERSION__ / __ZIP__ placeholders.
    exit /b 1
)
if not exist "%WEB_DIR%\%ZIP_NAME%" (
    echo ERROR: versioned zip not found in web\ after assembly.
    exit /b 1
)

rem ----------------------------------------------------------------
rem 7. convenience: pre-zip web\ into HFkiller_full_CF_upload.zip
rem ----------------------------------------------------------------
echo [7/7] Zipping CF upload package ...
if exist "%CF_UPLOAD%" del /q "%CF_UPLOAD%"
where tar >nul 2>nul
if %errorlevel%==0 (
    tar -a -c -f "%CF_UPLOAD%" -C "." "web"
) else (
    powershell -NoProfile -Command "Compress-Archive -Path 'web' -DestinationPath '%CF_UPLOAD%' -Force"
)
if not exist "%CF_UPLOAD%" (
    echo ERROR: %CF_UPLOAD% was not created.
    exit /b 1
)

echo.
echo ============================================================
echo  SUCCESS   version: %VERSION%
echo.
echo  Cloudflare Pages deploy folder : %WEB_DIR%\
echo      %WEB_DIR%\index.html
echo      %WEB_DIR%\%ZIP_NAME%
echo.
echo  Pre-zipped CF upload package   : %CF_UPLOAD%
echo  Standalone user download        : %ZIP_NAME%
echo ============================================================
endlocal
