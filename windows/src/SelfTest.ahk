Check(ok, name) {
    if !ok
        throw Error(name)
}

SelfTest(root) {
    global StartupDir, SettingsDir, SettingsFile, LegacyScript
    Suspend(true)
    if FileExist(root)
        ExitApp(3)
    DirCreate(root)
    ; Shell links expand short names such as RUNNER~1 to the full path.
    length := DllCall("GetLongPathNameW", "str", root, "ptr", 0, "uint", 0, "uint")
    if length {
        full := Buffer(length * 2)
        if DllCall("GetLongPathNameW", "str", root, "ptr", full, "uint", length, "uint")
            root := StrGet(full)
    }
    logFile := root "\result.txt"
    try {
        StartupDir := root "\Startup"
        SettingsDir := root "\Prefs"
        SettingsFile := SettingsDir "\settings.ini"
        LegacyScript := root "\config.ahk"
        DirCreate(StartupDir)
        LoadPrefs()
        Check(Pref.TapMs = 260 && Pref.HudMs = 650, "默认值")
        MakeTray()
        OpenPanel()
        Check(WinExist("ahk_id " Panel.Hwnd), "设置窗口")
        CheckSwitchControls()
        CheckInsetFields()
        CheckThemes()
        CaptureReviewPages()
        Ui.Tap.Value := "200"
        Ui.Hud.Value := "430"
        Ui.EscEn.Value := 0
        ApplyClick()
        LoadPrefs()
        Check(Pref.TapMs = 200 && Pref.HudMs = 430 && !Pref.EscEnglish, "设置落盘和重新读取")
        Ui.Tap.Value := "5"
        ApplyClick()
        Check(Pref.TapMs = 200, "越界输入")
        ResetClick()
        Check(Ui.Tap.Value = 260 && Pref.TapMs = 200, "恢复默认值草稿")
        IniWrite("malformed", SettingsFile, "Options", "HudMs")
        LoadPrefs()
        Check(Pref.HudMs = 650 && Pref.TapMs = 200, "损坏设置回退")
        Check(CapsAction(false, true, 260, 260) = "轻点 CapsLock", "短按边界")
        Check(CapsAction(false, true, 261, 260) = "长按 CapsLock", "长按边界")
        Check(CapsAction(false, false, 145, 260) = "Ctrl 组合", "快速组合优先")
        Check(CapsAction(true, true, 30, 260) = "Ctrl 组合", "实体修饰键优先")
        ReportAction("测试动作", Panel.Hwnd, 145, "测试")
        Check(InStr(Ui.Event.Text, "145 ms") && InStr(Ui.Context.Text, ".exe"), "事件显示")
        focusBefore := DllCall("user32\GetForegroundWindow", "Ptr")
        Preview("中")
        windows := WinGetList("VimTip · 屏幕提示 ahk_pid " DllCall("GetCurrentProcessId"))
        Check(windows.Length = MonitorGetCount(), "每屏一个 HUD")
        for hwnd in windows
            Check(DllCall("IsWindowVisible", "Ptr", hwnd), "HUD 可见")
        Check(DllCall("user32\GetForegroundWindow", "Ptr") = focusBefore, "HUD 保留焦点")
        Sleep 700
        for hwnd in windows
            Check(!DllCall("IsWindowVisible", "Ptr", hwnd), "HUD 定时隐藏")
        InstallKeybdHook()
        InstallMouseHook()
        ToggleMapping()
        Check(!A_IsSuspended, "恢复映射")
        ToggleMapping()
        Sleep 100
        Check(A_IsSuspended, "等待释放后暂停")
        Panel.Hide()
        OpenPanel()
        FileAppend("; fixture", LegacyScript)
        oldPath := StartupDir "\config.ahk - 快捷方式.lnk"
        FileCreateShortcut(LegacyScript, oldPath)
        Check(ReadLink(oldPath).Target = LegacyScript, "测试快捷方式目标：" ReadLink(oldPath).Target " / " LegacyScript)
        SetStartup(true, false)
        Check(IsOurLink(OwnLink()) && FileExist(BackupLink()) && !FileExist(oldPath), "启动项迁移")
        shortcut := ReadLink(OwnLink())
        Check(InStr(shortcut.Args, "--tray"), "静默启动参数")
        SetStartup(false)
        Check(!FileExist(OwnLink()) && FileExist(BackupLink()), "关闭自启")
        SetStartup(true, false)
        RestoreLegacy()
        Check(FileExist(oldPath) && !FileExist(OwnLink()) && !FileExist(BackupLink()), "旧启动项还原")
        FileCreateShortcut(LegacyScript, OwnLink())
        rejected := false
        try SetStartup(false)
        catch
            rejected := true
        Check(rejected && FileExist(OwnLink()), "保护同名快捷方式")
        FileAppend("PASS: theme roundtrip, drafts, scale bounds, field hit tests, padding focus, text selection and replacement, settings GUI, apply, validation, defaults, persistence, HUD, event view, tray, startup migration, disable, restore, collision guard.", logFile, "UTF-8")
    } catch as err {
        FileAppend("FAIL: " err.Message " at " err.File ":" err.Line "`n" err.Stack, logFile, "UTF-8")
        ExitApp(1)
    }
}

