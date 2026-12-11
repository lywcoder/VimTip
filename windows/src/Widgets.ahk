 ; Native checkbox and tab controls retain focus, keyboard and accessibility semantics.
AddSwitch(guiObj, options, label) {
    control := guiObj.AddCheckbox(options, label)
    AttachSettingsPaint(control.Hwnd, 1)
    return control
}

AttachSettingsPaint(hwnd, kind) {
    static callback := CallbackCreate(SettingsWindowProc, , 6)
    if !DllCall("comctl32\SetWindowSubclass", "ptr", hwnd, "ptr", callback, "uptr", kind, "uptr", 0)
        throw Error("无法初始化设置控件")
}

SettingsWindowProc(hwnd, msg, wp, lp, kind, data) {
    if (kind = 2 && msg = 0x2B && Ui.HasOwnProp("Tabs")) {
        itemHwndOffset := A_PtrSize = 8 ? 24 : 20
        if NumGet(lp, itemHwndOffset, "ptr") = Ui.Tabs.Hwnd {
            PaintPageTab(lp, itemHwndOffset)
            return 1
        }
    }
    if kind = 1 {
        if msg = 0x14 ; WM_ERASEBKGND is covered by our paint pass.
            return 1
        if msg = 0x0F || msg = 0x318 {
            if msg = 0x318 { ; WM_PRINTCLIENT
                PaintSwitch(hwnd, wp)
            } else {
                ps := Buffer(80, 0)
                dc := DllCall("BeginPaint", "ptr", hwnd, "ptr", ps, "ptr")
                try PaintSwitch(hwnd, dc)
                finally DllCall("EndPaint", "ptr", hwnd, "ptr", ps)
            }
            return 0
        }
    }
    result := DllCall("comctl32\DefSubclassProc", "ptr", hwnd, "uint", msg, "uptr", wp, "ptr", lp, "ptr")
    ; Repaint after mouse/space activation, BM_SETCHECK, and focus changes.
    if kind = 1 && (msg = 0xF1 || msg = 0x202 || msg = 0x101 || msg = 7 || msg = 8)
        DllCall("InvalidateRect", "ptr", hwnd, "ptr", 0, "int", false)
    return result
}

UiPx(n) => Round(n * A_ScreenDPI / 96)

UiColor(rgb) => ((rgb & 255) << 16) | (rgb & 0xFF00) | ((rgb >> 16) & 255)

UiRect(x1, y1, x2, y2) {
    rect := Buffer(16)
    NumPut("int", x1, "int", y1, "int", x2, "int", y2, rect)
    return rect
}

UiShape(dc, x1, y1, x2, y2, diameter, fill, border) {
    DllCall("gdi32\SelectObject", "ptr", dc, "ptr", DllCall("gdi32\GetStockObject", "int", 18, "ptr"))
    DllCall("gdi32\SelectObject", "ptr", dc, "ptr", DllCall("gdi32\GetStockObject", "int", 19, "ptr"))
    DllCall("gdi32\SetDCBrushColor", "ptr", dc, "uint", UiColor(fill))
    DllCall("gdi32\SetDCPenColor", "ptr", dc, "uint", UiColor(border))
    DllCall("gdi32\RoundRect", "ptr", dc, "int", x1, "int", y1, "int", x2, "int", y2, "int", diameter, "int", diameter)
}

UiText(dc, text, rect, rgb, centered := false) {
    DllCall("gdi32\SetBkMode", "ptr", dc, "int", 1)
    DllCall("gdi32\SetTextColor", "ptr", dc, "uint", UiColor(rgb))
    flags := 0x824 | (centered ? 1 : 0) ; DT_NOPREFIX | DT_SINGLELINE | DT_VCENTER
    DllCall("DrawTextW", "ptr", dc, "str", text, "int", -1, "ptr", rect, "uint", flags)
}

PaintSwitch(hwnd, dc) {
    if !dc
        return
    saved := DllCall("gdi32\SaveDC", "ptr", dc)
    try {
        rect := Buffer(16)
        DllCall("GetClientRect", "ptr", hwnd, "ptr", rect)
        w := NumGet(rect, 8, "int"), h := NumGet(rect, 12, "int")
        control := GuiCtrlFromHwnd(hwnd)
        on := control.Value
        fontHandle := SendMessage(0x31, 0, 0, control)
        DllCall("gdi32\SelectObject", "ptr", dc, "ptr", fontHandle)
        UiShape(dc, 0, 0, w, h, 0, 0xF6F8F6, 0xF6F8F6)
        x := UiPx(4), rail := UiPx(62), tall := UiPx(29), pad := UiPx(4)
        y := (h - tall) // 2
        UiShape(dc, x, y, x+rail, y+tall, tall, on ? 0x20583F : 0x586660, on ? 0x164631 : 0x414E47)
        knob := tall - 2*pad
        left := on ? x + rail - pad - knob : x + pad
        UiShape(dc, left, y+pad, left+knob, y+pad+knob, knob, 0xFFFFFF, 0xFFFFFF)
        stateRect := on ? UiRect(x+pad, y, left, y+tall) : UiRect(left+knob, y, x+rail-pad, y+tall)
        UiText(dc, on ? "开" : "关", stateRect, 0xFFFFFF, true)
        UiText(dc, control.Text, UiRect(x+rail+UiPx(9), 0, w-UiPx(2), h), 0x233C31)
        if DllCall("GetFocus", "ptr") = hwnd
            DllCall("DrawFocusRect", "ptr", dc, "ptr", UiRect(0, 1, w-1, h-1))
    } finally DllCall("gdi32\RestoreDC", "ptr", dc, "int", saved)
}

PaintPageTab(info, offset) {
    tabs := Ui.Tabs
    id := NumGet(info, 8, "uint")
    if id >= 3
        return
    dc := NumGet(info, offset+A_PtrSize, "ptr")
    rc := offset + 2*A_PtrSize
    l := NumGet(info,rc,"int"), t := NumGet(info,rc+4,"int")
    r := NumGet(info,rc+8,"int"), b := NumGet(info,rc+12,"int")
    selected := SendMessage(0x130B,0,0,tabs) = id
    saved := DllCall("gdi32\SaveDC", "ptr", dc)
    try {
        UiShape(dc,l,t,r,b,0,0xF6F8F6,0xF6F8F6)
        gap := UiPx(2)
        UiShape(dc,l+gap,t+gap,r-gap,b-gap,UiPx(8),selected ? 0x1B4F3C : 0xEDF2EE, selected ? 0x153E30 : 0x82968A)
        DllCall("gdi32\SelectObject", "ptr", dc, "ptr", SendMessage(0x31,0,0,tabs))
        static names := ["键位与测试","屏幕提示","常规"]
        UiText(dc,names[id+1],UiRect(l,t,r,b),selected ? 0xFFFFFF : 0x294C3C,true)
        if selected && DllCall("GetFocus","ptr") = tabs.Hwnd
            DllCall("DrawFocusRect","ptr",dc,"ptr",UiRect(l+2*gap,t+2*gap,r-2*gap,b-2*gap))
    } finally DllCall("gdi32\RestoreDC", "ptr", dc, "int", saved)
}
