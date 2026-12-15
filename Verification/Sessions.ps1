# Drive three SQL*Plus sessions with the same files used in class.
param([string]$SqlPlus = 'sqlplus', [ValidateSet('XEPDB1','FREEPDB1')][string]$Pdb = $env:POS_PDB)
if (!$Pdb) { throw 'Pass the verified PDB to the session tests.' }
$ErrorActionPreference = 'Stop'
$clients = @()
function Start-Session($login) {
    $p = New-Object System.Diagnostics.Process
    $p.StartInfo.FileName = $SqlPlus
    $p.StartInfo.Arguments = '-s -L /nolog'
    $p.StartInfo.WorkingDirectory = (Get-Location).Path
    $p.StartInfo.UseShellExecute = $false
    $p.StartInfo.CreateNoWindow = $true
    $p.StartInfo.RedirectStandardInput = $true
    $p.StartInfo.RedirectStandardOutput = $true
    [void]$p.Start()
    $script:clients += $p
    $p.StandardInput.WriteLine("whenever sqlerror exit failure rollback")
    $p.StandardInput.WriteLine("whenever oserror exit failure rollback")
    $p.StandardInput.WriteLine("set echo off verify off autocommit off sqlblanklines on")
    $p.StandardInput.WriteLine("@Install/Demo.sql")
    $p.StandardInput.WriteLine("connect ${login}@localhost:1521/$Pdb")
    $p.StandardInput.WriteLine("set feedback 1")
    return $p
}
function Send-Step($p,$command) {
    $p.StandardInput.WriteLine($command)
    $p.StandardInput.WriteLine("prompt END_POS_STEP")
    $p.StandardInput.Flush()
}
function Read-Step($p) {
    $lines = @()
    do {
        $read = $p.StandardOutput.ReadLineAsync()
        if (!$read.Wait(20000)) { throw 'Timed out waiting for Oracle.' }
        $line = $read.Result
        if ($null -eq $line) { throw "Session ended: $lines" }
        if ($line -match 'SP2-|ORA-(?!00060)') { throw $line }
        if ($line -match 'END_POS_STEP') { break }
        $lines += $line
    } while ($true)
    $lines -join "`n"
}
function Step($p,$command) {
    Send-Step $p $command
    Read-Step $p
}
function Wait-Lock($module) {
    for ($i=0; $i -lt 60; $i++) {
        $state = Step $m "select 'POS_WAIT' as result from v`$session where module='$module' and blocking_session_status='VALID' and event='enq: TX - row lock contention';"
        if ($state -match 'POS_WAIT') { return }
        Start-Sleep -Milliseconds 150
    }
    throw "Row lock was not observed for $module."
}
function Check-End($task) {
    $result = Step $m "@Tasks/$task/07_Verify_Results.sql"
    $result
    if ([regex]::Matches($result,'FINISHED').Count -ne 2) { throw 'Open or missing session.' }
    Step $a "@Tasks/$task/08_Verify_Data.sql"
}
try {
    $a = Start-Session 'user1/"&owner_pw"'
    $b = Start-Session 'user2/"&entry_pw"'
    $m = Start-Session 'manager_user/"&manager_pw"'
    Step $a '@Tasks/I_Blocking/01_Prepare_Test.sql'
    Step $a '@Tasks/I_Blocking/02_User1_Lock_Row.sql'
    Send-Step $b '@Tasks/I_Blocking/03_User2_Waiting.sql'
    Wait-Lock 'POS_I_B'
    $locks = Step $m '@Tasks/I_Blocking/04_Manager_Show_Blocking.sql'
    $locks
    if ($locks -notmatch 'BLOCKER\s+USER1' -or $locks -notmatch 'WAITER\s+USER2') { throw 'Wrong blocking pair.' }
    Step $a '@Tasks/I_Blocking/05_User1_Release_Lock.sql'
    $resumed = Read-Step $b
    $resumed
    if ($resumed -notmatch '1 row updated') { throw 'Waiting update did not complete.' }
    Step $b '@Tasks/I_Blocking/06_User2_Finish.sql'
    Check-End 'I_Blocking'

    Step $a '@Tasks/J_Deadlock/01_Prepare_Test.sql'
    Step $a '@Tasks/J_Deadlock/02_User1_Lock_Purchase.sql'
    Step $b '@Tasks/J_Deadlock/03_User2_Lock_Product.sql'
    # Either victim must roll back immediately to release the surviving session.
    Step $a 'whenever sqlerror continue rollback'
    Step $b 'whenever sqlerror continue rollback'
    Send-Step $a '@Tasks/J_Deadlock/04_User1_Request_Product.sql'
    Wait-Lock 'POS_J_A'
    Send-Step $b '@Tasks/J_Deadlock/05_User2_Request_Purchase.sql'
    $result = (Read-Step $a) + (Read-Step $b)
    $result
    if ([regex]::Matches($result,'ORA-00060').Count -ne 1) { throw 'Expected one deadlock.' }
    Step $a '@Tasks/J_Deadlock/06A_User1_Rollback.sql'
    Step $b '@Tasks/J_Deadlock/06B_User2_Rollback.sql'
    Check-End 'J_Deadlock'
    Step $a '@Tasks/B_Tables_Constraints_Data/10_Verify_Setup.sql'
    Step $a '@Verification/Results.sql'
    'POS17 SESSIONS PASSED'
} finally {
    foreach ($p in $clients) {
        try {
            if (!$p.HasExited) { $p.StandardInput.WriteLine('exit success rollback'); $p.StandardInput.Close() }
        } catch { Write-Warning 'Session closed early.' }
    }
    foreach ($p in $clients) {
        if (!$p.WaitForExit(5000)) { $p.Kill() }
        $p.Dispose()
    }
}
