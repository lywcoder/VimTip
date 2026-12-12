# VimTip 1.2.0 Windows 使用教程

适用于 Windows 10 和 Windows 11 x64。安装程序自带 AutoHotkey v2 运行时。默认使用深色外观，点击左下方的外观按钮即可依次切换浅色、跟随系统、深色，立即生效并记住选择，绿色竖线标记当前页面。屏幕可用高度较小时，窗口会自动收紧间距。

## 安装和升级

本版为未签名的 x64 安装程序。请从 [GitHub Releases](https://github.com/lywcoder/VimTip/releases/tag/v1.2.0) 下载，使用 PowerShell 的 `Get-FileHash .\VimTip-1.2.0-Setup-x64.exe` 与同版本 SHA256SUMS.txt 核对。遇到安全警告时请保留系统防护，来源或校验值不符时停止安装。

1. 下载 [Setup 安装程序](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/VimTip-1.2.0-Setup-x64.exe)。如果拿到的是 [完整发行包](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/VimTip-1.2.0-Windows-x64.zip)，先解压，再双击 `VimTip-1.2.0-Setup-x64.exe`。
2. 初次安装时按需勾选「创建桌面快捷方式」，点击「安装」。已安装 1.1.3 的用户直接点击「更新」。使用过预览版时，可先在托盘中退出预览版。若安装向导检测到 VimTip 正在运行，松开组合键，再确认退出。
3. 保持「安装完成后打开 VimTip」选中，或从开始菜单启动。程序按当前用户安装在 `%LOCALAPPDATA%\Programs\VimTip`。
4. 关闭设置窗口后，映射继续在后台工作。双击托盘里的绿色 **V** 重开设置。右键菜单可暂停映射、切换登录启动或退出。

## 用一分钟试试按键

**先看输入法提示。** 打开「屏幕提示」，开启「输入法状态」，点「预览『中』」观察半透明浮层，点击「应用设置」。回到记事本，单独按下并松开 Shift。如果使用的输入法支持 Shift 切换且状态可识别，每个显示器中央都会短暂显示「中」或「英」，默认持续 650 毫秒。预览只检查提示外观，不会切换输入法。

**再试 CapsLock 一键两用。**

1. 在「键位与测试」的试打区选中文字，按住 CapsLock，依次按 C、V，再松开 CapsLock。试打区应完成复制和粘贴，识别结果显示「Ctrl 组合」。
2. 在 Vim 或 Neovim 按 `i` 进入插入模式，输入中文后轻点 CapsLock。VimTip 发送 Esc 并尝试切英文。回到设置页可查看这次操作的耗时和输入法反馈。
3. 按住 Shift，再按 CapsLock，等两个键都放开后查看 **A／a** 提示。需要 Ctrl＋Shift 时，先按 CapsLock，再按 Shift。

![键位与测试](images/windows/keyboard.png)

截图来自独立自测，左下角显示「键位映射已暂停」。日常使用时若看到此状态，可在「常规」点击「恢复键位映射」。

点击输入框的留白也能开始编辑。数字右侧的 ms 表示毫秒，无需手动输入单位。未应用的修改会显示在底栏。输入值越界时，请按框旁标出的范围修正。

## 自定义设置

| 页面 | 设置 | 生效时间 |
| --- | --- | --- |
| 键位与测试 | 短按阈值为 50–1000 毫秒，默认 260 毫秒。轻点 CapsLock 和按物理 Esc 后是否切英文可分别选择。 | 点击「应用设置」 |
| 屏幕提示 | 输入法状态「中／英」和系统大小写「A／a」分别开关。停留时长为 100–5000 毫秒，默认 650 毫秒。 | 预览采用当前输入值。点击「应用设置」后保存 |
| 常规 | 登录 Windows 时启动、暂停或恢复键位映射 | 立即生效 |
| 常规 | 恢复默认参数 | 先填入默认值，点击「应用设置」后保存 |

![屏幕提示和预览](images/windows/hud.png)

点击开关旁的文字也能切换选项。键盘操作时，用 Tab 切换控件，方向键选择侧栏页面，空格切换当前开关。

![常规设置](images/windows/general.png)

个人设置保存在 `%APPDATA%\VimTip\settings.ini`。升级时会沿用已有配置，并把 VimTip 创建的自启快捷方式指向安装目录。

## 常见问题

**单按 Shift 后没有出现「中／英」怎么办？**

确认输入法已启用单按 Shift 切换中英文，在目标应用中单独按下并松开 Shift。若输入法未提供可靠的状态，测试区会显示「未知」或「未确认切换」，相应的提示会跳过。可先在「屏幕提示」点击预览，检查各显示器中央能否正常显示。

**旧版 config.ahk 如何迁移？**

如果启动文件夹有指向用户主目录下 `config.ahk` 的快捷方式，在「常规」打开登录启动后，按提示备份并切换。需要还原时，点击「还原旧版登录启动项」，下次登录时生效。只有已备份启动项时，该按钮才可用。

**怎样卸载？**

在 Windows「设置 → 应用」中找到 VimTip，选择「卸载」。卸载会清理程序与相关快捷方式，保留个人配置。若已备份旧脚本启动项，可以勾选还原。

## 从源码运行与构建

下载 [完整源码 ZIP](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/VimTip-1.2.0-Source.zip)，解压后进入 `windows`。也可以直接使用仓库中的 [windows 目录](https://github.com/lywcoder/VimTip/tree/main/windows)。调试界面时，先退出托盘里的 VimTip，再用 AutoHotkey v2 打开 `src\VimTip.ahk`。

构建 x64 安装器需要 Python 3、Visual Studio 2022 的 C++ 桌面开发组件、v143 工具集、ATL/MFC、Windows SDK 10.0.26100.0 和 .NET Framework 4.x 的 C# 编译器。在 VS 2022 Developer PowerShell 中进入 `windows` 目录并执行以下命令。

```powershell
.\build-runtime.ps1
.\installer\build.ps1 -Runtime "$PWD\runtime\bin\AutoHotkey64.exe"
.\tests\verify.ps1
```

第一步解压 `runtime-source.zip` 并编译带 VimTip 图标的 AutoHotkey 2.0.21。第二步在 `build\` 生成 `VimTip.exe`、`Uninstall.exe` 和 `VimTip-1.2.0-Setup-x64.exe`。第三步使用临时目录测试设置、按键判定、屏幕提示和安装逻辑。云端工作流另用一次性 Windows 用户测试真实安装向导。

| 文件 | 作用 |
| --- | --- |
| `src/VimTip.ahk`、`src/Core.ahk` | 程序入口、热键和输入法处理 |
| `src/Panel.ahk`、`src/Widgets.ahk`、`src/Hud.ahk` | 设置窗口、控件绘制与多屏提示 |
| `src/Settings.ahk`、`src/Startup.ahk` | 设置保存、启动项迁移与恢复 |
| `installer/`、`tests/` | C# 安装器、卸载器、构建和验证脚本 |
| `runtime-source.zip`、`AutoHotkey-LICENSE.txt` | 运行时源码、构建说明和许可 |

如持有最初的 `config.ahk`，可以用 `python .\tests\compare.py .\runtime\bin\AutoHotkey64.exe 'C:\path\to\config.ahk'` 对照 22 组模拟输入。反馈问题时，请附系统版本、输入法、应用和按键按下、松开的顺序。
