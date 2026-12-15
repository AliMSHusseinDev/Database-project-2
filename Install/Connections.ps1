# Import metadata only. SQL Developer owns its password store.
function Get-PosConnections {
    foreach ($name in 'USER1','USER2','MANAGER','DBA') {
        $user = switch ($name) {
            'DBA' { 'SYS' }
            'MANAGER' { 'MANAGER_USER' }
            default { $name }
        }
        $role = if ($name -eq 'DBA') { 'SYSDBA' } else { 'default' }
        [pscustomobject]@{
            name = "POS_$name"
            type = 'jdbc'
            info = [ordered]@{
                user=$user; role=$role; hostname='localhost'; port='1521'
                serviceName='XEPDB1'; OracleConnectionType='BASIC'
                RaptorConnectionType='Oracle'; oraDriverType='thin'
                driver='oracle.jdbc.OracleDriver'; SavePassword='false'
                customUrl='jdbc:oracle:thin:@//localhost:1521/XEPDB1'
            }
        }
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
            foreach ($key in 'user','role','hostname','port','serviceName','customUrl') {
                if ($old.Count -ne 1 -or $old[0].info.$key -ne $entry.info[$key]) {
                    throw "Existing connection conflicts with $($entry.name). Profile preserved."
                }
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
