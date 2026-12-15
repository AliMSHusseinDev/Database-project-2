@echo off
rem Set paths for the caller without changing Windows settings.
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
if not defined sql (
    echo Oracle XE tools not found. See Start_Here_AR.html for Oracle XE 21c installation.
    exit /b 1
)
for %%F in ("%sql%") do set "PATH=%%~dpF;%PATH%"

set "endpoint=(ADDRESS=(PROTOCOL=TCP)(HOST=localhost)(PORT=1521))"
for %%F in ("%sql%") do set "ctl=%%~dpFlsnrctl.exe"
if not exist "%ctl%" for %%F in (lsnrctl.exe) do set "ctl=%%~$PATH:F"
if not exist "%ctl%" (
    echo Cannot find lsnrctl.exe. Use the bin directory of the local Oracle XE server.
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
