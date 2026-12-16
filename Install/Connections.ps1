# Import metadata only. SQL Developer owns its password store.
function Get-PosConnections {
    if ($env:POS_PDB -cne 'XEPDB1') { throw 'Only XEPDB1 is supported.' }
    $file = Join-Path $PSScriptRoot 'POS-connections.json'
    $entries = ([IO.File]::ReadAllText($file) | ConvertFrom-Json).connections
    if ($entries.Count -ne 4) { throw 'Incomplete POS connection file.' }
    foreach ($entry in $entries) {
        if ($entry.name -notin 'POS_USER1','POS_USER2','POS_MANAGER','POS_DBA' -or
            $entry.info.serviceName -cne $env:POS_PDB -or
            $entry.info.customUrl -cne "jdbc:oracle:thin:@//localhost:1521/$env:POS_PDB" -or
            $entry.type -cne 'jdbc' -or $entry.info.subtype -cne 'oraJDBC') {
            throw 'Invalid POS connection definition.'
        }
        $entry
    }
}
function Add-PosConnections([string]$Path) {
    $original = [IO.File]::ReadAllText($Path)
    $data = $original | ConvertFrom-Json
    if ($data.connections -isnot [array]) { throw 'Unknown SQL Developer profile format.' }
    $changed = $false
    foreach ($entry in Get-PosConnections) {
        $old = @($data.connections | Where-Object { $_.name -eq $entry.name })
        if ($old.Count) {
            foreach ($key in 'user','role','hostname','port','OracleConnectionType','driver') {
                if ($old.Count -ne 1 -or $old[0].info.$key -ne $entry.info.$key) {
                    throw "Existing connection conflicts with $($entry.name). Profile preserved."
                }
            }
            # Repair only the missing provider in matching earlier demo imports.
            $info = $old[0].info
            if ($old[0].type -cne 'jdbc' -or ($info.subtype -and $info.subtype -cne 'oraJDBC')) {
                throw "Existing provider conflicts with $($entry.name). Profile preserved."
            }
            # Recognize the former local demo only for a one-way migration.
            # A fresh definition never transfers a saved login to a different database.
            if ($info.serviceName -eq 'FREEPDB1' -and
                $info.customUrl -eq 'jdbc:oracle:thin:@//localhost:1521/FREEPDB1') {
                $old[0].info = $entry.info
                $changed = $true
                continue
            }
            if ($info.serviceName -ne $entry.info.serviceName -or $info.customUrl -ne $entry.info.customUrl) {
                throw "Existing service conflicts with $($entry.name). Profile preserved."
            }
            if (!$info.subtype) {
                $info | Add-Member -NotePropertyName subtype -NotePropertyValue 'oraJDBC' -Force
                $changed = $true
            }
        } else {
            $data.connections += $entry
            $changed = $true
        }
    }
    if (!$changed) { return }
    $temp = "$Path.$([guid]::NewGuid()).tmp"
    $backup = "$Path.$([guid]::NewGuid()).bak"
    try {
        [IO.File]::WriteAllText($temp, ($data | ConvertTo-Json -Depth 100))
        $check = [IO.File]::ReadAllText($temp) | ConvertFrom-Json
        if ($check.connections.Count -ne $data.connections.Count -or [IO.File]::ReadAllText($Path) -cne $original) {
            throw 'Connection profile changed while preparing the update.'
        }
        [IO.File]::Replace($temp,$Path,$backup)
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}
