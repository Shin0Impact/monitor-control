# tv-device.ps1 - turns the TV's monitor entry on or off in Windows (like Disable device in Device Manager).
# Needs administrator rights, so it is only run through the scheduled tasks that setup-tv-removal.ps1 creates.
param([ValidateSet('Enable', 'Disable')][string]$Action = 'Enable')

$here = $PSScriptRoot
$log = Join-Path $here 'tv-device-log.txt'
function Log($m) {
    try {
        if ((Test-Path $log) -and ((Get-Item $log).Length -gt 30000)) { Remove-Item $log -ErrorAction SilentlyContinue }
        Add-Content -Path $log -Value ('[{0:yyyy-MM-dd HH:mm:ss}] {1}' -f (Get-Date), $m)
    } catch {}
}

try {
    $cfg = Get-Content -Raw -Path (Join-Path $here 'config.json') | ConvertFrom-Json
    $ids = @($cfg.monitors | Where-Object { $_.role -eq 'tv' } | ForEach-Object { $_.id })
    if ($ids.Count -eq 0) { Log "${Action}: no TV screen in config.json"; exit 0 }
    foreach ($id in $ids) {
        $devs = @(Get-PnpDevice -Class Monitor -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like "DISPLAY\$id\*" })
        if ($devs.Count -eq 0) { Log "$Action ${id}: no monitor entry found"; continue }
        foreach ($d in $devs) {
            try {
                if ($Action -eq 'Disable') { Disable-PnpDevice -InstanceId $d.InstanceId -Confirm:$false -ErrorAction Stop }
                else { Enable-PnpDevice -InstanceId $d.InstanceId -Confirm:$false -ErrorAction Stop }
                Log "$Action $($d.InstanceId): ok"
            } catch { Log "$Action $($d.InstanceId): $($_.Exception.Message)" }
        }
    }
} catch { Log "$Action failed: $_"; exit 1 }
