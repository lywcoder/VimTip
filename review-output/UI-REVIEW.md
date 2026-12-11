# VimTip Windows 界面审核稿

这一版以 Windows 11 的设置布局为参考，采用 VimTip 的绿色强调色、深灰背景、左侧导航和圆角卡片。窗口为 940 × 660 个逻辑像素，开关在设置行右侧，页面底部保留「应用设置」。

## 体验

1. 解压 `VimTip-Windows-Modern-UI-Preview.zip`。
2. 从托盘退出当前 VimTip，再运行 `VimTip-UI-Preview.exe`。
3. 从左侧切换「键位与测试」「屏幕提示」「常规」，检查文字、开关和卡片间距。导航可通过方向键移动，Tab 可在控件之间切换，空格可操作开关。
4. 本版继续使用已有个人配置。按键与提示选项在点击「应用设置」后保存，登录自启选项立即生效。
5. 体验结束后，从托盘退出预览版，再从开始菜单打开已安装的 VimTip。

截图来自云端 Windows 中运行的实际应用，位于 `review-output/screenshots/`。绿色 V 图标与运行时沿用 Windows 1.1.2。

## 验证

云端构建逐文件核对 `Core.ahk`、`Hud.ahk`、`Settings.ahk`、`Startup.ahk` 和 `VimTip.ahk` 与 1.1.2 发行包的 SHA-256。已有自测覆盖开关点击、空格操作、设置保存、无效输入、默认值、屏幕提示、托盘和启动项。导航测试改为验证侧栏页面切换。

审核源码位于 `windows/modern-settings-preview` 分支，界面实现位于 `windows/src/Panel.ahk` 和 `windows/src/Widgets.ahk`。
