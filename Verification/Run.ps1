param([string]$SqlPlus = 'sqlplus', [string]$LogDirectory = $env:TEMP)
$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath (Split-Path $PSScriptRoot -Parent)
try {
    $env:ORACLE_SID = 'XE'
    $env:LOCAL = $null
    $env:TWO_TASK = $null
    $env:NLS_LANG = 'AMERICAN_AMERICA.AL32UTF8'
    $log = Join-Path $LogDirectory 'POS17-Setup.log'
    $result = @('@Full_Setup.sql','exit success rollback') | & $SqlPlus -s -L /nolog 2>&1
    $code = $LASTEXITCODE
    $result | Set-Content -LiteralPath $log -Encoding UTF8
    $output = $result -join "`n"
    if ($code -ne 0 -or $output -match 'SP2-|PLS-|ERROR at line|Warning: .*compilation errors') {
        throw "SQL setup failed. See $log"
    }
    foreach ($check in @('POS17 SQL SETUP PASSED','Verified 16 named objects','Verified INSERT and UPDATE',
                          'SINGLE ITEM','BULK PURCHASE','REGULAR','Omar Sami\s+2\s+32\.25','ORA-20005')) {
        if ($output -notmatch $check) { throw "Missing result $check. See $log" }
    }
    if ([regex]::Matches($output,'ORA-2000[1-4]:').Count -ne 9) { throw "Missing rejection test. See $log" }
    $sessions = & "$PSScriptRoot/Sessions.ps1" -SqlPlus $SqlPlus
    $sessions | Add-Content -LiteralPath $log -Encoding UTF8
    if ($sessions -notcontains 'POS17 SESSIONS PASSED') { throw 'Session tests incomplete.' }
    "POS17 verified. Results saved in $log"
} finally {
    Pop-Location
}
