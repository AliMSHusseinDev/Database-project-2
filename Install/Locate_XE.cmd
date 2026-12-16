@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Look only at sockets of the service matched to the XE server home.
rem No restart, listener.ora edits, password prompt or database login.
set "report=%TEMP%\POS17-XE-Address.log"
if not defined listener exit /b 1
if not exist "%ps%" goto manual
"%ps%" -NoProfile -NoLogo -NonInteractive -Command ^
 "$ErrorActionPreference = 'Stop'; try {" ^
 "$svc = Get-CimInstance Win32_Service | Where-Object Name -eq $env:listener;" ^
 "if (!$svc -or $svc.State -ne 'Running' -or !$svc.ProcessId) { throw 'The matched XE listener is not running.' };" ^
 "$exe = (Get-Process -Id $svc.ProcessId).Path;" ^
 "if (!$exe -or $exe -ine (Join-Path $env:xeBin 'tnslsnr.exe')) { throw 'Could not verify XE listener process path.' };" ^
 "Write-Output ('XE listener: '+$svc.Name+' - RUNNING - PID '+$svc.ProcessId);" ^
 "$ports = @(Get-NetTCPConnection -OwningProcess $svc.ProcessId -State Listen -ErrorAction SilentlyContinue | Sort-Object LocalPort,LocalAddress);" ^
 "if (!$ports.Count) { throw 'No TCP listening address was found for this listener process.' };" ^
 "foreach ($p in $ports) { Write-Output ('TCP bind: '+$p.LocalAddress+' port '+$p.LocalPort) };" ^
 "$status = (& $env:ctl status 2>&1 | Out-String);" ^
 "foreach ($p in $ports) {" ^
 "$ip = $p.LocalAddress; $port = [int]$p.LocalPort;" ^
 "if ($port -ne 1521 -and $status -notmatch ('(?im)\(PROTOCOL=TCP\)[^\r\n]*\(PORT='+$port+'\)')) { continue };" ^
 "if ($ip -eq '0.0.0.0') { $ip = '127.0.0.1' }; if ($ip -eq '::') { $ip = '::1' };" ^
 "if ($ip -notmatch '^[0-9a-fA-F:.]+$') { continue };" ^
 "$address = '(ADDRESS=(PROTOCOL=TCP)(HOST='+$ip+')(PORT='+$port+'))';" ^
 "$lines = @(& $env:ctl services $address 2>&1); if ($LASTEXITCODE -ne 0) { continue };" ^
 "$q = [char]34; $ready = $false;" ^
 "for ($i = 0; $i -lt $lines.Count-1; $i++) {" ^
 "if ($lines[$i] -match ($q+'XEPDB1'+$q) -and $lines[$i+1] -match ($q+'XE'+$q+'.*\bREADY\b')) { $ready = $true; break } };" ^
 "if (!$ready) { continue };" ^
 "Write-Output 'XEPDB1 READY on XE. Use these SQL Developer settings:';" ^
 "Write-Output ('Hostname: '+$ip); Write-Output ('Port: '+$port); Write-Output 'Service name: XEPDB1';" ^
 "if ($env:makeProfile -eq 'yes') { try {" ^
 "$profileData = Get-Content -Raw -LiteralPath 'Install\POS-connections.json' | ConvertFrom-Json;" ^
 "$urlHost = $ip; if ($ip.Contains(':')) { $urlHost = '['+$ip+']' };" ^
 "foreach ($entry in $profileData.connections) {" ^
 "$entry.name += '_LOCAL'; $entry.info.hostname = $ip; $entry.info.port = [string]$port;" ^
 "$entry.info.customUrl = 'jdbc:oracle:thin:@//'+$urlHost+':'+$port+'/XEPDB1' };" ^
 "$file = Join-Path $pwd ('POS-XE-Local-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.json');" ^
 "[IO.File]::WriteAllText($file,($profileData | ConvertTo-Json -Depth 12));" ^
 "Write-Output ('Optional import: '+$file); Write-Output 'Use POS_USER1_LOCAL after import. Existing profiles were not edited.';" ^
 "} catch { Write-Output 'Could not save the import file. Use the settings above.' } };" ^
 "exit 18 };" ^
 "Write-Output 'No READY XEPDB1 service found at these XE listener addresses.'; exit 1" ^
 "} catch { Write-Output $_.Exception.Message; exit 1 }" >"%report%" 2>&1
set "result=%errorlevel%"
type "%report%"
if "%result%"=="18" exit /b 18
:manual
echo XE listener configuration and reported endpoints:
"%ctl%" status | findstr /I /C:"(PROTOCOL=tcp)" /C:"XEPDB1" /C:"TNS-" /C:"listener.ora"
exit /b 1
