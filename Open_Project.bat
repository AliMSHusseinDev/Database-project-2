@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
call Launch_Project.bat --open
set "result=%errorlevel%"
popd
exit /b %result%
