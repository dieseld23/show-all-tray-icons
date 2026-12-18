#Requires -Version 5.1
<#
.SYNOPSIS
    Removes the ShowAllTrayIcons scheduled task and its installed script.
    Icons that were already promoted stay visible; hide any you don't want in
    Settings > Personalization > Taskbar > Other system tray icons.

.PARAMETER InstallDir
    Folder used at install time. Default: %LOCALAPPDATA%\ShowAllTrayIcons
#>
param(
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'ShowAllTrayIcons')
)

$TaskName = 'ShowAllTrayIcons'

if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    Write-Host "Removed scheduled task '$TaskName'."
} else {
    Write-Host "Scheduled task '$TaskName' not found."
}

$target = Join-Path $InstallDir 'ShowAllTrayIcons.ps1'
if (Test-Path $target) {
    Remove-Item $target -Force
    if (-not (Get-ChildItem $InstallDir -Force)) { Remove-Item $InstallDir -Force }
    Write-Host "Removed $target"
}
