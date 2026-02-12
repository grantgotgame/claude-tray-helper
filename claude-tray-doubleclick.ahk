#Requires AutoHotkey v2.0
#SingleInstance Force

; ============================================================
; Claude Tray Double-Click → Show App
; ============================================================
; Double-click the Claude system tray icon to show the app.
;
; The icon position defaults to (1737, 1055) — the right-most
; slot in the system tray. To override, create a file called
; claude-tray-settings.ini next to this script:
;
;   [Position]
;   X=1737
;   Y=1055
;
; Requirements: AutoHotkey v2.0+
; To auto-start: place a shortcut in shell:startup
; ============================================================

SetTitleMatchMode 2
Persistent

global HitRadius := 24  ; pixels — how close the click must be

; --- Icon position: hardcoded default, INI override ---
global SettingsFile := A_ScriptDir "\claude-tray-settings.ini"
global ClaudeIconX := 1737
global ClaudeIconY := 1055
LoadSettings()

; --- Tray menu ---
TraySetIcon("shell32.dll", 3)
A_IconTip := "Claude Tray Double-Click Helper"

A_TrayMenu.Delete()
A_TrayMenu.Add("Test (show Claude now)", (*) => ShowClaude())
A_TrayMenu.Add()
A_TrayMenu.Add("Exit", (*) => ExitApp())

ToolTip("Claude helper running.`nIcon position: " ClaudeIconX ", " ClaudeIconY)
SetTimer(() => ToolTip(), -3000)

; ---- Double-click detection ----
~LButton::
{
    global ClaudeIconX, ClaudeIconY, HitRadius

    isDbl := (A_PriorHotkey = "~LButton" && A_TimeSincePriorHotkey < DllCall("GetDoubleClickTime"))

    if !isDbl
        return

    MouseGetPos(&mx, &my)
    dist := Sqrt((mx - ClaudeIconX) ** 2 + (my - ClaudeIconY) ** 2)

    if (dist > HitRadius)
        return
    if !ProcessExist("Claude.exe")
        return

    ShowClaude()
}

; ============================================================
; Settings (optional INI override)
; ============================================================
LoadSettings()
{
    global ClaudeIconX, ClaudeIconY, SettingsFile
    if !FileExist(SettingsFile)
        return
    try {
        x := IniRead(SettingsFile, "Position", "X", "")
        y := IniRead(SettingsFile, "Position", "Y", "")
        if (x != "" && y != "")
        {
            ClaudeIconX := Integer(x)
            ClaudeIconY := Integer(y)
        }
    }
}

; ============================================================
; Show the Claude app
; ============================================================
ShowClaude()
{
    static lastCall := 0
    now := A_TickCount
    if (now - lastCall < 1000)
        return
    lastCall := now

    ; Re-launch Claude.exe — Electron single-instance apps
    ; show the existing window when launched again
    claudePath := FindClaudePath()

    if (claudePath != "")
    {
        try {
            Run(claudePath)
            return
        }
    }

    ; Fallback: right-click tray icon → Show App
    try {
        global ClaudeIconX, ClaudeIconY
        MouseGetPos(&ox, &oy)
        Click(ClaudeIconX, ClaudeIconY, "Right")
        Sleep(400)
        if WinWait("ahk_class #32768",, 2)
            Send("{Down}{Enter}")
        MouseMove(ox, oy)
    }
}

FindClaudePath()
{
    localAppData := EnvGet("LOCALAPPDATA")
    locations := [
        localAppData "\Programs\claude-desktop\Claude.exe",
        A_ProgramFiles "\Claude\Claude.exe",
        A_ProgramFiles " (x86)\Claude\Claude.exe"
    ]

    for path in locations
    {
        if FileExist(path)
            return path
    }

    try {
        pid := ProcessExist("Claude.exe")
        if pid
        {
            for proc in ComObjGet("winmgmts:").ExecQuery(
                "SELECT ExecutablePath FROM Win32_Process WHERE ProcessId=" pid)
            {
                if (proc.ExecutablePath != "")
                    return proc.ExecutablePath
            }
        }
    }

    return ""
}
