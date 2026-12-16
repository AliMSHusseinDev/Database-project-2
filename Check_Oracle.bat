@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "report=%TEMP%\POS17-Check.log"
call :diagnose >"%report%" 2>&1
set "result=%errorlevel%"
type "%report%"
echo Report saved to "%report%".
pause
popd
exit /b %result%

:diagnose
echo Oracle XE diagnostics - no service starts or database changes
call Install\Find_Oracle.cmd diagnose
if errorlevel 1 exit /b 1
echo SQL*Plus and listener tools found.
"%sc%" query "%dbService%"
if defined listener "%sc%" query "%listener%"
"%sql%" -V
if defined dev (echo SQL Developer found.) else (echo SQL Developer not found in the usual folders.)
set "online=no"
set "makeProfile=no"
"%ctl%" status "%endpoint%"
"%ctl%" services "%endpoint%" | findstr /I /L /C:"\"XEPDB1\"" >nul && set "online=yes"
echo %pos_pdb% listed at localhost:1521: %online%
if "%online%"=="no" if defined listener call Install\Locate_XE.cmd
"%sql%" -s -L /nolog @Install/Inspect_Oracle.sql <nul
if errorlevel 1 (
    echo Inventory unavailable. For ORA-01017 or ORA-01031, use Open_Project.bat for a hidden SYS prompt.
    exit /b 1
)
if "%online%"=="no" exit /b 1
exit /b 0
