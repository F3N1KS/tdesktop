@echo off
set "PSModulePath=%SystemRoot%\System32\WindowsPowerShell\v1.0\Modules;%ProgramFiles%\WindowsPowerShell\Modules"
for %%I in ("%~dp0..\..") do set "CGROOT=%%~fI"
if not exist "%CGROOT%\tmp" mkdir "%CGROOT%\tmp"
set "TEMP=%CGROOT%\tmp"
set "TMP=%TEMP%"
set "PIP_CACHE_DIR=%CGROOT%\cache\pip"
set "NUGET_PACKAGES=%CGROOT%\cache\nuget"
set "NUGET_HTTP_CACHE_PATH=%CGROOT%\cache\nuget-http"
set "RUSTUP_HOME=%CGROOT%\ThirdParty\rust\rustup"
set "CARGO_HOME=%CGROOT%\ThirdParty\rust\cargo"
set "CMAKE_BUILD_PARALLEL_LEVEL=3"
set "CARGO_BUILD_JOBS=3"
set "PATH=%CGROOT%\tools\Python310;%CGROOT%\tools\Python310\Scripts;%PATH%"
if exist "%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\git\cmd\git.exe" set "PATH=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\git\cmd;%PATH%"
cd /d "%CGROOT%\tdesktop" || exit /b 1
call "%CGROOT%\tools\VS2026\VC\Auxiliary\Build\vcvars64.bat" 10.0.26100.0 -vcvars_ver=14.44 || exit /b 1
if not "%Platform%"=="x64" exit /b 1
if not "%VCToolsVersion:~0,5%"=="14.44" exit /b 1
set "VSLANG=1033"
git --version || exit /b 1
python -V || exit /b 1
cmake --version || exit /b 1
ninja --version || exit /b 1
echo MSVC %VCToolsVersion% SDK %WindowsSDKVersion%
exit /b 0
