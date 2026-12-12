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
    if Panel && Ui.Light != LightMode() {
        RebuildPanel()
        return
    }
    if !Panel {
        Ui.Light := LightMode()
        MonitorGetWorkArea(MonitorGetPrimary(), &left, &top, &right, &bottom)
        Ui.Scale := PanelScale((right-left)*96/A_ScreenDPI, (bottom-top)*96/A_ScreenDPI)
        g := Gui(, "VimTip · 设置")
        g.BackColor := PanelHex("24282D")
        g.SetFont(PanelFont(10) " c" PanelHex("E8EDF0"), "Microsoft YaHei UI")
        g.AddText("x0 y0 w208 h660 Background" PanelHex("1D2125"))
        g.AddPicture("x24 y28 w38 h38 Icon1", A_IsCompiled ? A_ScriptFullPath : A_AhkPath)
        g.SetFont(PanelFont(18) " bold c" PanelHex("F1F5F3"))
        g.AddText("x74 y25 w116 h33 Background" PanelHex("1D2125"), "VimTip")
        g.SetFont(PanelFont(9) " norm c" PanelHex("9AA8AE"))
        g.AddText("x75 y61 w108 h20 Background" PanelHex("1D2125"), "键位与输入法")
        g.AddText("x24 y109 w160 h1 Background" PanelHex("343B41"))
        g.SetFont(PanelFont(11) " norm c" PanelHex("D7E2E4"))
        Ui.Nav := []
        for index, name in ["键位与测试", "屏幕提示", "常规"] {
            nav := g.AddRadio("x14 y" (137+(index-1)*54) " w180 h46 " (index=1 ? "Group" : ""), name)
            AttachSettingsPaint(nav.Hwnd, 3)
            nav.OnEvent("Click", SelectSettingsPage.Bind(index))
            Ui.Nav.Push(nav)
        }
        g.SetFont(PanelFont(10) " norm")
        Ui.Appearance := g.AddButton("x14 y510 w180 h38", "外观　" . ["深色", "浅色", "跟随系统"][Pref.Theme+1])
        AttachSettingsPaint(Ui.Appearance.Hwnd, 10)
        Ui.Appearance.OnEvent("Click", ChangeAppearance)
        g.SetFont(PanelFont(9) " norm c" PanelHex("A4B1B7"))
        g.AddText("x24 y565 w160 h21 Background" PanelHex("1D2125"), "状态")
        g.SetFont(PanelFont(9) " c" PanelHex("7BD8B1"))
        Ui.State := g.AddText("x24 y593 w170 h40 Background" PanelHex("1D2125"), "")
        g.SetFont(PanelFont(22) " bold c" PanelHex("F2F5F4"))
        Ui.Title := g.AddText("x240 y30 w620 h46 Group", "")
        g.SetFont(PanelFont(9) " norm c" PanelHex("A7B2B9"))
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
        g.SetFont(PanelFont(9) " norm c" PanelHex("ADBABF"))
        g.AddText("x240 y590 w660 h1 Background" PanelHex("3A4148"))
        Ui.Note := g.AddText("x242 y614 w466 h28", "")
        Ui.Apply := AddSettingsButton(g, "x742 y605 w158 h40", "应用设置", true)
        Ui.Apply.OnEvent("Click", ApplyClick)
        g.OnEvent("Close", (*) => g.Hide())
        Panel := g
        FillFields(Pref)
        SelectSettingsPage(1)
        Ui.Height := FitSettingsHeight(g)
        ScalePanel(g)
        for ctrl in [Ui.Tap, Ui.Hud]
            ctrl.OnEvent("Change", ShowDraft)
        for ctrl in [Ui.TapEn, Ui.EscEn, Ui.Ime, Ui.Caps]
            ctrl.OnEvent("Click", ShowDraft)
        ; Supported Windows versions use a dark title bar and rounded window frame.
        dark := Buffer(4, 0), corners := Buffer(4, 0)
        NumPut("int", !Ui.Light, dark), NumPut("int", 2, corners)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", g.Hwnd, "uint", 20, "ptr", dark, "uint", 4)
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", g.Hwnd, "uint", 33, "ptr", corners, "uint", 4)
    }
    RefreshStatus()
    Panel.Show("w" Round(940*Ui.Scale) " h" Round(Ui.Height*Ui.Scale))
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
            if y >= 510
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
    g.SetFont(PanelFont(size) " " (bold ? "bold" : "norm") " c" PanelHex(color))
    return g.AddText("x" x " y" y " w" w " h" h " Background" PanelHex("2C3137"), text)
}

SettingsEdit(g, options, value := "") {
    g.SetFont(PanelFont(11) " norm c" PanelHex("E8EDF0"))
    edit := g.AddEdit(options " Background" PanelHex("22272C") " -E0x200", value)
    DllCall("uxtheme\SetWindowTheme", "ptr", edit.Hwnd, "str", Ui.Light ? "Explorer" : "DarkMode_Explorer", "ptr", 0)
    return edit
}