CheckSwitchControls() {
    for page, controls in [[Ui.TapEn, Ui.EscEn], [Ui.Ime, Ui.Caps], [Ui.Logon]] {
        SelectSettingsPage(page)
        for control in controls {
            initial := control.Value
            ; Mouse down/up inside the label, beyond the switch graphic.
            point := (UiPx(18) << 16) | UiPx(98)
            SendMessage(0x201, 1, point, control)
            SendMessage(0x202, 0, point, control)
            Sleep 50
            Check(control.Value != initial, "文字点击：" control.Text)
            if page = 3
                Check(IsOurLink(OwnLink()), "自启开关立即创建快捷方式")
            control.Focus()
            SendMessage(0x100, 0x20, 1, control)
            SendMessage(0x101, 0x20, 0xC0000001, control)
            Sleep 50
            Check(control.Value = initial, "空格切换：" control.Text)
            if page = 3
                Check(!FileExist(OwnLink()), "自启开关立即移除快捷方式")
        }
    }
    ControlClick(Ui.Nav[2])
    Sleep 50
    Check(Ui.Page = 2 && Ui.Ime.Visible && !Ui.Test.Visible, "点击导航切换页面")
    WinActivate("ahk_id " Panel.Hwnd)
    Ui.Nav[2].Focus()
    Send("{Up}")
    Sleep 100
    Check(Ui.Page = 1 && Ui.Test.Visible && !Ui.Ime.Visible, "方向键切换导航")
    SelectSettingsPage(1)
}


CheckThemes() {
    for dpi in [120, 144, 192] {
        w := 1920*96/dpi, h := 1040*96/dpi
        scale := PanelScale(w,h)
        Check(940*scale <= w-24 && 596*scale <= h-48, "缩放边界 " dpi)
    }
    Ui.Tap.Value := 243
    ShowDraft()
    Check(InStr(Ui.Note.Text, "未保存"), "草稿提示")
    ChangeAppearance()
    LoadPrefs()
    Check(Pref.Theme = 1 && Ui.Light && Ui.Tap.Value = 243 && Pref.TapMs = 260, "切换浅色时保留草稿")
    Ui.Tap.Value := 260
    ShowDraft()
    folder := EnvGet("VIMTIP_REVIEW_OUTPUT")
    if folder {
        DirCreate(folder)
        Ui.Nav[1].Focus()
        Sleep 200
        CaptureSettingsBmp(folder "\light.bmp")
    }
    ChangeAppearance()
    Check(Pref.Theme = 2, "跟随系统")
    ChangeAppearance()
    Check(Pref.Theme = 0 && !Ui.Light, "恢复深色")
}

HitTestField(x, y) {
    point := Buffer(8)
    NumPut("int", Round(x*A_ScreenDPI/96), "int", Round(y*A_ScreenDPI/96), point)
    DllCall("ClientToScreen", "ptr", Panel.Hwnd, "ptr", point)
    ; WindowFromPoint respects HTTRANSPARENT on the decorative card behind each edit.
    return DllCall("WindowFromPoint", "int64", NumGet(point, 0, "int64"), "ptr")
}

