# VimTip

**中英切换，看得见。CapsLock，一键两用。** 支持 Windows 和 macOS。

- **Shift · 屏幕中央的「中／英」**　单独轻点 Shift，macOS 风格的半透明提示会在每块屏幕中央短暂出现，默认 650 毫秒，不抢输入焦点。切换由输入法或系统处理，VimTip 只显示能识别的状态。
- **CapsLock · 轻点 Esc，按住 Ctrl**　写完中文注释，轻点退出 Vim 插入模式并尝试切回英文。按住配合其他键就是左 Ctrl，快速组合也不会多发 Esc。

[在线试试 Shift 和 CapsLock](https://lywcoder.github.io/VimTip/) · [English](README.en.md) · [开发手记](docs/story.md) · [更新记录](CHANGELOG.md) · [隐私说明](PRIVACY.md)

[![Windows 构建与升级测试](https://github.com/lywcoder/VimTip/actions/workflows/windows-setup.yml/badge.svg?branch=main)](https://github.com/lywcoder/VimTip/actions/workflows/windows-setup.yml)
[![Release](https://img.shields.io/github/v/release/lywcoder/VimTip)](https://github.com/lywcoder/VimTip/releases)
[![GitHub 下载量](https://img.shields.io/github/downloads/lywcoder/VimTip/total)](https://github.com/lywcoder/VimTip/releases)

## 下载

| 系统 | 安装程序 | 文档与源码 |
| --- | --- | --- |
| Windows 10 / 11 x64 | **[1.2.0 Setup](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/VimTip-1.2.0-Setup-x64.exe)** | [图文教程](docs/windows.md) · [完整源码](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/VimTip-1.2.0-Source.zip) · [SHA-256](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/SHA256SUMS.txt) |
| macOS 13+ · Apple Silicon 和 Intel | **[0.1.0 通用 PKG](dist-macos/0.1.0/VimTip-0.1.0-macOS-universal.pkg?raw=true)** | [安装与权限](docs/macos.md) · [源码](dist-macos/0.1.0/VimTip-0.1.0-macOS-source.zip?raw=true) · [SHA-256](dist-macos/0.1.0/SHA256SUMS.txt) |

Windows 安装包尚未签名，可能出现 SmartScreen 提示。请从 [Releases](https://github.com/lywcoder/VimTip/releases/tag/v1.2.0) 下载并核对校验值，保留系统防护。使用预览版时请先退出托盘程序。1.1.3 用户可点「更新」保留设置。另有[安装器、源码和教程合集](https://github.com/lywcoder/VimTip/releases/download/v1.2.0/VimTip-1.2.0-Windows-x64.zip)。

macOS 应用采用临时签名，安装包尚未公证。安装后按设置提示授权「辅助功能」和「输入监控」。[macOS 工作总结](dist-macos/0.1.0/工作总结.md)

## 一分钟试两种操作

[![点击试用半透明中英文提示和 CapsLock 的两种用法](docs/images/demo/demo.gif)](https://lywcoder.github.io/VimTip/)

*动图取自[网页模拟器](https://lywcoder.github.io/VimTip/)，网页只响应页面中的控件。实际输入法兼容性请在自己的编辑器中验证。*

1. 在「屏幕提示」预览「中」。回到编辑器，单独轻点 Shift，观察屏幕中央的提示。macOS 读取输入源，部分第三方输入法内部的中英文模式无法识别。
2. 在 Neovim 中按 `i`，写一句中文注释，轻点 CapsLock，再试试 `j`。
3. 在 Windows 试打区选中文字，按住 CapsLock 依次按 C、V，最后松开 CapsLock。快速组合也不会再补发 Esc。
4. 双击托盘图标打开设置。若要临时使用原始键位，从托盘菜单暂停映射。

## Windows 1.2.0 外观

点击侧栏下方的外观按钮，在深色、浅色与跟随系统之间切换。外观立即保存，其他未应用的参数仍保留在草稿中。试打区和数字框支持点击留白进入编辑，越界时会标出范围。

| 深色 | 浅色 |
| --- | --- |
| ![深色](docs/images/windows/keyboard.png) | ![浅色](docs/images/windows/light.png) |

截图来自隔离自测，测试时暂停映射。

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

- **Windows** 的 [AutoHotkey v2 源码](windows/src/)、[C# 安装器](windows/installer/)、[测试](windows/tests/)和运行时源码均在 [windows/](windows/) 目录中。[构建与验证](docs/windows.md#从源码运行与构建)
- **macOS** 源码在 [macos/](macos/)，同时提供独立源码 ZIP。同一个安装包在 GitHub 托管的 Apple Silicon 和 Intel Mac 上通过安装与界面冒烟测试，也通过了按键时序和模拟 Quartz 事件测试。[云端测试日志](https://github.com/lywcoder/VimTip/actions/runs/48719998330)

提交问题时，附上 VimTip 版本、系统版本、输入法、发生问题的应用，以及按键按下和松开的顺序。[提交 Issue](https://github.com/lywcoder/VimTip/issues/new)


## 参与项目

[贡献指南](CONTRIBUTING.md) · [第三方组件与许可](THIRD_PARTY_NOTICES.md) · [安全反馈](SECURITY.md) · [SmartScreen 与微软商店上架指南](docs/microsoft-store.md)

仓库公开提供源码，自有代码的许可状态不变。AutoHotkey 与 PCRE 的许可保留在对应文件中。