BuildKeyPage(g) {
    Ui.EventCard := AddCard(g, 240, 125, 660, 132)
    PageText(g, "最近一次识别", 262, 143, 600, 22, 10, "AAB9C0")
    Ui.Event := PageText(g, LastEvent, 262, 170, 610, 32, 16, "7BD8B1", true)
    Ui.Context := PageText(g, LastContext, 262, 211, 610, 23, 10, "B2C0C7")

    AddCard(g, 240, 267, 660, 136)
    PageText(g, "试打区", 262, 287, 110, 26, 11, "EFF4F5", true)
    PageText(g, "复制", 587, 289, 38, 22, 10, "B7C5CB")
    AddShortcutHint(g, 630, 284, "Caps + C")
    PageText(g, "粘贴", 750, 289, 38, 22, 10, "B7C5CB")
    AddShortcutHint(g, 794, 284, "Caps + V")
    Ui.Test := InsetField(g, 262, 326, 616, 56, "选中这行文字，试试复制和粘贴。")

    AddCard(g, 240, 413, 660, 68)
    PageText(g, "CapsLock 短按阈值", 262, 422, 370, 24, 11)
    Ui.TapHint := PageText(g, "50–1000 ms  ·  默认 260 ms", 262, 451, 370, 20, 9, "B0BDC5")
    Ui.Tap := InsetField(g, 752, 426, 126, 42)
    g.SetFont(PanelFont(10) " norm c" PanelHex("E8EDF0"))
    Ui.TapEn := AddSwitch(g, "x240 y491 w326 h76", "轻点 CapsLock 后切英文")
    Ui.EscEn := AddSwitch(g, "x576 y491 w324 h76", "按物理 Esc 后切英文")
}

BuildHudPage(g) {
    g.SetFont(PanelFont(11) " norm c" PanelHex("E8EDF0"))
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
    Ui.HudHint := PageText(g, "100–5000 ms  ·  默认 650 ms", 262, 477, 380, 22, 9, "A7B2B9")
    Ui.Hud := InsetField(g, 752, 451, 126, 42)
    g.SetFont(PanelFont(9) " norm c" PanelHex("A7B2B9"))
    g.AddText("x242 y535 w650 h25", "预览会按当前填写的时长，在每个显示器中央显示。")
}

BuildGeneralPage(g) {
    g.SetFont(PanelFont(11) " norm c" PanelHex("E8EDF0"))
    Ui.Logon := AddSwitch(g, "x240 y125 w660 h70", "登录 Windows 时启动")
    Ui.Logon.OnEvent("Click", ToggleStartup)
    g.SetFont(PanelFont(9) " norm c" PanelHex("A7B2B9"))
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
    pathField.SetFont(PanelFont(10) " norm c" PanelHex("E8EDF0"))
    AddSettingsButton(g, "x262 y493 w172 h40", "恢复默认参数").OnEvent("Click", ResetClick)
    Ui.Restore := AddSettingsButton(g, "x446 y493 w212 h40", "还原旧版登录启动项")
    Ui.Restore.OnEvent("Click", RestoreClick)
}

SelectSettingsPage(index, *) {
    static titles := ["键位与测试", "屏幕提示", "常规"]
    static subtitles := ["按住 CapsLock 作左 Ctrl，先按 Shift 再按 CapsLock 切换大小写。", "选择需要显示的状态，并调整提示时长。", "管理登录启动、键位映射和本地配置。"]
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
        TapEnglish: Ui.TapEn.Value, EscEnglish: Ui.EscEn.Value, ImeHud: Ui.Ime.Value, CapsHud: Ui.Caps.Value, Theme: Pref.Theme}
}

ApplyClick(*) {
    try {
        ShowDraft()
        if !ValidNumber(Ui.Tap.Value, 50, 1000) || !ValidNumber(Ui.Hud.Value, 100, 5000) {
            tapInvalid := !ValidNumber(Ui.Tap.Value, 50, 1000)
            SelectSettingsPage(tapInvalid ? 1 : 2)
            field := tapInvalid ? Ui.Tap : Ui.Hud
            field.Focus()
            return
        }
        PersistPrefs(CollectFields())
        Ui.Note.Text := "已保存，从下次按键开始生效"
    } catch as err {
        Ui.Note.Text := err.Message
    }
}

