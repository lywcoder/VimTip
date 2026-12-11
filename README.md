# VimTip

VimTip 是一款面向 Windows 和 macOS 的轻量键盘工具，适合在 Vim、终端和中文输入之间频繁切换的人。轻点 **CapsLock** 发送 **Esc**，按住则立即作为**左 Ctrl**。映射在托盘或菜单栏后台运行，可以随登录启动。

## 下载与使用

| 平台 | 版本与要求 | 下载 | 安装与使用 |
| --- | --- | --- | --- |
| Windows | **1.1.2** · Windows 10／11 x64 | [安装程序与源码 ZIP](./VimTip-1.1.2-Windows-x64.zip?raw=true) | [Windows 指南](docs/windows.md) |
| macOS | **0.1.0** · macOS 13+，Apple Silicon／Intel | [通用 PKG 安装包](./dist-macos/0.1.0/VimTip-0.1.0-macOS-universal.pkg?raw=true) · [源码 ZIP](./dist-macos/0.1.0/VimTip-0.1.0-macOS-source.zip?raw=true) | [macOS 指南](docs/macos.md) |

Windows 解压后运行 `VimTip-1.1.2-Setup-x64.exe`。macOS 安装后在「应用程序」打开 VimTip，然后按设置页提示授权「辅助功能」和「输入监控」。macOS 应用使用临时签名，安装包尚未做 Apple 公证。[macOS 工作总结](dist-macos/0.1.0/工作总结.md)

## 默认键位

| 操作 | 默认行为 |
| --- | --- |
| 单独轻点 CapsLock | 260 毫秒内松开时发送 Esc，并尝试切到英文。阈值可调。 |
| 按住 CapsLock，再按其他键或点击鼠标 | 从按下开始充当左 Ctrl。组合结束后松开 CapsLock 时省略 Esc。 |
| 单独长按 CapsLock | 松开时释放模拟的左 Ctrl。 |
| 先按 Shift，再按 CapsLock | 等组合键全部松开后切换系统大小写，可显示 **A／a**。 |
| 先按 CapsLock，再按 Shift | 组成 **Ctrl＋Shift**。 |
| 单独轻点左 Shift 或右 Shift | 由当前输入法处理按键，VimTip 读取可识别的状态并显示 **中／英**。 |
| 按物理 Esc | 传给当前应用，同时尝试切到英文。可单独关掉切英文。 |

## 设置

从 Windows 托盘或 macOS 菜单栏的绿色 **V** 打开设置。「键位与测试」提供试打、最近识别结果和 **50–1000 毫秒**短按阈值。「屏幕提示」可以分别开关中／英、A／a 并预览，默认 **650 毫秒**。「常规」管理登录自启、暂停映射和恢复默认设置。

macOS 的 Ctrl 指 **Control（⌃）**。终端可用 CapsLock＋C 发送 Ctrl＋C，Finder 等图形应用的复制快捷键通常仍是 **⌘C**。中文输入法内部模式的可识别程度因平台和输入法而异。[输入法与权限说明](docs/macos.md#输入法与兼容性)

## 源码与测试

- **Windows** 的 AutoHotkey v2 源码、C# 安装器、测试脚本和运行时源码随发行 ZIP 提供。[构建与验证](docs/windows.md#从源码运行与构建)
- **macOS** 源码在 [macos/](macos/)，同时提供独立源码 ZIP。同一个安装包在 GitHub 托管的 Apple Silicon 和 Intel Mac 上通过安装与界面冒烟测试，也通过了按键时序和模拟 Quartz 事件测试。[云端测试日志](https://github.com/lywcoder/VimTip/actions/runs/48719998330)

提交问题时，附上 VimTip 版本、系统版本、输入法、发生问题的应用，以及按键按下和松开的顺序。[提交 Issue](https://github.com/lywcoder/VimTip/issues/new)
