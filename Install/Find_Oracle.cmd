@echo off
rem Only use the server home registered for the local XE instance.
set "LOCAL="
set "TWO_TASK="
set "NLS_LANG=AMERICAN_AMERICA.AL32UTF8"
set "log=%TEMP%\POS17-Setup.log"
set "ps=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "services=HKLM\SYSTEM\CurrentControlSet\Services"
set "sc=%SystemRoot%\System32\sc.exe"
set "ORACLE_SID=XE"
set "pos_pdb=XEPDB1"
set "pos_json=POS-connections.json"
set "dbService=OracleServiceXE"
set "endpoint=(ADDRESS=(PROTOCOL=TCP)(HOST=localhost)(PORT=1521))"
set "listener="
set "matches=0"
set "dev="
set "dbImage="
set "ORACLE_HOME="
echo Supermarket POS - Oracle XE only - localhost:1521/XEPDB1
for /f "tokens=2,*" %%A in ('reg query "%services%\OracleServiceXE" /v ImagePath 2^>nul') do (
    if /I "%%A"=="REG_SZ" set "dbImage=%%B"
    if /I "%%A"=="REG_EXPAND_SZ" set "dbImage=%%B"
)
if not defined dbImage (
    echo Cannot find OracleServiceXE. This project requires Oracle Database 21c XE on this PC.
    echo SQL Developer alone does not install the XE database or listener.
    exit /b 1
)
rem ImagePath may be quoted, contain spaces and end with the instance name.
set "dbImage=%dbImage:"=%"
for %%F in ("%dbImage%") do set "xeBin=%%~dpF"
for %%F in ("%xeBin%..") do set "ORACLE_HOME=%%~fF"
set "sql=%xeBin%sqlplus.exe"
set "ctl=%xeBin%lsnrctl.exe"
if not exist "%sql%" goto missing
if not exist "%ctl%" goto missing
set "PATH=%xeBin%;%PATH%"
echo XE tools: "%xeBin%"
rem The Oracle home number is not always Home1. Do not start another home's listener.
for /f "delims=" %%K in ('reg query "%services%" 2^>nul ^| findstr /I /L "TNSListener"') do (
    for %%N in ("%%K") do call :candidate "%%~nxN"
)
if not "%matches%"=="1" set "listener="
if defined listener echo Matched XE listener: %listener%
if not defined listener echo No unique listener service matched this Oracle home. Checking the endpoint.
goto developer

:candidate
set "image="
for /f "tokens=2,*" %%A in ('reg query "%services%\%~1" /v ImagePath 2^>nul') do (
    if /I "%%A"=="REG_SZ" set "image=%%B"
    if /I "%%A"=="REG_EXPAND_SZ" set "image=%%B"
)
if not defined image exit /b 0
set "image=%image:"=%"
for %%F in ("%image%") do (
    if /I not "%%~dpF"=="%xeBin%" exit /b 0
    set "binary=%%~nxF"
)
for /f "tokens=1" %%F in ("%binary%") do if /I not "%%F"=="tnslsnr.exe" if /I not "%%F"=="tnslsnr" exit /b 0
set /a matches+=1 >nul
set "listener=%~1"
exit /b 0

:missing
echo Missing SQL*Plus or lsnrctl.exe in the XE bin folder "%xeBin%".
exit /b 1

:developer
for %%F in (sqldeveloper.exe) do set "dev=%%~$PATH:F"
if defined dev exit /b 0
if defined SQLDEVELOPER_HOME if exist "%SQLDEVELOPER_HOME%\sqldeveloper.exe" set "dev=%SQLDEVELOPER_HOME%\sqldeveloper.exe"
for /d %%D in ("%SystemDrive%\sqldeveloper*" "%ProgramFiles%\sqldeveloper*" "%USERPROFILE%\sqldeveloper*" "%USERPROFILE%\Downloads\sqldeveloper*" "%USERPROFILE%\Desktop\sqldeveloper*" "%SystemDrive%\oracle\sqldeveloper*") do (
    if not defined dev if exist "%%~fD\sqldeveloper.exe" set "dev=%%~fD\sqldeveloper.exe"
    if not defined dev if exist "%%~fD\sqldeveloper\sqldeveloper.exe" set "dev=%%~fD\sqldeveloper\sqldeveloper.exe"
)
exit /b 0
