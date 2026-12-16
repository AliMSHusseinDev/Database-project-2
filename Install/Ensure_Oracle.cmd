@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Only service startup and registration may be retried, never project setup.
set "check=%TEMP%\POS17-Listener.log"
set "network=%TEMP%\POS17-Network.log"
set "auth=0"
set "makeProfile=no"
if /I "%~1"=="repair" set "makeProfile=yes"
echo Checking localhost:1521 before opening the project...
call :listen
if not errorlevel 1 goto database
if not defined listener goto noListener
set "service=%listener%"
call :startService
if errorlevel 1 goto serviceError
if "%serviceState%"=="RUNNING" goto alternate
set /a attempts=0
:waitListener
timeout /t 2 /nobreak >nul
call :listen
if not errorlevel 1 goto database
set /a attempts+=1
if %attempts% LSS 20 goto waitListener

:alternate
rem A running XE service may bind only to the PC address or another port.
set "service=%dbService%"
call :startService
if errorlevel 1 goto serviceError
call :listen
if not errorlevel 1 goto prepareDatabase
if not exist "Install\Locate_XE.cmd" goto noListener
echo Checking the actual local addresses of the XE listener...
call Install\Locate_XE.cmd
if "%errorlevel%"=="18" exit /b 18
goto noListener

:database
set "service=%dbService%"
call :startService
if errorlevel 1 goto serviceError
:prepareDatabase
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
rem Never interpret an unreadable state as RUNNING.
set "stateLog=%TEMP%\POS17-%service%.log"
set "serviceState="
"%sc%" query "%service%" >"%stateLog%" 2>&1
set "startCode=%errorlevel%"
if not "%startCode%"=="0" goto unknownState
findstr /R /C:":  *4  *" "%stateLog%" >nul && set "serviceState=RUNNING"
findstr /R /C:":  *2  *" "%stateLog%" >nul && set "serviceState=START_PENDING"
findstr /R /C:":  *1  *" "%stateLog%" >nul && set "serviceState=STOPPED"
if not defined serviceState goto unknownState
echo %service%: %serviceState%
if not "%serviceState%"=="STOPPED" exit /b 0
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

:unknownState
echo Cannot verify the state of %service%. No service was restarted.
type "%stateLog%"
if "%startCode%"=="0" set "startCode=1"
exit /b 1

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
if defined listener if exist "Install\Locate_XE.cmd" call Install\Locate_XE.cmd
if "%errorlevel%"=="18" exit /b 18
echo A listener answered, but XEPDB1 is not registered on localhost:1521.
echo Check OracleServiceXE and the listener port. No project accounts were changed.
echo See "%check%" and "%network%".
exit /b 1

:failed
echo Could not prepare Oracle XE. No project accounts were changed.
type "%network%"
echo See "%check%" and "%network%".
exit /b 1
