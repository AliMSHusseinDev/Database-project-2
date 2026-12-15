@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Called from Launch_Project.bat before choosing the setup route.
set "check=%TEMP%\POS17-Listener.log"
set "network=%TEMP%\POS17-Network.log"
set "sc=%SystemRoot%\System32\sc.exe"
echo Checking the Oracle listener at localhost:1521...
"%ctl%" services "%endpoint%" >"%check%" 2>&1
findstr /L /C:"TNS-12541" "%check%" >nul
if not errorlevel 1 call :StartService %listener%
call :StartService %dbService%

rem Wait only for startup. Never retry a failed project installation.
set "auth=0"
set /a attempts=0
:prepare
set /a attempts+=1
"%sql%" -s -L /nolog @Install/Prepare_Oracle.sql <nul >"%network%" 2>&1
if errorlevel 1 goto checkFailure
findstr /L /C:"POS17 NETWORK CHECK PASSED %pos_pdb%" "%network%" >nul || goto failed
goto registration

:checkFailure
rem Fall back only before OS login. The listener must still list the selected PDB.
findstr /L /C:"POS17 OS LOGIN OK" "%network%" >nul
if not errorlevel 1 goto retryNetwork
findstr /L /C:"ORA-01017" /C:"ORA-01031" /C:"ORA-12638" /C:"ORA-12241" "%network%" >nul
if errorlevel 1 goto retryNetwork
echo Local Windows SYSDBA login unavailable. No project accounts were changed.
set "auth=17"
goto registration

:retryNetwork
findstr /L /C:"ORA-20140" /C:"ORA-01033" /C:"ORA-01034" /C:"ORA-12560" /C:"ORA-27101" /C:"ORA-01109" "%network%" >nul || goto failed
if %attempts% GEQ 15 goto failed
timeout /t 2 /nobreak >nul
goto prepare

:registration
echo Waiting for %pos_pdb% to register...
set /a attempts=0
:probe
set /a attempts+=1
"%ctl%" services "%endpoint%" >"%check%" 2>&1
if errorlevel 1 goto retry
findstr /I /R /C:"\<%pos_pdb%\>" "%check%" >nul || goto retry
echo Oracle listener found %pos_pdb% on localhost:1521.
exit /b %auth%

:retry
if %attempts% GEQ 30 goto failed
timeout /t 2 /nobreak >nul
goto probe

:StartService
rem Only start a known local Oracle service that Windows reports as stopped.
"%sc%" query "%~1" | findstr /R /C:":  *1  *STOPPED" >nul || exit /b 0
echo Starting %~1...
"%sc%" start "%~1" >nul
if not "%errorlevel%"=="5" exit /b 0
if not exist "%ps%" exit /b 0
echo Windows may ask for permission to start %~1.
"%ps%" -NoLogo -NoProfile -Command "Start-Process -FilePath ($env:SystemRoot + '\System32\sc.exe') -ArgumentList 'start','%~1' -Verb RunAs -Wait -ErrorAction Stop"
exit /b 0

:failed
echo Cannot confirm localhost:1521/%pos_pdb%. No project accounts were changed.
type "%network%"
"%ctl%" services "%endpoint%" >"%check%" 2>&1
findstr /L /C:"TNS-" "%check%"
echo If your listener has another name, start that Oracle TNSListener.
echo Check %dbService% and %listener% in Windows Services.
echo See "%check%" and "%network%".
exit /b 1
