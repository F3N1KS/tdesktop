@echo off
setlocal
set "LC_ALL=C"
set "SKIP_DUMPSYMS=1"
set "MSBUILDDISABLENODEREUSE=1"
set "GIT_HTTP_LOW_SPEED_LIMIT=500"
set "GIT_HTTP_LOW_SPEED_TIME=120"
call "%~dp0env.cmd" || exit /b 1
if not exist "%VCToolsInstallDir%bin\Hostx64\x64\1033\clui.dll" (
    echo FFmpeg requires the English MSVC language pack. See BUILD.md.
    exit /b 2
)
python .agents\skills\process-inbox\scripts\workspace.py build-wait
call Telegram\build\prepare\win.bat silent
exit /b %errorlevel%
