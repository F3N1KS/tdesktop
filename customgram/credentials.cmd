@echo off
setlocal
powershell.exe -NoProfile -File "%~dp0credentials.ps1"
if errorlevel 1 (
    pause
    exit /b 1
)
pause
