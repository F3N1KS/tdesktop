@echo off
setlocal
set "LC_ALL=C"
set "GIT_HTTP_LOW_SPEED_LIMIT=500"
set "GIT_HTTP_LOW_SPEED_TIME=120"
call "%~dp0env.cmd" || exit /b 1
python .agents\skills\process-inbox\scripts\workspace.py build-wait
call Telegram\build\prepare\win.bat silent
exit /b %errorlevel%