CheckInsetFields() {
    for field in [Ui.Test, Ui.Tap, Ui.Hud] {
        SelectSettingsPage(field.Hwnd = Ui.Hud.Hwnd ? 2 : 1)
        field.GetPos(&x, &y, &w, &h)
        Sleep 50
        target := HitTestField(x+w//2, y+h//2)
        Check(target = field.Hwnd, "输入框中心可直接点击 " x "," y " actual " target " expected " field.Hwnd " class " WinGetClass("ahk_id " target))
        frameHwnd := HitTestField(x-Round(5*Ui.Scale), y+h//2)
        frame := GuiCtrlFromHwnd(frameHwnd)
        Check(frame.EditHwnd = field.Hwnd, "输入框边缘可点击")
        clickPoint := (UiPx(17) << 16) | UiPx(5)
        SendMessage(0x201, 1, clickPoint, frame)
        SendMessage(0x202, 0, clickPoint, frame)
        Sleep 80
        Check(DllCall("GetFocus", "ptr") = field.Hwnd, "点击内边距获得焦点")
    }
    SelectSettingsPage(1)
    sample := Ui.Test.Value
    SendMessage(0xB1, 0, -1, Ui.Test)
    SendMessage(0xC2, true, StrPtr("VimTip 测试"), Ui.Test)
    Check(Ui.Test.Value = "VimTip 测试", "试打区选择和替换")
    Ui.Test.Value := sample
}

; Review captures are opt-in during the existing isolated self-test.
CaptureReviewPages() {
    folder := EnvGet("VIMTIP_REVIEW_OUTPUT")
    if !folder
        return
    DirCreate(folder)
    for index, name in ["keyboard", "hud", "general"] {
        SelectSettingsPage(index)
        Ui.Nav[index].Focus()
        Sleep 200
        CaptureSettingsBmp(folder "\" name ".bmp")
    }
    SelectSettingsPage(1)
    Ui.Nav[1].Focus()
    Ui.Test.Focus()
    Sleep 150
    CaptureSettingsBmp(folder "\focused.bmp")
    Ui.Tap.Focus()
    Sleep 150
    CaptureSettingsBmp(folder "\number.bmp")
    Ui.Nav[1].Focus()
    if Ui.Height = 660 {
        Ui.Height := FitSettingsHeight(Panel, 600)
        Panel.Show("w940 h" Ui.Height)
    }
    Ui.Apply.GetPos(, &buttonY, , &buttonHeight)
    Check(buttonY+buttonHeight <= Round(Ui.Height*Ui.Scale)+1, "小屏幕显示完整应用按钮")
    Sleep 150
    CaptureSettingsBmp(folder "\compact.bmp")
}

CaptureSettingsBmp(path) {
    hwnd := Panel.Hwnd
    WinGetPos(, , &width, &height, "ahk_id " hwnd)
    windowDC := DllCall("GetWindowDC", "ptr", hwnd, "ptr")
    dc := DllCall("gdi32\CreateCompatibleDC", "ptr", windowDC, "ptr")
    bitmap := DllCall("gdi32\CreateCompatibleBitmap", "ptr", windowDC, "int", width, "int", height, "ptr")
    old := DllCall("gdi32\SelectObject", "ptr", dc, "ptr", bitmap, "ptr")
    try {
        Check(DllCall("PrintWindow", "ptr", hwnd, "ptr", dc, "uint", 2), "设置截图")
        DllCall("gdi32\SelectObject", "ptr", dc, "ptr", old)
        bytes := width*height*4
        info := Buffer(40, 0)
        NumPut("uint", 40, "int", width, "int", height, "ushort", 1, "ushort", 32, info)
        pixels := Buffer(bytes)
        Check(DllCall("gdi32\GetDIBits", "ptr", dc, "ptr", bitmap, "uint", 0, "uint", height,
            "ptr", pixels, "ptr", info, "uint", 0) = height, "读取截图像素")
        header := Buffer(14, 0)
        NumPut("ushort", 0x4D42, header)
        NumPut("uint", 54+bytes, header, 2)
        NumPut("uint", 54, header, 10)
        file := FileOpen(path, "w")
        file.RawWrite(header), file.RawWrite(info), file.RawWrite(pixels)
        file.Close()
    } finally {
        DllCall("gdi32\SelectObject", "ptr", dc, "ptr", old)
        DllCall("gdi32\DeleteObject", "ptr", bitmap)
        DllCall("gdi32\DeleteDC", "ptr", dc)
        DllCall("ReleaseDC", "ptr", hwnd, "ptr", windowDC)
    }
}
