@echo off
setlocal
cd /d "%~dp0.." || exit /b 1
if /I "%~1"=="test" (
    set "APP=CustomGramTest"
) else if /I "%~1"=="personal" (
    set "APP=CustomGram"
) else (
    echo Use run.cmd test or run.cmd personal.
    exit /b 2
)
if not exist "out\Debug\%APP%.exe" (
    echo Missing out\Debug\%APP%.exe. Build this mode first.
    exit /b 1
)
if not exist "..\tmp" mkdir "..\tmp"
for %%I in ("..\tmp") do set "TEMP=%%~fI"
set "TMP=%TEMP%"
start "" /D "%CD%\out\Debug" "%CD%\out\Debug\%APP%.exe" -noupdate
exit /b %errorlevel%
