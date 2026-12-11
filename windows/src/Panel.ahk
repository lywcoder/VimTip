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
        g := Gui(, "VimTip · 键位与输入法")
        g.BackColor := "F6F8F6"
        g.SetFont("s10 c243A34", "Microsoft YaHei UI")
        g.AddPicture("x24 y18 w38 h38 Icon1", A_IsCompiled ? A_ScriptFullPath : A_AhkPath)
        g.SetFont("s21 bold c183D35")
        g.AddText("x74 y14 w180 h43", "VimTip")
        g.SetFont("s10 norm c246249")
        Ui.State := g.AddText("x279 y28 w307 h26 Right", "")
        g.SetFont("s13 bold c244639")
        tabs := g.AddTab3("x22 y71 w570 h447 +0x400", ["键位与测试", "屏幕提示", "常规"])
        ; TCM_SETITEMSIZE takes physical pixels. Match the GUI's DPI scaling.
        tabWidth := Round(178 * A_ScreenDPI / 96)
        tabHeight := Round(42 * A_ScreenDPI / 96)
        SendMessage(0x1329, 0, (tabHeight << 16) | tabWidth, tabs)
        tabs.Move(, , , 448)
        Ui.Tabs := tabs
        AttachSettingsPaint(g.Hwnd, 2)
        tabs.UseTab(1)
        g.SetFont("s9 norm c527063")
        g.AddText("x44 y132 w365 h19", "最近一次识别")
        g.SetFont("s15 bold c164B3B")
        Ui.Event := g.AddText("x44 y154 w515 h31", LastEvent)
        g.SetFont("s9 norm c53655F")
        Ui.Context := g.AddText("x45 y190 w523 h22", LastContext)
        g.AddText("x44 y222 w526 h1 BackgroundD5DED8")
        g.SetFont("s10 bold c253C34")
        g.AddText("x44 y238 w355 h23", "试打区")
        g.SetFont("s10 norm c273C35")
        Ui.Test := g.AddEdit("x44 y266 w526 h47 Multi WantReturn", "选中这行文字，用 Caps+C 和 Caps+V 试试。")
        g.SetFont("s10 bold")
        g.AddText("x44 y338 w260 h24", "CapsLock 短按阈值")
        g.SetFont("s9 norm c53655F")
        g.AddText("x44 y363 w312 h23", "50–1000 ms  ·  默认 260 ms")
        g.SetFont("s11 c243A34")
        Ui.Tap := g.AddEdit("x425 y343 w86 h31 Number")
        g.SetFont("s10 c576960")
        g.AddText("x523 y348 w40 h23", "ms")
        g.SetFont("s10 c243A34")
        Ui.TapEn := AddSwitch(g, "x44 y408 w250 h40", "轻点 CapsLock 后切英文")
        Ui.EscEn := AddSwitch(g, "x313 y408 w248 h40", "按物理 Esc 后切英文")
        g.SetFont("s9 c54675E")
        g.AddText("x44 y458 w526 h43", "按住 CapsLock 可用作左 Ctrl。先按 Shift 再按 CapsLock 可切换大小写。")
        tabs.UseTab(2)
        g.SetFont("s11 bold c244639")
        Ui.Ime := AddSwitch(g, "x44 y142 w327 h40", "输入法状态")
        Ui.Caps := AddSwitch(g, "x44 y233 w327 h40", "系统大小写")
        g.SetFont("s9 norm c53655F")
        g.AddText("x63 y182 w342 h35", "单按 Shift 后显示「中」或「英」。")
        g.AddText("x63 y273 w342 h35", "用 Shift + CapsLock 切换后显示「A」或「a」。")
        g.SetFont("s10 c234636")
        g.AddButton("x438 y158 w130 h32", "预览「中」").OnEvent("Click", (*) => Preview("中"))
        g.AddButton("x438 y249 w130 h32", "预览「A」").OnEvent("Click", (*) => Preview("A"))
        g.AddText("x44 y221 w526 h1 BackgroundD5DED8")
        g.AddText("x44 y311 w526 h1 BackgroundD5DED8")
        g.SetFont("s10 bold")
        g.AddText("x44 y341 w330 h25", "提示停留时长")
        g.SetFont("s9 norm c53655F")
        g.AddText("x44 y370 w323 h38", "100–5000 ms  ·  默认 650 ms")
        g.SetFont("s11 c243A34")
        Ui.Hud := g.AddEdit("x425 y344 w86 h31 Number")
        g.SetFont("s10 c576960")
        g.AddText("x523 y350 w40 h23", "ms")
        g.AddText("x44 y439 w521 h48", "预览会按当前填写的时长，在每个显示器的中央显示。")
        tabs.UseTab(3)
        g.SetFont("s11 bold c244639")
        Ui.Logon := AddSwitch(g, "x44 y138 w520 h40", "登录 Windows 时启动")
        Ui.Logon.OnEvent("Click", ToggleStartup)
        g.SetFont("s9 norm c53655F")
        g.AddText("x63 y180 w500 h28", "登录后直接进入托盘。此选项立即生效。")
        g.AddText("x44 y217 w526 h1 BackgroundD5DED8")
        g.SetFont("s10 bold c243A34")
        g.AddText("x44 y240 w300 h24", "键位映射")
        g.SetFont("s9 norm c53655F")
        g.AddText("x44 y267 w305 h27", "临时切回系统键位，稍后可恢复。")
        g.SetFont("s10 c243A34")
        Ui.Pause := g.AddButton("x419 y241 w150 h34", "暂停键位映射")
        Ui.Pause.OnEvent("Click", ToggleMapping)
        g.AddText("x44 y312 w526 h1 BackgroundD5DED8")
        g.SetFont("s10 bold")
        g.AddText("x44 y334 w510 h23", "配置与还原")
        g.SetFont("s9 norm c53655F")
        g.AddEdit("x44 y366 w526 h29 ReadOnly", SettingsFile)
        g.SetFont("s10 c243A34")
        g.AddButton("x44 y427 w149 h33", "恢复默认参数").OnEvent("Click", ResetClick)
        Ui.Restore := g.AddButton("x211 y427 w197 h33", "还原旧版登录启动项")
        Ui.Restore.OnEvent("Click", RestoreClick)
        tabs.UseTab()
        g.SetFont("s9 c46674F")
        Ui.Note := g.AddText("x25 y539 w394 h41", "")
        g.SetFont("s10 bold c214F3E")
        g.AddButton("x446 y531 w145 h36", "应用设置").OnEvent("Click", ApplyClick)
        g.OnEvent("Close", (*) => g.Hide())
        Panel := g
        FillFields(Pref)
    }
    RefreshStatus()
    Panel.Show("w614 h582")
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
