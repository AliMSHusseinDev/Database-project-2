param([switch]$OpenOnly)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
. "$PSScriptRoot\Connections.ps1"
function Find-Developer {
    $exe = Get-Command sqldeveloper.exe -ErrorAction SilentlyContinue
    if ($exe) { return $exe.Source }
    foreach ($root in @($env:SQLDEVELOPER_HOME,"$env:SystemDrive\sqldeveloper",
                         "$env:ProgramFiles\sqldeveloper","$env:USERPROFILE\sqldeveloper",
                         "$env:USERPROFILE\Downloads\sqldeveloper*","$env:USERPROFILE\Desktop\sqldeveloper*",
                         "$env:SystemDrive\oracle\sqldeveloper*")) {
        if (!$root) { continue }
        foreach ($file in 'sqldeveloper.exe','sqldeveloper\sqldeveloper.exe') {
            $match = Get-Item "$root\$file" -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($match) { return $match.FullName }
        }
    }
    $dialog = New-Object Windows.Forms.OpenFileDialog
    $dialog.Title = 'Locate Oracle SQL Developer'
    $dialog.Filter = 'Oracle SQL Developer|sqldeveloper.exe'
    if ($dialog.ShowDialog() -eq 'OK') { return $dialog.FileName }
    throw 'Oracle SQL Developer was not located.'
}
function Register-SqlFile($exe) {
    $classes = 'HKCU:\Software\Classes'
    $id = 'POS17.OracleSQLDeveloper'
    $open = "$classes\$id\shell\open\command"
    New-Item $open -Force | Out-Null
    Set-Item $open -Value ('"{0}" "%1"' -f $exe)
    $sql = "$classes\.sql"
    if (!(Test-Path $sql)) { New-Item $sql | Out-Null }
    $list = "$sql\OpenWithProgids"
    if (!(Test-Path $list)) { New-Item $list | Out-Null }
    New-ItemProperty $list -Name $id -Value '' -PropertyType String -Force | Out-Null
    Set-Item $sql -Value $id
    $choice = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.sql\UserChoice' -ErrorAction SilentlyContinue
    if ($choice.ProgId -and $choice.ProgId -ne $id) {
        Start-Process 'ms-settings:defaultapps'
        return 'Windows has a protected default. Select Oracle SQL Developer for .sql in Default apps.'
    }
}
try {
    $root = Split-Path $PSScriptRoot -Parent
    $dev = if ($env:dev -and (Test-Path -LiteralPath $env:dev -PathType Leaf) -and
               (Split-Path $env:dev -Leaf) -eq 'sqldeveloper.exe') { $env:dev } else { Find-Developer }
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
    try { $notes += Register-SqlFile $dev } catch { $notes += $_.Exception.Message }
    Start-Process -FilePath $dev -ArgumentList ('"{0}\Start_POS.sql"' -f $root) -WorkingDirectory $root
    $status = if ($OpenOnly) { 'Existing project opened. Data preserved.' } else { 'XE setup and tests passed.' }
    $message = "$status Use POS_USER1 for the worksheet. SQL Developer may ask for credentials."
    [void][Windows.Forms.MessageBox]::Show((@($message) + $notes -join "`r`n"),'Supermarket POS')
} catch {
    [void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'POS launcher failed')
    exit 1
}
