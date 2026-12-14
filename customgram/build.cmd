@echo off
setlocal
set "CL_MPCount=2"
set "MSBUILDDISABLENODEREUSE=1"
call "%~dp0env.cmd" || exit /b 1
set "MODE=%~1"
if /I "%MODE%"=="test" (
    set "TEST_API=ON"
    set "APP=CustomGramTest"
) else if /I "%MODE%"=="personal" (
    set "TEST_API=OFF"
    set "APP=CustomGram"
    if not exist "%CGROOT%\private\customgram_api.h" (
        echo No API credentials. Run customgram\credentials.cmd first.
        exit /b 2
    )
) else (
    echo Use build.cmd test or build.cmd personal.
    exit /b 2
)
if not exist "%CGROOT%\Libraries\win64\cache_keys\tdesktop_rust" (
    echo Dependencies incomplete. Run customgram\prepare.cmd first.
    exit /b 3
)
cd Telegram || exit /b 1
python ..\.agents\skills\process-inbox\scripts\workspace.py build-wait
call configure.bat x64 -DTDESKTOP_API_TEST=%TEST_API% -DCUSTOMGRAM_MAIN_JOBS=3 -DCUSTOMGRAM_LOW_MEMORY=ON -DDESKTOP_APP_ENABLE_LTO=OFF || exit /b 1
cd .. || exit /b 1
python .agents\skills\process-inbox\scripts\workspace.py build-wait
cmake --build out --config Debug --target Telegram --parallel 2 || exit /b 1
if not exist "out\Debug\%APP%.exe" exit /b 1
echo Built %CD%\out\Debug\%APP%.exe
exit /b 0
