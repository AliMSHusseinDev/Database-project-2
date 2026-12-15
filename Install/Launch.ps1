param([switch]$OpenOnly)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
. "$PSScriptRoot\Connections.ps1"
try {
    $root = Split-Path $PSScriptRoot -Parent
    $sql = (Get-Command sqlplus.exe).Source
    if (!$OpenOnly) {
        & "$root\Verification\Run.ps1" -SqlPlus $sql -LogDirectory $env:TEMP
    }
    $notes = @()
    try {
        if (Get-Process sqldeveloper* -ErrorAction SilentlyContinue) { throw 'SQL Developer is open. Profile preserved.' }
        $profiles = @(Get-ChildItem "$env:APPDATA\SQL Developer\system*\o.jdeveloper.db.connection\connections.json" -File -ErrorAction SilentlyContinue)
        if ($profiles.Count -ne 1) { throw 'No unique desktop JSON profile. Import Install\POS-connections.json.' }
        Add-PosConnections $profiles[0].FullName
    } catch { $notes += $_.Exception.Message }
    $status = if ($OpenOnly) { 'Project ready. Data preserved.' } else { 'XE setup and tests passed.' }
    $message = "$status Use POS_USER1 for the worksheet. Click OK to open SQL Developer. It may ask for credentials."
    [void][Windows.Forms.MessageBox]::Show((@($message) + $notes -join "`r`n"),'Supermarket POS')
} catch {
    [void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'POS launcher failed')
    exit 1
}
