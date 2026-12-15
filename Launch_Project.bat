@echo off
setlocal
pushd "%~dp0" || exit /b 1
powershell.exe -NoLogo -NoProfile -NonInteractive -STA -File ".\Install\Launch.ps1"
set "rc=%errorlevel%"
if not "%rc%"=="0" pause
popd
exit /b %rc%
