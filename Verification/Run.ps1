param([string]$SqlPlus = 'sqlplus', [string]$LogDirectory = $env:TEMP)
$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath (Split-Path $PSScriptRoot -Parent)
try {
    $env:LOCAL = $null
    $env:TWO_TASK = $null
    $env:NLS_LANG = 'AMERICAN_AMERICA.AL32UTF8'
    $log = Join-Path $LogDirectory 'POS17-Setup.log'
    $commands = @()
    if ($env:POS_PDB) {
        if ($env:POS_PDB -notin 'XEPDB1','FREEPDB1') { throw 'Unsupported PDB.' }
        # Reject a mismatched local instance before any setup DDL.
        $commands += @('whenever sqlerror exit failure rollback','connect / as sysdba',
            'begin', "  if sys_context('USERENV','CDB_NAME')||'PDB1' <> '$env:POS_PDB' then",
            "    raise_application_error(-20100,'Unexpected local database.');",
            '  end if;', 'end;', '/')
    }
    $commands += '@Full_Setup.sql','exit success rollback'
    $result = $commands | & $SqlPlus -s -L /nolog 2>&1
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
    if ($output -notmatch '(?m)^POS17 TARGET (XEPDB1|FREEPDB1)\s*$') { throw 'Missing verified PDB.' }
    $target = $Matches[1]
    if ($env:POS_PDB -and $target -ne $env:POS_PDB) { throw 'Unexpected setup target.' }
    $sessions = & "$PSScriptRoot/Sessions.ps1" -SqlPlus $SqlPlus -Pdb $target
    $sessions | Add-Content -LiteralPath $log -Encoding UTF8
    if ($sessions -notcontains 'POS17 SESSIONS PASSED') { throw 'Session tests incomplete.' }
    "POS17 verified. Results saved in $log"
} finally {
    Pop-Location
}