ResetClick(*) {
    FillFields(Defaults())
    ShowDraft()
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


; Match the custom paint and native controls to the same palette.
PanelRgb(rgb) {
    static light := Map(
        0x24282D, 0xF3F6F7, 0x1D2125, 0xE9EFF0, 0x343B41, 0xCCD8DB,
        0x2C3137, 0xFFFFFF, 0x22272C, 0xF4F7F8, 0x22292E, 0xF6F9FA,
        0x3A4148, 0xD9E2E4, 0xE8EDF0, 0x233337, 0xF1F5F3, 0x132D30,
        0x9AA8AE, 0x52666C, 0xD7E2E4, 0x364A50, 0xA4B1B7, 0x50646B,
        0x7BD8B1, 0x08765B, 0xF2F5F4, 0x162B30, 0xA7B2B9, 0x52646B,
        0xADBABF, 0x465F64, 0xAAB9C0, 0x536970, 0xB2C0C7, 0x4A6268,
        0xEFF4F5, 0x193239, 0xB7C5CB, 0x39555A, 0xB0BDC5, 0x52666B,
        0xEFF6F6, 0x1F3035, 0xDFE9ED, 0x263A40, 0x4B575E, 0xB6C7CE,
        0x455259, 0xCCD8DE, 0xABC0C8, 0x506570, 0x353E44, 0xEFF4F5,
        0x4A575E, 0xD2DEE1, 0xD1E0E4, 0x244447, 0x303B3B, 0xD2E7DF,
        0x282F34, 0xDDE8EC, 0x608F81, 0x77AA99, 0xB6C1C7, 0x496268,
        0xE9FFF6, 0x0F493A, 0xD1DADC, 0x2C4148, 0x30363C, 0xECF2F4,
        0x9CAAB1, 0x65767B, 0x173B2D, 0xFFFFFF, 0xC3CDD2, 0x4E6369,
        0x768188, 0x66797F, 0x5BAD8B, 0x095C48, 0x8BE5C0, 0x008467,
        0x293036, 0xD0E2DF, 0x434E56, 0xE3EEEF, 0x39434B, 0xF3F7F8,
        0x4B565F, 0xC1D2D7, 0x16372B, 0xFFFFFF, 0xEEF2F4, 0x263F46,
        0xFFA7A1, 0xAE2C28)
    return Ui.Light ? light.Get(rgb, rgb) : rgb
}

PanelHex(hex) => Format("{:06X}", PanelRgb(Integer("0x" hex)))
PanelFont(size) => "s" Max(5, Round(size*Ui.Scale, 1))

LightMode() {
    return Pref.Theme = 1 || (Pref.Theme = 2 && RegRead("HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "AppsUseLightTheme", 1))
}

ChangeAppearance(*) {
    candidate := Pref.Clone()
    candidate.Theme := Mod(Pref.Theme+1, 3)
    try PersistPrefs(candidate)
    catch as err {
        Ui.Note.Text := err.Message
        return
    }
    RebuildPanel()
    Ui.Appearance.Focus()
}

OnSystemTheme(*) {
    if Panel && Pref.Theme = 2
        SetTimer(RefreshTheme, -120)
}

RefreshTheme() {
    if Panel && Ui.Light != LightMode() && DllCall("IsWindowVisible", "ptr", Panel.Hwnd)
        RebuildPanel()
}

RebuildPanel() {
    global Panel, Ui
    page := Ui.Page, sample := Ui.Test.Value
    draft := [Ui.Tap.Value, Ui.Hud.Value, Ui.TapEn.Value, Ui.EscEn.Value, Ui.Ime.Value, Ui.Caps.Value]
    Panel.GetPos(&left, &top)
    Panel.Destroy()
    Panel := 0, Ui := {}
    OpenPanel()
    Panel.Move(left, top)
    Ui.Test.Value := sample
    for index, ctrl in [Ui.Tap, Ui.Hud, Ui.TapEn, Ui.EscEn, Ui.Ime, Ui.Caps]
        ctrl.Value := draft[index]
    SelectSettingsPage(page)
    ShowDraft()
}

ShowDraft(*) {
    tapOk := ValidNumber(Ui.Tap.Value, 50, 1000)
    hudOk := ValidNumber(Ui.Hud.Value, 100, 5000)
    Ui.TapHint.SetFont("c" PanelHex(tapOk ? "B0BDC5" : "FFA7A1"))
    Ui.HudHint.SetFont("c" PanelHex(hudOk ? "A7B2B9" : "FFA7A1"))
    if !tapOk || !hudOk {
        Ui.Note.Text := !tapOk ? "短按阈值需为 50–1000 ms" : "提示时长需为 100–5000 ms"
        return
    }
    changes := CollectFields()
    for key, value in changes.OwnProps() {
        if value != Pref.%key% {
            Ui.Note.Text := "有未保存的更改，点击“应用设置”生效"
            return
        }
    }
    Ui.Note.Text := ""
}

; Work in logical pixels. Only shrink when the compact layout still exceeds the work area.
PanelScale(width, height) => Max(0.5, Min(1, (width-24)/940, (height-48)/596))

ScalePanel(g) {
    if Ui.Scale = 1
        return
    for ctrl in g {
        ctrl.GetPos(&x, &y, &w, &h)
        ctrl.Move(Round(x*Ui.Scale), Round(y*Ui.Scale), Max(1,Round(w*Ui.Scale)), Max(1,Round(h*Ui.Scale)))
    }
}
