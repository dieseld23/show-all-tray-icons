# ShowAllTrayIcons.ps1
# Marks every notification-area (system tray) icon Windows knows about as
# "show on taskbar" by setting IsPromoted = 1 under
#   HKCU:\Control Panel\NotifyIconSettings\<id>
# Only touches entries that are not already promoted, so it is cheap to run often.

$root = 'HKCU:\Control Panel\NotifyIconSettings'
if (-not (Test-Path $root)) { return }

Get-ChildItem $root | ForEach-Object {
    $current = (Get-ItemProperty $_.PSPath -Name IsPromoted -ErrorAction SilentlyContinue).IsPromoted
    if ($current -ne 1) {
        Set-ItemProperty $_.PSPath -Name IsPromoted -Value 1 -Type DWord
    }
}
