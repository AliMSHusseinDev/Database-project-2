@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "rc=1"
echo Oracle XE listener repair - no project installation or reset.
if not exist "Install\Find_Oracle.cmd" goto missing
if not exist "Install\Ensure_Oracle.cmd" goto missing
if not exist "Install\Prepare_Oracle.sql" goto missing
call Install\Find_Oracle.cmd
if errorlevel 1 goto done
call Install\Ensure_Oracle.cmd
if "%errorlevel%"=="17" goto registered
if errorlevel 1 goto done
echo The local XE database opened XEPDB1 or confirmed it was open.
:registered
echo XEPDB1 is listed at localhost:1521. No project accounts were changed.
echo In SQL Developer use POS_USER1 with Service name XEPDB1 and click Test.
set "rc=0"
goto done
:missing
echo Extract the entire ZIP, including the Install folder, before running this file.
:done
pause
popd
exit /b %rc%
