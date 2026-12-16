@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Only service startup and registration may be retried, never project setup.
set "check=%TEMP%\POS17-Listener.log"
set "network=%TEMP%\POS17-Network.log"
set "auth=0"
echo Checking localhost:1521 before opening the project...
call :listen
if not errorlevel 1 goto database
if not defined listener goto noListener
set "service=%listener%"
call :startService
if errorlevel 1 goto serviceError
set /a attempts=0
:waitListener
timeout /t 2 /nobreak >nul
call :listen
if not errorlevel 1 goto database
set /a attempts+=1
if %attempts% LSS 20 goto waitListener
goto noListener

:database
set "service=%dbService%"
call :startService
if errorlevel 1 goto serviceError
set /a attempts=0
:prepare
set /a attempts+=1
"%sql%" -s -L /nolog @Install/Prepare_Oracle.sql <nul >"%network%" 2>&1
if errorlevel 1 goto checkFailure
findstr /L /C:"POS17 NETWORK CHECK PASSED XEPDB1" "%network%" >nul || goto failed
goto registration

:checkFailure
findstr /L /C:"POS17 OS LOGIN OK" "%network%" >nul
if not errorlevel 1 goto retryNetwork
findstr /L /C:"ORA-01017" /C:"ORA-01031" /C:"ORA-12638" /C:"ORA-12241" "%network%" >nul
if errorlevel 1 goto retryNetwork
echo Windows SYSDBA login unavailable. Checking XEPDB1 before asking for a password.
set "auth=17"
goto registration

:retryNetwork
findstr /L /C:"ORA-20140" /C:"ORA-01033" /C:"ORA-01034" /C:"ORA-12560" /C:"ORA-27101" /C:"ORA-01109" "%network%" >nul || goto failed
if %attempts% GEQ 30 goto failed
timeout /t 2 /nobreak >nul
goto prepare

:registration
echo Waiting for Oracle XE to register XEPDB1...
set /a attempts=0
:probe
set /a attempts+=1
call :listen
if errorlevel 1 goto noListener
findstr /I /L /C:"\"XEPDB1\"" "%check%" >nul && goto registered
if %attempts% GEQ 30 goto notRegistered
timeout /t 2 /nobreak >nul
goto probe

:registered
echo Oracle listener found XEPDB1 on localhost:1521.
exit /b %auth%

:listen
"%ctl%" services "%endpoint%" >"%check%" 2>&1
if errorlevel 1 exit /b 1
findstr /L /C:"TNS-12541" /C:"TNS-12535" "%check%" >nul && exit /b 1
exit /b 0

:startService
rem Use the numeric service state, independent of Windows display language.
"%sc%" query "%service%" | findstr /R /C:":  *1  *" >nul
if errorlevel 1 exit /b 0
echo Starting %service%...
"%sc%" start "%service%" >nul 2>&1
set "startCode=%errorlevel%"
if "%startCode%"=="0" exit /b 0
if "%startCode%"=="1056" exit /b 0
if not "%startCode%"=="5" exit /b 1
if not exist "%ps%" exit /b 1
echo Windows needs permission to start %service%.
"%ps%" -NoLogo -NoProfile -NonInteractive -Command "try { $s=$env:service; if ($s -notmatch '^Oracle[A-Za-z0-9_.-]+$') { exit 1 }; $p=Start-Process -FilePath ($env:SystemRoot + '\System32\sc.exe') -ArgumentList 'start',$s -Verb RunAs -Wait -PassThru -ErrorAction Stop; exit $p.ExitCode } catch { Write-Host $_.Exception.Message; exit 1 }"
set "startCode=%errorlevel%"
if "%startCode%"=="1056" exit /b 0
exit /b %startCode%

:serviceError
echo Windows could not start %service%. Code %startCode%.
echo Open services.msc and check that service. No project accounts were changed.
exit /b 1

:noListener
echo Cannot confirm an Oracle listener at localhost:1521. See the listener output below.
if defined listener echo Check %listener% in services.msc and confirm the listener address and port.
if not defined listener echo Check the XE TNSListener in services.msc. No other Oracle home was started.
echo No project accounts were changed. See "%check%".
type "%check%"
exit /b 1

:notRegistered
echo A listener answered, but XEPDB1 is not registered on localhost:1521.
echo Check OracleServiceXE and the listener port. No project accounts were changed.
echo See "%check%" and "%network%".
exit /b 1

:failed
echo Could not prepare Oracle XE. No project accounts were changed.
type "%network%"
echo See "%check%" and "%network%".
exit /b 1
