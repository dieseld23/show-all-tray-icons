# Show All Tray Icons (Windows 11)

Keep **every** system tray (notification area) icon visible on the Windows 11 taskbar, including icons from apps you install later.

Windows 11 hides new tray icons in the `^` overflow menu by default, and the old *"Always show all icons and notifications on the taskbar"* checkbox no longer works on Windows 11 22H2 or later. This small tool brings that behavior back.

- ✅ No admin rights needed
- ✅ No window pops up (it runs fully hidden)
- ✅ Catches new apps automatically
- ✅ Plain PowerShell you can read in under a minute, with no binaries and no third-party software
- ✅ Uninstalls cleanly

---

## Why the built-in options don't work

| Option | What it actually does |
|---|---|
| **Settings → Personalization → Taskbar → Other system tray icons** (per-app toggles) | Works, but only for apps already listed. Every new app starts out **hidden**, so you have to toggle it on by hand. |
| **"Hide icon menu" → Off** | Only removes the `^` overflow button. Icons that aren't individually turned on stay hidden, and now you can't reach them at all. |
| Old Control Panel: *"Always show all icons…"* (`shell:::{05d7b0f4-2121-4eff-bf6b-ed3f69b894d9}`) | Removed / ignored since Windows 11 22H2. |

## How it works

Windows stores one registry key per tray icon:

```
HKEY_CURRENT_USER\Control Panel\NotifyIconSettings\<id>
    IsPromoted  (DWORD)   1 = show on taskbar, 0 = hide in overflow menu
```

When an app shows a tray icon for the first time, Windows creates its key with `IsPromoted = 0`, which hides the icon.

This tool installs a scheduled task that sets `IsPromoted = 1` on every key **at logon and every 5 minutes**. A newly installed app's icon moves onto the taskbar within a few minutes, with no input from you.

The task launches PowerShell through `conhost.exe --headless`, so **no console window ever flashes**. It doesn't use a VBScript launcher because Windows 11 is phasing VBScript out.

## Install

1. Download the repo: use **Code → Download ZIP** and extract it, or clone it:
   ```powershell
   git clone https://github.com/dieseld23/show-all-tray-icons.git
   cd show-all-tray-icons
   ```
2. Run the installer in a normal (non-admin) PowerShell window:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```

That's it. All of your current tray icons should appear on the taskbar right away.
If some still look hidden, restart Explorer:

```powershell
Stop-Process -Name explorer -Force
```

**Tip:** leave **Settings → Personalization → Taskbar → Other system tray icons → Hide icon menu** set to **On**. Then any icon the task hasn't caught yet can still be reached from the `^` menu.

### Options

```powershell
# Check every minute instead of every 5
powershell -ExecutionPolicy Bypass -File .\install.ps1 -IntervalMinutes 1

# Install the worker script somewhere else
powershell -ExecutionPolicy Bypass -File .\install.ps1 -InstallDir "C:\Tools\ShowAllTrayIcons"
```

Running `install.ps1` again updates the existing install. It doesn't create a duplicate task.

## Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

This removes the scheduled task and the installed script. Icons that are already showing stay visible. To hide any you don't want, use **Settings → Personalization → Taskbar → Other system tray icons**.

## Run it once without installing

To promote all current icons a single time and skip the background task:

```powershell
Get-ChildItem 'HKCU:\Control Panel\NotifyIconSettings' | ForEach-Object { Set-ItemProperty $_.PSPath -Name IsPromoted -Value 1 -Type DWord }
```

## What gets installed

| Item | Location |
|---|---|
| Worker script | `%LOCALAPPDATA%\ShowAllTrayIcons\ShowAllTrayIcons.ps1` |
| Scheduled task | Task Scheduler → `ShowAllTrayIcons` (runs as you, not elevated) |

The task only writes `IsPromoted` values under your own `HKCU\Control Panel\NotifyIconSettings`. It touches nothing else.

## FAQ

**Can I keep one specific icon hidden?**
Not while the task is running, because it promotes every icon. If you need exceptions, open an issue. An exclude list would be easy to add.

**Does it use any CPU?**
Barely. Each run reads a few dozen registry keys and only writes to the ones that changed. It finishes in well under a second.

**Which Windows versions does it support?**
It's built for Windows 11 22H2 and later, the versions that use `NotifyIconSettings`. Older Windows 10 builds still have the classic "Always show all icons" checkbox, so you don't need this tool there.

**Why do I need `-ExecutionPolicy Bypass`?**
Windows blocks downloaded `.ps1` files by default. The flag applies only to that single command. It doesn't change your system's execution policy.

## License

[MIT](LICENSE)
