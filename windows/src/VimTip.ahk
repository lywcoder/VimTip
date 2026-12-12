#Requires AutoHotkey v2.0
#SingleInstance Off
#MaxThreadsPerHotkey 1
#MaxThreadsBuffer false
;@Ahk2Exe-SetName VimTip
;@Ahk2Exe-SetDescription VimTip 键位与输入法助手
;@Ahk2Exe-SetVersion 1.2.0.0
DetectHiddenWindows True
Suspend(true)
global CapsCtrlDown := false, SuppressShiftHud := false, KeyboardActionSerial := 0
global Pref := Defaults(), Panel := 0, Ui := {}, LastEvent := "等待按键", LastContext := "轻点 CapsLock 或 Shift，即可查看识别结果。"
global SettingsDir := A_AppData "\VimTip", SettingsFile := SettingsDir "\settings.ini"
global StartupDir := A_Startup, LegacyScript := EnvGet("USERPROFILE") "\config.ahk"
global PausePending := false
if (A_Args.Length >= 1 && A_Args[1] = "--self-test") {
    if (A_Args.Length != 2)
        ExitApp(2)
    SelfTest(A_Args[2])
    ExitApp(0)
}
openMessage := DllCall("RegisterWindowMessage", "str", "VimTip.OpenSettings.1", "uint")
instanceLock := DllCall("CreateMutex", "ptr", 0, "int", 0, "str", "Local\VimTip.Input.1", "ptr")
if !instanceLock
    ExitApp(1)
if A_LastError = 183 {
    if !(A_Args.Length && A_Args[1] = "--tray") {
        if h := WinWait("VimTip.Engine.1 ahk_class AutoHotkey", , 3)
            PostMessage(openMessage, 0, 0, , "ahk_id " h)
    }
    ExitApp()
}
if !ResolveRunningLegacy()
    ExitApp()
LoadPrefs()
InstallKeybdHook()
InstallMouseHook()
SetCapsLockState()
SetCapsLockState "Off"
SetStoreCapsLockMode false
OnExit(CleanupKeyboard)
A_HotkeyInterval := 0
Suspend(false)
MakeTray()
OnMessage(0x1A, OnSystemTheme)
OnMessage(openMessage, OpenExistingPanel)
WinSetTitle("VimTip.Engine.1", "ahk_id " A_ScriptHwnd)
if !(A_Args.Length && A_Args[1] = "--tray")
    OpenPanel()
return

OpenExistingPanel(*) {
    OpenPanel()
    WinActivate("ahk_id " Panel.Hwnd)
    return 0
}

#Include Core.ahk
#Include Hud.ahk
#Include Settings.ahk
#Include Startup.ahk
#Include Panel.ahk
#Include SelfTest.ahk

#Include Widgets.ahk
