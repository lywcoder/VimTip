; Controls keep native checkbox, radio and button semantics for keyboard and accessibility.
AddSwitch(guiObj, options, label) {
    control := guiObj.AddCheckbox(options, label)
    AttachSettingsPaint(control.Hwnd, 1)
    return control
}

AddSettingsButton(guiObj, options, label, primary := false) {
    guiObj.SetFont(PanelFont(10) " norm c" PanelHex("E8EDF0"))
    control := guiObj.AddButton(options, label)
    AttachSettingsPaint(control.Hwnd, primary ? 6 : 5)
    return control
}

AddShortcutHint(g, x, y, label) {
    hint := g.AddText("x" x " y" y " w84 h28", label)
    hint.SetFont(PanelFont(10) " norm q5", "Segoe UI")
    AttachSettingsPaint(hint.Hwnd, 9)
}

; Keep caret movement, IME composition and selection in the native edit.
; The surrounding frame handles the extra click area and the fixed unit.
InsetField(g, x, y, w, h, sample := unset) {
    numeric := !IsSet(sample)
    frame := g.AddText("x" x " y" y " w" w " h" h)
    frame.SetFont(PanelFont(10) " norm q5", "Segoe UI")
    if numeric {
        options := "x" (x+10) " y" (y+9) " w" (w-59) " h24 Number Center"
    } else {
        options := "x" (x+16) " y" (y+16) " w" (w-32) " h26 Multi WantReturn -VScroll"
    }
    edit := g.AddEdit(options " Background" PanelHex("22292E") " -Border -E0x200", numeric ? "" : sample)
    if numeric
        edit.SetFont(PanelFont(12) " norm q5 c" PanelHex("EFF6F6"), "Segoe UI")
    else
        edit.SetFont(PanelFont(11) " norm q5 c" PanelHex("DFE9ED"), "Microsoft YaHei UI")
    ; The clickable padding must never intercept a click aimed at the text.
    DllCall("SetWindowPos", "ptr", frame.Hwnd, "ptr", edit.Hwnd, "int", 0,
        "int", 0, "int", 0, "int", 0, "uint", 0x13)
    frame.EditHwnd := edit.Hwnd
    frame.OnEvent("Click", (*) => edit.Focus())
    edit.OnEvent("Focus", RefreshField.Bind(frame))
    edit.OnEvent("LoseFocus", RefreshField.Bind(frame))
    AttachSettingsPaint(frame.Hwnd, numeric ? 8 : 7)
    return edit
}

RefreshField(frame, *) {
    DllCall("InvalidateRect", "ptr", frame.Hwnd, "ptr", 0, "int", false)
}

PaintInsetField(frame, dc, w, h, numeric) {
    ; Clip out the sibling edit, including fractional-DPI rounding at both edges.
    bounds := Buffer(16)
    DllCall("GetWindowRect", "ptr", frame.EditHwnd, "ptr", bounds)
    DllCall("MapWindowPoints", "ptr", 0, "ptr", frame.Hwnd, "ptr", bounds, "uint", 2)
    DllCall("gdi32\ExcludeClipRect", "ptr", dc, "int", NumGet(bounds, 0, "int"),
        "int", NumGet(bounds, 4, "int"), "int", NumGet(bounds, 8, "int"), "int", NumGet(bounds, 12, "int"))
    focused := DllCall("GetFocus", "ptr") = frame.EditHwnd
    UiShape(dc, 0, 0, w, h, 0, 0x2C3137, 0x2C3137)
    UiShape(dc, 0, 0, w, h, UiPx(16), 0x22292E, focused ? 0x7BD8B1 : 0x4B575E)
    if numeric {
        divider := w-UiPx(45)
        UiShape(dc, divider, UiPx(12), divider+UiPx(1), h-UiPx(12), 0, 0x455259, 0x455259)
        UiText(dc, "ms", UiRect(divider, 0, w-UiPx(2), h), 0xABC0C8, true)
    }
}

AttachSettingsPaint(hwnd, kind) {
    static callback := CallbackCreate(SettingsWindowProc, , 6)
    if !DllCall("comctl32\SetWindowSubclass", "ptr", hwnd, "ptr", callback, "uptr", kind, "uptr", 0)
        throw Error("无法初始化设置控件")
}

SettingsWindowProc(hwnd, msg, wp, lp, kind, data) {
    if msg = 0x14
        return 1
    if msg = 0x0F || msg = 0x318 {
        if msg = 0x318 {
            PaintSettingsControl(hwnd, wp, kind)
        } else {
            ps := Buffer(80, 0)
            dc := DllCall("BeginPaint", "ptr", hwnd, "ptr", ps, "ptr")
            try PaintSettingsControl(hwnd, dc, kind)
            finally DllCall("EndPaint", "ptr", hwnd, "ptr", ps)
        }
        return 0
    }
    ; Request hover leave notifications without keeping an idle animation timer.
    if msg = 0x200 {
        tracking := Buffer(A_PtrSize = 8 ? 24 : 16, 0)
        NumPut("uint", tracking.Size, "uint", 2, "ptr", hwnd, tracking)
        DllCall("TrackMouseEvent", "ptr", tracking)
    }
    result := DllCall("comctl32\DefSubclassProc", "ptr", hwnd, "uint", msg, "uptr", wp, "ptr", lp, "ptr")
    if msg = 0xF1 || msg = 0xF3 || msg = 0x201 || msg = 0x202 || msg = 0x100 || msg = 0x101
        || msg = 7 || msg = 8 || msg = 0x200 || msg = 0x2A3 || msg = 0x0A || msg = 0x0C
        DllCall("InvalidateRect", "ptr", hwnd, "ptr", 0, "int", false)
    return result
}

UiPx(n) => Round(n * Ui.Scale * A_ScreenDPI / 96)

