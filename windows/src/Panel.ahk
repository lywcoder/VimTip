MakeTray() {
    A_IconTip := "VimTip · 键位与输入法"
    A_TrayMenu.Delete()
    A_TrayMenu.Add("打开设置", OpenPanel)
    A_TrayMenu.Default := "打开设置"
    A_TrayMenu.ClickCount := 2
    A_TrayMenu.Add("暂停键位映射", ToggleMapping)
    A_TrayMenu.Add("登录时启动", ToggleStartup)
    A_TrayMenu.Add()
    A_TrayMenu.Add("退出 VimTip", RequestExit)
    RefreshStatus()
}

OpenPanel(*) {
    global Panel, Ui
    if !Panel {
        g := Gui(, "VimTip · 设置")
        g.BackColor := "24282D"
        g.SetFont("s10 cE8EDF0", "Microsoft YaHei UI")
        g.AddText("x0 y0 w208 h660 Background1D2125")
        g.AddPicture("x24 y28 w38 h38 Icon1", A_IsCompiled ? A_ScriptFullPath : A_AhkPath)
        g.SetFont("s18 bold cF1F5F3")
        g.AddText("x74 y25 w116 h33 Background1D2125", "VimTip")
        g.SetFont("s9 norm c9AA8AE")
        g.AddText("x75 y61 w108 h20 Background1D2125", "键位与输入法")
        g.AddText("x24 y109 w160 h1 Background343B41")
        g.SetFont("s11 norm cD7E2E4")
        Ui.Nav := []
        for index, name in ["键位与测试", "屏幕提示", "常规"] {
            nav := g.AddRadio("x14 y" (137+(index-1)*54) " w180 h46 " (index=1 ? "Group" : ""), name)
            AttachSettingsPaint(nav.Hwnd, 3)
            nav.OnEvent("Click", SelectSettingsPage.Bind(index))
            Ui.Nav.Push(nav)
        }
        g.SetFont("s9 cA4B1B7")
        g.AddText("x24 y565 w160 h21 Background1D2125", "状态")
        g.SetFont("s9 c7BD8B1")
        Ui.State := g.AddText("x24 y593 w170 h40 Background1D2125", "")
        g.SetFont("s22 bold cF2F5F4")
        Ui.Title := g.AddText("x240 y30 w620 h46 Group", "")
        g.SetFont("s9 norm cA7B2B9")
        Ui.Subtitle := g.AddText("x242 y83 w630 h25", "")
        Ui.Pages := []
        for builder in [BuildKeyPage, BuildHudPage, BuildGeneralPage] {
            previous := Map()
            for control in g
                previous[control.Hwnd] := true
            builder(g)
            controls := []
            for control in g
                if !previous.Has(control.Hwnd)
                    controls.Push(control)
            Ui.Pages.Push(controls)
        }
        g.SetFont("s9 norm cADBABF")
        g.AddText("x240 y590 w660 h1 Background3A4148")
        Ui.Note := g.AddText("x242 y614 w466 h28", "")
        Ui.Apply := AddSettingsButton(g, "x742 y605 w158 h40", "应用设置", true)
        Ui.Apply.OnEvent("Click", ApplyClick)
        g.OnEvent("Close", (*) => g.Hide())
        Panel := g
        FillFields(Pref)
        SelectSettingsPage(1)
        Ui.Height := FitSettingsHeight(g)
        ; Supported Windows versions use a dark title bar and rounded window frame.
        dark := Buffer(4, 0), corners := Buffer(4, 0)
        NumPut("int", 1, dark), NumPut("int", 2, corners)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", g.Hwnd, "uint", 20, "ptr", dark, "uint", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", g.Hwnd, "uint", 33, "ptr", corners, "uint", 4)
    }
    RefreshStatus()
    Panel.Show("w940 h" Ui.Height)
}

; Leave room for the caption and taskbar on 720p or scaled laptop displays.
FitSettingsHeight(g, available := unset) {
    if !IsSet(available) {
        MonitorGetWorkArea(MonitorGetPrimary(), , &top, , &bottom)
        available := Floor((bottom-top)*96/A_ScreenDPI) - 48
    }
    if available >= 660
        return 660
    keyControls := Map()
    for ctrl in Ui.Pages[1]
        keyControls[ctrl.Hwnd] := true
    ; Compact the heading and footer first, then reduce excess space in the event card.
    for control in g {
        control.GetPos(&x, &y, &w, &h)
        if x < 208 {
            if y >= 565
                control.Move(, y-64)
            continue
        }
        if y >= 590
            control.Move(, y-64)
        else if y >= 125 {
            if control.Hwnd = Ui.EventCard.Hwnd
                control.Move(, y-35, , h-15)
            else
                control.Move(, y-(y >= 259 && keyControls.Has(control.Hwnd) ? 50 : 35))
        } else if y = 30
            control.Move(, 9)
        else if y = 83
            control.Move(, 57)
    }
    return 596
}

