# setup-tv-removal.ps1 - one-time setup (run as administrator; the tray starts it and Windows asks once).
# Creates two scheduled tasks that can turn the TV's monitor entry on and off without asking again,
# and switches the "Remove TV completely in desktop mode" option on in config.json.
param([string]$User = "$env:USERDOMAIN\$env:USERNAME")

$here = $PSScriptRoot
$log = Join-Path $here 'tv-device-log.txt'
function Log($m) { try { Add-Content -Path $log -Value ('[{0:yyyy-MM-dd HH:mm:ss}] setup: {1}' -f (Get-Date), $m) } catch {} }

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Log 'not elevated - nothing done'; exit 1 }

try {
    $vbs = Join-Path $here 'tv-device.vbs'
    foreach ($a in 'Enable', 'Disable') {
        $act = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument ('"{0}" {1}' -f $vbs, $a) -WorkingDirectory $here
        $pr = New-ScheduledTaskPrincipal -UserId $User -LogonType Interactive -RunLevel Highest
        $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 2)
        [void](Register-ScheduledTask -TaskName "DisplayModes-Tv$a" -Action $act -Principal $pr -Settings $set -Force)
        Log "task DisplayModes-Tv$a created for $User"
    }
    $cfgPath = Join-Path $here 'config.json'
    $cfg = Get-Content -Raw -Path $cfgPath | ConvertFrom-Json
    $cfg.tv | Add-Member -NotePropertyName detach -NotePropertyValue $true -Force
    $cfg | ConvertTo-Json -Depth 6 | Set-Content -Path $cfgPath -Encoding UTF8
    Log 'option turned on in config.json'
} catch { Log "failed: $_"; exit 2 }
