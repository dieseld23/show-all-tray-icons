#Requires -Version 5.1
<#
.SYNOPSIS
    Installs a hidden scheduled task that keeps every system tray icon visible on the Windows 11 taskbar.

.PARAMETER IntervalMinutes
    How often the task re-checks for new tray icons. Default: 5.

.PARAMETER InstallDir
    Where the worker script is copied. Default: %LOCALAPPDATA%\ShowAllTrayIcons

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -IntervalMinutes 1
#>
param(
    [ValidateRange(1, 1440)]
    [int]$IntervalMinutes = 5,
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'ShowAllTrayIcons')
)

$ErrorActionPreference = 'Stop'
$TaskName = 'ShowAllTrayIcons'
$source   = Join-Path $PSScriptRoot 'ShowAllTrayIcons.ps1'

if (-not (Test-Path $source)) {
    throw "ShowAllTrayIcons.ps1 not found next to install.ps1 ($PSScriptRoot)."
}

# 1. Copy the worker script to a stable location
New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
$target = Join-Path $InstallDir 'ShowAllTrayIcons.ps1'
Copy-Item $source $target -Force
Write-Host "Copied worker script to $target"

# 2. Register the scheduled task.
#    conhost.exe --headless runs PowerShell with no console window at all
#    (no flash), without relying on VBScript, which Windows 11 is phasing out.
$psArgs  = "--headless powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"$target`""
$action  = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument $psArgs
$user    = "$env:USERDOMAIN\$env:USERNAME"
$atLogon = New-ScheduledTaskTrigger -AtLogOn -User $user
$repeat  = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes $IntervalMinutes)
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -ExecutionTimeLimit (New-TimeSpan -Minutes 2) -MultipleInstances IgnoreNew
$principal = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Limited

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $atLogon, $repeat `
    -Settings $settings -Principal $principal `
    -Description 'Keeps every system tray icon visible on the taskbar (github.com/dieseld23/show-all-tray-icons).' `
    -Force | Out-Null
Write-Host "Registered scheduled task '$TaskName' (at logon + every $IntervalMinutes min)."

# 3. Run it once now
Start-ScheduledTask -TaskName $TaskName
Write-Host "Done. All current tray icons should now be on the taskbar."
Write-Host "If some still look hidden, restart Explorer:  Stop-Process -Name explorer -Force"
