
@echo off
setlocal

:: Set up paths relative to this script's location
set "ROOT=%~dp0"
set "PATH=%ROOT%node;%ROOT%git\bin;%PATH%"
set "PLAYWRIGHT_BROWSERS_PATH=%ROOT%browsers"

:: Launch Git Bash in the tests/cmic_test directory
start "" /D "%ROOT%tests\cmic_test" "%ROOT%git\bin\bash.exe" --login -i