AddCard(g, x, y, w, h) {
    card := g.AddText("x" x " y" y " w" w " h" h)
    AttachSettingsPaint(card.Hwnd, 4)
    return card
}

PageText(g, text, x, y, w, h, size := 10, color := "E8EDF0", bold := false) {
    g.SetFont("s" size " " (bold ? "bold" : "norm") " c" color)
    return g.AddText("x" x " y" y " w" w " h" h " Background2C3137", text)
}

SettingsEdit(g, options, value := "") {
    g.SetFont("s11 norm cE8EDF0")
    edit := g.AddEdit(options " Background22272C -E0x200", value)
    DllCall("uxtheme\SetWindowTheme", "ptr", edit.Hwnd, "str", "DarkMode_Explorer", "ptr", 0)
    return edit
}

BuildKeyPage(g) {
    Ui.EventCard := AddCard(g, 240, 125, 660, 170)
    PageText(g, "最近一次识别", 262, 143, 600, 22, 9, "A7B2B9")
    Ui.Event := PageText(g, LastEvent, 262, 173, 610, 31, 16, "7BD8B1", true)
    Ui.Context := PageText(g, LastContext, 262, 215, 610, 23, 9, "A7B2B9")
    PageText(g, "按住 CapsLock 作左 Ctrl  ·  先按 Shift 再按 CapsLock 切换大小写", 262, 259, 610, 22, 9, "A7B2B9")
    AddCard(g, 240, 305, 660, 98)
    PageText(g, "试打区", 262, 319, 90, 24, 10, "E8EDF0", true)
    Ui.Test := SettingsEdit(g, "x262 y351 w612 h32 Multi WantReturn -VScroll", "选中这行文字，用 Caps+C 和 Caps+V 试试。")
    AddCard(g, 240, 413, 660, 68)
    PageText(g, "CapsLock 短按阈值", 262, 422, 370, 24)
    PageText(g, "50–1000 ms  ·  默认 260 ms", 262, 451, 370, 19, 9, "A7B2B9")
    Ui.Tap := SettingsEdit(g, "x753 y432 w82 h30 Number Center")
    PageText(g, "ms", 850, 438, 32, 22, 10, "A7B2B9")
    g.SetFont("s10 norm cE8EDF0")
    Ui.TapEn := AddSwitch(g, "x240 y491 w326 h76", "轻点 CapsLock 后切英文")
    Ui.EscEn := AddSwitch(g, "x576 y491 w324 h76", "按物理 Esc 后切英文")
}

BuildHudPage(g) {
    g.SetFont("s11 norm cE8EDF0")
    Ui.Ime := AddSwitch(g, "x240 y125 w660 h66", "输入法状态")
    AddCard(g, 240, 197, 660, 64)
    PageText(g, "单按 Shift 后显示「中」或「英」", 262, 218, 434, 25, 10, "A7B2B9")
    AddSettingsButton(g, "x744 y209 w134 h38", "预览「中」").OnEvent("Click", (*) => Preview("中"))
    Ui.Caps := AddSwitch(g, "x240 y279 w660 h66", "系统大小写")
    AddCard(g, 240, 351, 660, 64)
    PageText(g, "Shift + CapsLock 切换后显示「A」或「a」", 262, 372, 459, 25, 10, "A7B2B9")
    AddSettingsButton(g, "x744 y363 w134 h38", "预览「A」").OnEvent("Click", (*) => Preview("A"))
    AddCard(g, 240, 433, 660, 78)
    PageText(g, "提示停留时长", 262, 445, 380, 25)
    PageText(g, "100–5000 ms  ·  默认 650 ms", 262, 477, 380, 22, 9, "A7B2B9")
    Ui.Hud := SettingsEdit(g, "x753 y455 w82 h30 Number Center")
    PageText(g, "ms", 850, 461, 32, 22, 10, "A7B2B9")
    g.SetFont("s9 norm cA7B2B9")
    g.AddText("x242 y535 w650 h25", "预览会按当前填写的时长，在每个显示器中央显示。")
}

BuildGeneralPage(g) {
    g.SetFont("s11 norm cE8EDF0")
    Ui.Logon := AddSwitch(g, "x240 y125 w660 h70", "登录 Windows 时启动")
    Ui.Logon.OnEvent("Click", ToggleStartup)
    g.SetFont("s9 norm cA7B2B9")
    g.AddText("x242 y207 w650 h24", "登录后直接进入托盘。此选项立即生效。")
    AddCard(g, 240, 248, 660, 94)
    PageText(g, "键位映射", 262, 266, 410, 25, 11)
    PageText(g, "临时切回系统键位，稍后可恢复。", 262, 301, 430, 23, 9, "A7B2B9")
    Ui.Pause := AddSettingsButton(g, "x722 y275 w156 h40", "暂停键位映射")
    Ui.Pause.OnEvent("Click", ToggleMapping)
    AddCard(g, 240, 360, 660, 196)
    PageText(g, "配置与还原", 262, 378, 550, 26, 11)
    PageText(g, "配置文件", 262, 415, 550, 22, 9, "A7B2B9")
    pathField := SettingsEdit(g, "x262 y440 w616 h44 ReadOnly Multi -VScroll Wrap", SettingsFile)
    pathField.SetFont("s10 norm cE8EDF0")
    AddSettingsButton(g, "x262 y493 w172 h40", "恢复默认参数").OnEvent("Click", ResetClick)
    Ui.Restore := AddSettingsButton(g, "x446 y493 w212 h40", "还原旧版登录启动项")
    Ui.Restore.OnEvent("Click", RestoreClick)
}

