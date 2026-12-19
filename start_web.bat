@echo off
setlocal
cd /d "%~dp0"
chcp 65001 >nul
call build.bat --no-pause
if errorlevel 1 goto failed
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0start_web.ps1" %*
if errorlevel 1 goto failed
exit /b 0
:failed
echo Unable to start. Read the error messages above.
pause
exit /b 1
