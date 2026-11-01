@echo off
setlocal
cd /d "%~dp0"
echo Starte automatisierten Build-Prozess fuer MSFS Radio Panel...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1" %*
if %ERRORLEVEL% neq 0 (
    echo.
    echo [FEHLER] Build fehlgeschlagen mit Exit-Code %ERRORLEVEL%.
    pause
    exit /b %ERRORLEVEL%
)
echo.
pause