SelectSettingsPage(index, *) {
    static titles := ["键位与测试", "屏幕提示", "常规"]
    static subtitles := ["查看按键反馈，调整 CapsLock 与 Esc 的使用习惯。", "选择需要显示的状态，并调整提示时长。", "管理登录启动、键位映射和本地配置。"]
    Ui.Page := index
    for page, controls in Ui.Pages
        for control in controls
            control.Visible := page = index
    for page, nav in Ui.Nav {
        nav.Value := page = index
        DllCall("InvalidateRect", "ptr", nav.Hwnd, "ptr", 0, "int", false)
    }
    Ui.Title.Text := titles[index]
    Ui.Subtitle.Text := subtitles[index]
}

FillFields(p) {
    Ui.Tap.Value := p.TapMs
    Ui.Hud.Value := p.HudMs
    Ui.TapEn.Value := p.TapEnglish
    Ui.EscEn.Value := p.EscEnglish
    Ui.Ime.Value := p.ImeHud
    Ui.Caps.Value := p.CapsHud
}

CollectFields() {
    if !ValidNumber(Ui.Tap.Value, 50, 1000) || !ValidNumber(Ui.Hud.Value, 100, 5000)
        throw Error("请输入范围内的整数：短按 50–1000，提示 100–5000。")
    return {TapMs: Integer(Ui.Tap.Value), HudMs: Integer(Ui.Hud.Value),
        TapEnglish: Ui.TapEn.Value, EscEnglish: Ui.EscEn.Value, ImeHud: Ui.Ime.Value, CapsHud: Ui.Caps.Value}
}

ApplyClick(*) {
    try {
        PersistPrefs(CollectFields())
        Ui.Note.Text := "已保存，从下次按键开始生效"
    } catch as err {
        Ui.Note.Text := err.Message
    }
}

ResetClick(*) {
    FillFields(Defaults())
    Ui.Note.Text := "已填入默认值，点击“应用设置”保存"
}

Preview(letter) {
    if ValidNumber(Ui.Hud.Value, 100, 5000)
        ShowMacHud(letter, Integer(Ui.Hud.Value))
    else
        Ui.Note.Text := "提示时长需为 100–5000 ms 的整数"
}

RefreshStatus() {
    msg := A_IsSuspended ? "键位映射已暂停" : "键位映射运行中"
    if PausePending
        msg := "等待当前组合结束"
    enabled := IsOurLink(OwnLink())
    if enabled
        A_TrayMenu.Check("登录时启动")
    else
        A_TrayMenu.Uncheck("登录时启动")
    if A_IsSuspended
        A_TrayMenu.Check("暂停键位映射")
    else
        A_TrayMenu.Uncheck("暂停键位映射")
    A_IconTip := "VimTip · " msg
    if Panel {
        Ui.State.Text := msg
        Ui.Logon.Value := enabled
        Ui.Restore.Enabled := FileExist(BackupLink()) != ""
        Ui.Pause.Text := A_IsSuspended ? "恢复键位映射" : "暂停键位映射"
    }
}

ToggleStartup(*) {
    try SetStartup(!IsOurLink(OwnLink()))
    catch as err
        MsgBox(err.Message, "登录时启动", "Icon!")
    RefreshStatus()
}

RestoreClick(*) {
    if MsgBox("还原 config.ahk 的登录快捷方式并关闭 VimTip 自启？下次登录起生效。", "还原旧版", "YesNo Icon? Default2") = "Yes" {
        try RestoreLegacy()
        catch as err
            MsgBox(err.Message, "还原旧版", "Icon!")
    }
    RefreshStatus()
}

ToggleMapping(*) {
    global PausePending
    if A_IsSuspended {
        Suspend(false)
    } else if PausePending {
        PausePending := false
        SetTimer(FinishPause, 0)
    } else {
        PausePending := true
        SetTimer(FinishPause, 25)
    }
    RefreshStatus()
}

FinishPause() {
    global PausePending, KeyboardActionSerial
    if CapsCtrlDown || GetKeyState("CapsLock", "P") || ShiftIsDownAsync() || SuppressShiftHud
        return
    SetTimer(FinishPause, 0)
    PausePending := false
    KeyboardActionSerial++
    Suspend(true)
    RefreshStatus()
}

RequestExit(*) {
    ExitApp()
}
