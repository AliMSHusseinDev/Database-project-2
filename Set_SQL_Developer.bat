@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Standalone file association helper. Never connects to Oracle or executes SQL.
set "dev="
set "file="
set "ps=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "reg=%SystemRoot%\System32\reg.exe"
set "id=POS17.OracleSQLDeveloper"
set "classes=HKCU\Software\Classes"
set "app=Software\POS17\SQLDeveloper"
set "choice=HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.sql\UserChoice"
if /I "%~1"=="--open" set "file=%~dp0Start_POS.sql"
if /I "%~x1"==".sql" set "file=%~f1"
if /I "%~nx1"=="sqldeveloper.exe" if exist "%~f1" set "dev=%~f1"
if not defined dev if defined SQLDEVELOPER_HOME if exist "%SQLDEVELOPER_HOME%\sqldeveloper.exe" set "dev=%SQLDEVELOPER_HOME%\sqldeveloper.exe"
if not defined dev for /f "tokens=2,*" %%A in ('reg query "HKCU\%app%" /v Executable 2^>nul') do if exist "%%B" set "dev=%%B"
if not defined dev for %%F in (sqldeveloper.exe) do set "dev=%%~$PATH:F"
if defined dev goto found
for /d %%D in ("%SystemDrive%\sqldeveloper*" "%ProgramFiles%\sqldeveloper*" "%USERPROFILE%\sqldeveloper*" "%USERPROFILE%\Downloads\sqldeveloper*" "%USERPROFILE%\Desktop\sqldeveloper*" "%SystemDrive%\oracle\sqldeveloper*") do (
    if not defined dev if exist "%%~fD\sqldeveloper.exe" set "dev=%%~fD\sqldeveloper.exe"
    if not defined dev if exist "%%~fD\sqldeveloper\sqldeveloper.exe" set "dev=%%~fD\sqldeveloper\sqldeveloper.exe"
)
if defined dev goto found
if not exist "%ps%" goto missing
echo Select Oracle SQL Developer's sqldeveloper.exe if asked.
for /f "delims=" %%D in ('powershell.exe -NoProfile -STA -Command "$p=Get-Process sqldeveloper* -ErrorAction SilentlyContinue; foreach($proc in $p){if(!$proc.Path){continue}; $d=Split-Path $proc.Path; for($i=0;$i -lt 3 -and $d;$i++){ $exe=Join-Path $d 'sqldeveloper.exe'; if(Test-Path -LiteralPath $exe){$exe; exit}; $d=Split-Path $d }}; Add-Type -AssemblyName System.Windows.Forms; $dlg=New-Object Windows.Forms.OpenFileDialog; $dlg.Title='Select Oracle SQL Developer'; $dlg.Filter='Oracle SQL Developer|sqldeveloper.exe'; if($dlg.ShowDialog() -eq 'OK'){$dlg.FileName}"') do set "dev=%%D"
:found
if not defined dev goto missing
if not exist "%dev%" goto missing
for %%D in ("%dev%") do if /I not "%%~nxD"=="sqldeveloper.exe" goto missing
if /I "%~x1"==".sql" goto open

rem Register one per-user application. Windows owns the protected UserChoice.
echo Oracle SQL Developer: "%dev%"
"%reg%" add "%classes%\%id%" /ve /d "Oracle SQL script" /f >nul || goto manual
"%reg%" add "%classes%\%id%\Application" /v ApplicationName /d "Oracle SQL Developer" /f >nul || goto manual
"%reg%" add "%classes%\%id%\DefaultIcon" /ve /d "\"%dev%\",0" /f >nul || goto manual
"%reg%" add "%classes%\%id%\shell\open\command" /ve /d "\"%dev%\" \"%%1\"" /f >nul || goto manual
"%reg%" add "HKCU\%app%" /v Executable /d "%dev%" /f >nul || goto manual
"%reg%" add "HKCU\%app%\Capabilities" /v ApplicationName /d "Oracle SQL Developer" /f >nul || goto manual
"%reg%" add "HKCU\%app%\Capabilities" /v ApplicationDescription /d "Open SQL worksheets in Oracle SQL Developer" /f >nul || goto manual
"%reg%" add "HKCU\%app%\Capabilities\FileAssociations" /v .sql /d "%id%" /f >nul || goto manual
"%reg%" add "HKCU\Software\RegisteredApplications" /v "%id%" /d "%app%\Capabilities" /f >nul || goto manual
"%reg%" add "%classes%\.sql\OpenWithProgids" /v "%id%" /t REG_NONE /f >nul || goto manual
"%reg%" add "%classes%\.sql" /ve /d "%id%" /f >nul || goto manual
if not exist "%ps%" goto fallback
"%ps%" -NoProfile -NonInteractive -Command "try { Add-Type -Namespace Pos -Name Shell -MemberDefinition '[System.Runtime.InteropServices.DllImport(\"shell32.dll\")] public static extern void SHChangeNotify(int e, uint f, System.IntPtr a, System.IntPtr b); [System.Runtime.InteropServices.DllImport(\"shlwapi.dll\", CharSet=System.Runtime.InteropServices.CharSet.Unicode)] public static extern int AssocQueryString(uint flags, uint query, string ext, string verb, System.Text.StringBuilder result, ref uint length);' -ErrorAction Stop; [Pos.Shell]::SHChangeNotify(0x08000000,0,[IntPtr]::Zero,[IntPtr]::Zero); $buf=New-Object Text.StringBuilder 32768; [uint32]$n=$buf.Capacity; if([Pos.Shell]::AssocQueryString(0,2,'.sql','open',$buf,[ref]$n) -eq 0 -and $buf.ToString() -ieq $env:dev){exit 17}; exit 16 } catch {exit 1}"
if "%errorlevel%"=="17" goto confirmed
if "%errorlevel%"=="16" goto choose
:fallback
for /f "tokens=2,*" %%A in ('reg query "%choice%" /v ProgId 2^>nul') do if /I "%%A"=="REG_SZ" if /I not "%%B"=="%id%" if /I not "%%B"=="Applications\sqldeveloper.exe" goto choose
echo Registered Oracle SQL Developer. Double-click a .sql file to check.
goto finish
:confirmed
echo Windows reports Oracle SQL Developer as the default for .sql.
goto finish

:choose
echo Windows requires your choice. Choose Oracle SQL Developer for .sql and click Set default.
start "" "ms-settings:defaultapps?registeredAppUser=POS17.OracleSQLDeveloper"
:manual
echo Or right-click any .sql file, choose Open with, Choose another app, then Always.
echo If Oracle is missing, browse to "%dev%".
pause
goto open

:finish
if not defined file pause
:open
if not defined file exit /b 0
if not exist "%file%" exit /b 1
start "" "%dev%" "%file%" || exit /b 1
exit /b 0

:missing
echo Locate sqldeveloper.exe and drag it onto Set_SQL_Developer.bat.
pause
exit /b 1
