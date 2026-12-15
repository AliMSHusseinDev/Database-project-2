@echo off
rem Called inside the launcher's SETLOCAL. No system variables are changed.
set "LOCAL="
set "TWO_TASK="
set "NLS_LANG=AMERICAN_AMERICA.AL32UTF8"
set "log=%TEMP%\POS17-Setup.log"
set "ps=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "services=HKLM\SYSTEM\CurrentControlSet\Services"
set "xeFound="
set "freeFound="
set "sql="
set "dev="
set "dbImage="
set "ORACLE_HOME="
echo Supermarket POS - checking for Oracle XE or Free...
reg query "%services%\OracleServiceXE" /v ImagePath >nul 2>&1 && set "xeFound=yes"
reg query "%services%\OracleServiceFREE" /v ImagePath >nul 2>&1 && set "freeFound=yes"
if defined xeFound if defined freeFound goto both
if defined freeFound goto free
if defined xeFound goto xe
echo No local OracleServiceXE or OracleServiceFREE was found.
echo Check Windows Services. SQL Developer alone does not include a database.
exit /b 1

:both
echo Found both OracleServiceXE and OracleServiceFREE.
if /I "%~1"=="diagnose" (
    echo Run Open_Project.bat to select the project database.
    exit /b 1
)
choice /C XFQ /M "Choose the project database: X for XE, F for Free, Q to cancel"
if errorlevel 3 exit /b 1
if errorlevel 2 goto free
if errorlevel 1 goto xe
exit /b 1

:free
set "ORACLE_SID=FREE"
set "homeName=OraDB23Home1"
set "pos_json=POS-connections-FREE.json"
goto tools

:xe
set "ORACLE_SID=XE"
set "homeName=OraDB21Home1"
set "pos_json=POS-connections.json"

:tools
set "pos_pdb=%ORACLE_SID%PDB1"
set "dbService=OracleService%ORACLE_SID%"
set "listener=Oracle%homeName%TNSListener"
set "endpoint=(ADDRESS=(PROTOCOL=TCP)(HOST=localhost)(PORT=1521))"
echo Selected %dbService% - localhost:1521/%pos_pdb%
echo SQL Developer import file: Install\%pos_json%

rem Prefer the running service's Oracle home over another client on PATH.
for /f "tokens=2,*" %%A in ('reg query "%services%\%dbService%" /v ImagePath 2^>nul') do (
    if /I "%%A"=="REG_SZ" set "dbImage=%%B"
    if /I "%%A"=="REG_EXPAND_SZ" set "dbImage=%%B"
)
if not defined dbImage goto registry
set "dbImage=%dbImage:"=%"
for %%F in ("%dbImage%") do if exist "%%~dpFsqlplus.exe" set "sql=%%~dpFsqlplus.exe"
:registry
if not defined sql for /f "tokens=2,*" %%A in ('reg query "HKLM\SOFTWARE\ORACLE\KEY_%homeName%" /v ORACLE_HOME 2^>nul') do if exist "%%B\bin\sqlplus.exe" set "sql=%%B\bin\sqlplus.exe"
if not defined sql for %%F in (sqlplus.exe) do set "sql=%%~$PATH:F"
if not defined sql (
    echo SQL*Plus not found. Check the Oracle database installation.
    exit /b 1
)
for %%F in ("%sql%") do (
    set "ctl=%%~dpFlsnrctl.exe"
    set "PATH=%%~dpF;%PATH%"
)
if not exist "%ctl%" for %%F in (lsnrctl.exe) do set "ctl=%%~$PATH:F"
if not exist "%ctl%" (
    echo Cannot find lsnrctl.exe. Use the bin directory of the local Oracle server.
    exit /b 1
)
for %%F in (sqldeveloper.exe) do set "dev=%%~$PATH:F"
if defined dev exit /b 0
if defined SQLDEVELOPER_HOME if exist "%SQLDEVELOPER_HOME%\sqldeveloper.exe" set "dev=%SQLDEVELOPER_HOME%\sqldeveloper.exe"
for /d %%D in ("%SystemDrive%\sqldeveloper*" "%ProgramFiles%\sqldeveloper*" "%USERPROFILE%\sqldeveloper*" "%USERPROFILE%\Downloads\sqldeveloper*" "%USERPROFILE%\Desktop\sqldeveloper*" "%SystemDrive%\oracle\sqldeveloper*") do (
    if not defined dev if exist "%%~fD\sqldeveloper.exe" set "dev=%%~fD\sqldeveloper.exe"
    if not defined dev if exist "%%~fD\sqldeveloper\sqldeveloper.exe" set "dev=%%~fD\sqldeveloper\sqldeveloper.exe"
)
exit /b 0
