
@echo off
setlocal

set "ROOT=%~dp0"
set "PATH=%ROOT%node;%ROOT%git\bin;%PATH%"
set "PLAYWRIGHT_BROWSERS_PATH=%ROOT%browsers"

cd /d "%ROOT%tests"
call npx playwright test %*

pause
