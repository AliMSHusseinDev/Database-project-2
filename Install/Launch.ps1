param([switch]$OpenOnly)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
. "$PSScriptRoot\Connections.ps1"
try {
    $root = Split-Path $PSScriptRoot -Parent
    $sql = $env:sql
    if (!$sql -or $env:POS_PDB -notin 'XEPDB1') { throw 'Start with Open_Project.bat.' }
    if (!$OpenOnly) {
        & "$root\Verification\Run.ps1" -SqlPlus $sql -LogDirectory $env:TEMP
    }
    $notes = @()
    try {
        if (Get-Process sqldeveloper* -ErrorAction SilentlyContinue) { throw 'SQL Developer is open. Profile preserved.' }
        $profiles = @(Get-ChildItem "$env:APPDATA\SQL Developer\system*\o.jdeveloper.db.connection\connections.json" -File -ErrorAction SilentlyContinue)
        if ($profiles.Count -ne 1) { throw 'No unique desktop JSON profile.' }
        Add-PosConnections $profiles[0].FullName
    } catch { $notes += $_.Exception.Message; $notes += "If needed, import Install\$env:pos_json for $env:POS_PDB." }
    $status = if ($OpenOnly) { 'Project found. Data preserved.' } else { "$env:POS_PDB setup and tests passed." }
    $message = "$status Use POS_USER1 for the worksheet. Click OK to test the project login and open SQL Developer. It may ask for credentials."
    [void][Windows.Forms.MessageBox]::Show((@($message) + $notes -join "`r`n"),'Supermarket POS')
} catch {
    [void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'POS launcher failed')
    exit 1
}
