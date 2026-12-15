@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "ORACLE_SID=XE"
set "LOCAL="
set "TWO_TASK="
set "NLS_LANG=AMERICAN_AMERICA.AL32UTF8"
set "log=%TEMP%\POS17-Setup.log"
set "ps=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
echo Supermarket POS - checking the local XE installation...
for %%F in (sqlplus.exe) do set "sql=%%~$PATH:F"
if not defined sql (
    for /f "tokens=2,*" %%A in ('reg query "HKLM\SOFTWARE\ORACLE\KEY_OraDB21Home1" /v ORACLE_HOME 2^>nul') do (
        if exist "%%B\bin\sqlplus.exe" set "sql=%%B\bin\sqlplus.exe"
    )
)
if not defined sql goto missing
for %%F in ("%sql%") do set "PATH=%%~dpF;%PATH%"

rem Pick one route before any database change. Never retry a failed rebuild.
if not exist "%ps%" goto direct
"%ps%" -NoLogo -NoProfile -NonInteractive -Command "$p=Get-ExecutionPolicy; if ($p -in 'AllSigned','Restricted','Undefined') {exit 2}; foreach ($f in 'Install/Launch.ps1','Install/Connections.ps1','Verification/Run.ps1','Verification/Sessions.ps1') {if (!(Test-Path -LiteralPath $f)) {exit 2}; if (Get-Item -LiteralPath $f -Stream Zone.Identifier -ErrorAction SilentlyContinue) {exit 2}}; exit 0"
if not "%errorlevel%"=="0" goto direct
"%ps%" -NoLogo -NoProfile -NonInteractive -STA -File ".\Install\Launch.ps1"
set "rc=%errorlevel%"
if not "%rc%"=="0" pause
goto done

:direct
echo Using SQL*Plus directly. No PowerShell scripts are required.
echo Rebuilding the verified project in XEPDB1 and running SQL tests...
"%sql%" -s -L /nolog @Full_Setup.sql <nul >"%log%" 2>&1
if not "%errorlevel%"=="0" goto failed
findstr /L /C:"SP2-" /C:"PLS-" /C:"ERROR at line" /C:"compilation errors" "%log%" >nul
if not "%errorlevel%"=="1" goto failed
for %%M in ("POS17 SQL SETUP PASSED" "Verified 16 named objects" "Verified INSERT and UPDATE" "SINGLE ITEM" "BULK PURCHASE" "REGULAR") do (
    findstr /L /C:%%M "%log%" >nul || goto failed
)
echo POS17 SQL setup passed. See "%log%"
echo Use POS_USER1. Import Install\POS-connections.json if needed.
echo Run the live blocking and deadlock demos separately in Tasks I and J.
set "rc=0"
for %%F in (sqldeveloper.exe) do set "dev=%%~$PATH:F"
if defined dev goto open
if defined SQLDEVELOPER_HOME if exist "%SQLDEVELOPER_HOME%\sqldeveloper.exe" set "dev=%SQLDEVELOPER_HOME%\sqldeveloper.exe"
for /d %%D in ("%SystemDrive%\sqldeveloper*" "%ProgramFiles%\sqldeveloper*" "%USERPROFILE%\sqldeveloper*" "%USERPROFILE%\Downloads\sqldeveloper*" "%USERPROFILE%\Desktop\sqldeveloper*" "%SystemDrive%\oracle\sqldeveloper*") do (
    if not defined dev if exist "%%~fD\sqldeveloper.exe" set "dev=%%~fD\sqldeveloper.exe"
    if not defined dev if exist "%%~fD\sqldeveloper\sqldeveloper.exe" set "dev=%%~fD\sqldeveloper\sqldeveloper.exe"
)
if not defined dev goto manual
:open
start "" "%dev%" "%CD%\Start_POS.sql" || goto manual
goto done

:manual
echo Open Start_POS.sql in Oracle SQL Developer and press F5 on POS_USER1.
pause
goto done

:missing
echo SQL*Plus was not found on PATH. Add the Oracle XE bin folder and retry.
echo No database changes were made.
set "rc=1"
pause
goto done

:failed
echo Setup stopped. Review "%log%" for details.
findstr /L /C:"ORA-" /C:"SP2-" /C:"PLS-" "%log%"
set "rc=1"
pause
:done
popd
exit /b %rc%
