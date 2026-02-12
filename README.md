# Claude Tray Helper

An AutoHotkey v2 script that adds **double-click to show** behavior to the Claude desktop app's system tray icon.

By default, the Claude desktop app (Electron) only supports right-click → "Show App" from the system tray. This script detects a double-click on the Claude tray icon and brings the app window to the foreground.

## How It Works

The script monitors left-button clicks and checks whether a double-click occurred near the Claude tray icon's position. When detected, it re-launches `Claude.exe` — Electron's single-instance mechanism brings the existing window to the foreground rather than starting a second instance.

## Requirements

- Windows 10/11
- [AutoHotkey v2.0+](https://www.autohotkey.com/)
- Claude desktop app installed

## Installation

1. Install AutoHotkey v2 if you haven't already.
2. Download `claude-tray-doubleclick.ahk` to a folder of your choice.
3. Double-click the script to run it.
4. (Optional) To run on startup, place a shortcut to the script in `shell:startup`.

## Configuration

The script targets the **right-most position** in the system tray by default (coordinates 1737, 1055). If your Claude icon is in a different spot, create a `claude-tray-settings.ini` file next to the script:

```ini
[Position]
X=1737
Y=1055
```

Adjust the X and Y values to match your Claude icon's position. You can find the coordinates by hovering over the icon and checking with a screen coordinate tool, or by experimenting with values.

The `HitRadius` (default: 24 pixels) controls how close a click must be to the saved position to count as a Claude icon click.

## How Claude.exe Is Located

The script searches for the Claude executable in this order:

1. `%LOCALAPPDATA%\Programs\claude-desktop\Claude.exe`
2. `%ProgramFiles%\Claude\Claude.exe`
3. `%ProgramFiles(x86)%\Claude\Claude.exe`
4. WMI query from the running `Claude.exe` process

## Limitations

- The icon position is resolution- and DPI-dependent. If you change your display settings, you may need to update the coordinates.
- Windows 11's XAML-based system tray does not expose individual icon identities to accessibility APIs, which is why position-based matching is used.

## License

MIT
