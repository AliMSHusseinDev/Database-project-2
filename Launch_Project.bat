@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "mode=install"
if /I "%~1"=="--open" set "mode=open"
if not exist "Install\Find_Oracle.cmd" goto incomplete
if not exist "Install\Ensure_Oracle.cmd" goto incomplete
if not exist "Install\Validate_DBA.sql" goto incomplete
if not exist "Install\Check_Login.sql" goto incomplete
if not exist "Install\Reset.sql" goto incomplete
if not exist "Full_Setup.sql" goto incomplete
if not exist "Start_POS.sql" goto incomplete
call Install\Find_Oracle.cmd
if errorlevel 1 goto help
if not exist "Install\%pos_json%" goto incomplete
set "option="
call Install\Ensure_Oracle.cmd
if "%errorlevel%"=="18" goto alternateAddress
if "%errorlevel%"=="17" goto passwordLogin
if errorlevel 1 goto help

if "%mode%"=="open" (
    "%sql%" -s -L /nolog @Install/Inspect_Oracle.sql <nul >"%TEMP%\POS17-Inventory.log" 2>&1
    if errorlevel 1 goto inventoryError
    type "%TEMP%\POS17-Inventory.log"
    findstr /X /C:"POS17 READY" "%TEMP%\POS17-Inventory.log" >nul && set "option=-OpenOnly"
    if not defined option (
        findstr /X /C:"POS17 EMPTY" /C:"POS17 INTERRUPTED" "%TEMP%\POS17-Inventory.log" >nul || goto existing
        echo Preparing the demo for first use.
    )
)

:desktop
rem Never retry a failed rebuild or run setup twice.

if not exist "%ps%" goto direct
"%ps%" -NoLogo -NoProfile -NonInteractive -Command "$p=Get-ExecutionPolicy; if ($p -in 'AllSigned','Restricted','Undefined') {exit 2}; foreach ($f in 'Install/Launch.ps1','Install/Connections.ps1','Verification/Run.ps1','Verification/Sessions.ps1') {if (!(Test-Path -LiteralPath $f)) {exit 2}; if (Get-Item -LiteralPath $f -Stream Zone.Identifier -ErrorAction SilentlyContinue) {exit 2}}; exit 0"
if not "%errorlevel%"=="0" goto direct
"%ps%" -NoLogo -NoProfile -NonInteractive -STA -File ".\Install\Launch.ps1" %option%
set "rc=%errorlevel%"
if "%rc%"=="0" goto open
pause
goto done

:passwordLogin
rem SQL*Plus owns the hidden prompt. No password goes through cmd or its arguments.
echo Use SYS for this computer, not USER1 or your Windows password.
"%sql%" -L /nolog @Install/Password_Login.sql %mode%
set "dbResult=%errorlevel%"
if "%dbResult%"=="21" goto existing
if "%dbResult%"=="20" (
    set "option=-OpenOnly"
    goto desktop
)
if "%dbResult%"=="22" (
    set "log=%CD%\POS17-Setup.log"
    set "option=-OpenOnly"
    goto verifyLog
)
echo Oracle could not complete the operation. Read the Oracle error above.
echo If you saw ORA-01017 at the password prompt, check the SYS password for this %ORACLE_SID% installation.
echo If setup started, see POS17-Setup.log in the project folder.
echo Do not send or share the password.
set "rc=1"
pause
goto done

:direct
if defined option goto browse
echo Using SQL*Plus directly. No PowerShell scripts are required.
echo Rebuilding the verified project in %pos_pdb% and running SQL tests...
"%sql%" -s -L /nolog @Full_Setup.sql <nul >"%log%" 2>&1
if not "%errorlevel%"=="0" goto failed
:verifyLog
findstr /L /C:"SP2-" /C:"PLS-" /C:"ERROR at line" /C:"compilation errors" "%log%" >nul
if not "%errorlevel%"=="1" goto failed
for %%M in ("POS17 TARGET %pos_pdb%" "POS17 SQL SETUP PASSED" "Verified 16 named objects" "Verified INSERT and UPDATE" "SINGLE ITEM" "BULK PURCHASE" "REGULAR") do (
    findstr /L /C:%%M "%log%" >nul || goto failed
)
echo POS17 SQL setup passed. See "%log%"
echo Run the live blocking and deadlock demos separately in Tasks I and J.
if defined option goto desktop
:browse
echo Use POS_USER1. Import Install\%pos_json% if needed.
set "rc=0"
:open
rem Confirm an actual network login, even when inventory used a local OS connection.
"%sql%" -s -L /nolog @Install/Check_Login.sql <nul >"%TEMP%\POS17-Login.log" 2>&1
if errorlevel 1 goto loginFailed
findstr /X /C:"POS17 USER1 CONNECTED TO XEPDB1" "%TEMP%\POS17-Login.log" >nul || goto loginFailed
echo Verified POS_USER1 on localhost:1521/XEPDB1.
call Set_SQL_Developer.bat --open
if errorlevel 1 goto manual
goto done

:alternateAddress
echo Setup stopped before any project changes. The installer requires localhost:1521.
echo For an existing demo use the settings above or run Repair_XE.bat for a separate import file.
set "rc=1"
pause
goto done

:loginFailed
echo Cannot confirm POS_USER1 on localhost:1521/XEPDB1. No rebuild will be retried.
type "%TEMP%\POS17-Login.log"
echo Run Check_Oracle.bat for a read-only listener report.
goto help

:manual
if exist "%CD%\Start_Here_AR.html" start "" "%CD%\Start_Here_AR.html"
if not exist "%CD%\Start_Here_AR.html" echo Extract the complete ZIP before launching.
echo Open Start_POS.sql in Oracle SQL Developer and press F5 on POS_USER1.
pause
goto done

:inventoryError
findstr /L /C:"ORA-01017" /C:"ORA-01031" /C:"ORA-12638" /C:"ORA-12241" "%TEMP%\POS17-Inventory.log" >nul && goto passwordLogin
type "%TEMP%\POS17-Inventory.log"
goto help

:incomplete
echo Missing project files. Extract the complete ZIP to a new folder.
goto help

:existing
echo Existing accounts need review. No demo data was changed.
echo For a deliberate clean rebuild of this demo only, use Launch_Project.bat.
:help
if exist "%CD%\Start_Here_AR.html" start "" "%CD%\Start_Here_AR.html"
if not exist "%CD%\Start_Here_AR.html" echo Extract the complete ZIP before launching.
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