UiColor(color) {
    rgb := PanelRgb(color)
    return ((rgb & 255) << 16) | (rgb & 0xFF00) | ((rgb >> 16) & 255)
}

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
    flags := 0x8824 | (centered ? 1 : 0)
    DllCall("DrawTextW", "ptr", dc, "str", text, "int", -1, "ptr", rect, "uint", flags)
}

PaintSettingsControl(hwnd, dc, kind) {
    if !dc
        return
    saved := DllCall("gdi32\SaveDC", "ptr", dc)
    try {
        rect := Buffer(16)
        DllCall("GetClientRect", "ptr", hwnd, "ptr", rect)
        w := NumGet(rect, 8, "int"), h := NumGet(rect, 12, "int")
        control := GuiCtrlFromHwnd(hwnd)
        fontHandle := SendMessage(0x31, 0, 0, control)
        DllCall("gdi32\SelectObject", "ptr", dc, "ptr", fontHandle)
        if kind = 7 || kind = 8 {
            PaintInsetField(control, dc, w, h, kind = 8)
            return
        }
        if kind = 9 {
            UiShape(dc, 0, 0, w, h, 0, 0x2C3137, 0x2C3137)
            UiShape(dc, 0, 0, w, h, UiPx(10), 0x353E44, 0x4A575E)
            UiText(dc, control.Text, rect, 0xD1E0E4, true)
            return
        }
        point := Buffer(8)
        DllCall("GetCursorPos", "ptr", point)
        DllCall("ScreenToClient", "ptr", hwnd, "ptr", point)
        hover := NumGet(point, 0, "int") >= 0 && NumGet(point, 0, "int") < w
            && NumGet(point, 4, "int") >= 0 && NumGet(point, 4, "int") < h
        background := kind = 3 || kind = 10 ? 0x1D2125 : (kind >= 5 ? 0x2C3137 : 0x24282D)
        if kind = 6
            background := 0x24282D
        UiShape(dc, 0, 0, w, h, 0, background, background)
        if kind = 4 {
            UiShape(dc, 0, 0, w, h, UiPx(12), 0x2C3137, 0x3A4148)
            return
        }
        enabled := control.Enabled
        if kind = 3 {
            selected := control.Value
            fill := selected ? 0x303B3B : (hover ? 0x282F34 : 0x1D2125)
            focused := DllCall("GetFocus", "ptr") = hwnd
            UiShape(dc, 0, 0, w, h, UiPx(10), fill, focused ? 0x608F81 : fill)
            if selected
                UiShape(dc, UiPx(1), (h-UiPx(20))//2, UiPx(4), (h+UiPx(20))//2, UiPx(3), 0x7BD8B1, 0x7BD8B1)
            static symbols := Map("键位与测试", 0xE765, "屏幕提示", 0xE7F4, "常规", 0xE713)
            symbolFont := DllCall("gdi32\CreateFontW", "int", -UiPx(18), "int", 0,
                "int", 0, "int", 0, "int", 400, "uint", 0, "uint", 0, "uint", 0, "uint", 1,
                "uint", 0, "uint", 0, "uint", 5, "uint", 0, "str", "Segoe MDL2 Assets", "ptr")
            DllCall("gdi32\SelectObject", "ptr", dc, "ptr", symbolFont)
            UiText(dc, Chr(symbols[control.Text]), UiRect(UiPx(14), 0, UiPx(39), h), selected ? 0x7BD8B1 : 0xB6C1C7, true)
            DllCall("gdi32\SelectObject", "ptr", dc, "ptr", fontHandle)
            DllCall("gdi32\DeleteObject", "ptr", symbolFont)
            UiText(dc, control.Text, UiRect(UiPx(49), 0, w-UiPx(6), h), selected ? 0xE9FFF6 : 0xD1DADC)
        } else if kind = 1 {
            on := control.Value
            UiShape(dc, 0, 0, w, h, UiPx(12), hover ? 0x30363C : 0x2C3137, 0x3A4148)
            x := w-UiPx(66), rail := UiPx(46), tall := UiPx(25), pad := UiPx(5)
            y := (h-tall)//2
            UiShape(dc, x, y, x+rail, y+tall, tall, on ? 0x7BD8B1 : 0x30363C, on ? 0x7BD8B1 : 0x9CAAB1)
            knob := tall-2*pad
            left := on ? x+rail-pad-knob : x+pad
            UiShape(dc, left, y+pad, left+knob, y+pad+knob, knob, on ? 0x173B2D : 0xC3CDD2, on ? 0x173B2D : 0xC3CDD2)
            UiText(dc, control.Text, UiRect(UiPx(20), 0, x-UiPx(12), h), enabled ? 0xE8EDF0 : 0x768188)
        } else {
            pressed := (SendMessage(0xF2, 0, 0, control) & 4) != 0
            fill := kind = 6 ? (pressed ? 0x5BAD8B : (hover ? 0x8BE5C0 : 0x7BD8B1)) : (pressed ? 0x293036 : (hover ? 0x434E56 : 0x39434B))
            if !enabled
                fill := 0x30363C
            UiShape(dc, 0, 0, w, h, UiPx(10), fill, kind=6 ? fill : 0x4B565F)
            UiText(dc, control.Text, UiRect(UiPx(8), 0, w-UiPx(8), h), !enabled ? 0x768188 : (kind=6 ? 0x16372B : 0xEEF2F4), true)
        }
        if kind != 3 && DllCall("GetFocus", "ptr") = hwnd {
            inset := UiPx(3)
            DllCall("DrawFocusRect", "ptr", dc, "ptr", UiRect(inset, inset, w-inset, h-inset))
        }
    } finally DllCall("gdi32\RestoreDC", "ptr", dc, "int", saved)
}
