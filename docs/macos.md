# VimTip for macOS

[返回项目首页](../README.md) · [Windows 指南](windows.md)

## 安装与上手

适用于 **macOS 13 及以上**。同一个安装包支持 Apple Silicon 和 Intel。

1. 下载并打开 [VimTip 0.1.0 通用安装包](../dist-macos/0.1.0/VimTip-0.1.0-macOS-universal.pkg?raw=true)。将 VimTip 安装到「应用程序」。
2. 打开 VimTip，在「常规」为它开启「辅助功能」和「输入监控」。按系统提示重新打开 VimTip，确认设置顶部显示已接入的键盘数量。
3. 在「屏幕提示」预览「中」或「英」。回到编辑器单独轻点 Shift，VimTip 读取可识别的系统输入源，在各屏中央显示半透明提示。默认 650 毫秒后自动隐藏。Shift 的实际切换行为取决于系统和输入法设置。
4. 在「键位与测试」试打。轻点 CapsLock 发送 Esc。按住 CapsLock 再按其他键或点击鼠标时，CapsLock 作为左 **Control（⌃）**。
5. 从菜单栏绿色 **V** 打开设置、暂停映射或退出。在「常规」打开「登录 macOS 时启动」，系统会在登录后启动 VimTip。

安装包使用临时应用签名，尚未做 Developer ID 安装器签名或 Apple 公证。核对 [SHA-256](../dist-macos/0.1.0/SHA256SUMS.txt) 后，如果首次打开被系统拦截，可在「系统设置 → 隐私与安全性」查看系统对该文件提供的打开选项。

## 设置

| 页面 | 可调整内容 |
| --- | --- |
| 键位与测试 | 查看最近一次识别结果，试打和设置 **50–1000 毫秒**短按阈值。可以独立开关轻点 CapsLock 和按物理 Esc 后切英文。 |
| 屏幕提示 | 预览 **中、英、A、a**。两类提示可独立开关，各显示器中央显示 **100–5000 毫秒**，默认 **650 毫秒**。 |
| 常规 | 管理登录启动、暂停或恢复映射、进入权限设置、恢复默认按键和提示。 |

开关即时保存，数字在按回车或结束编辑时保存。完整键位见[默认键位表](../README.md#默认键位)。

## 输入法与兼容性

- 在「系统设置 → 键盘 → 文本输入」添加 **ABC** 或美式等英文输入源，Esc 切英文时 VimTip 会尝试选用已启用的英文布局。
- 单独按 Shift 后，VimTip 读取系统可识别的输入源。第三方输入法在同一个输入源内部切换中英文时，可能显示「输入源状态未知」并跳过提示。
- 映射运行时使用 **F20** 作为 CapsLock 中转键。若某个键盘已经有冲突映射，VimTip 会跳过该键盘。
- 卸载前先在「常规」关闭登录启动，然后退出程序，将「应用程序」里的 VimTip 移至废纸篓。

## 源码与测试

| 文件 | 用途 |
| --- | --- |
| [KeyState.h](../macos/KeyState.h) | CapsLock／Shift 按下和松开的状态判定 |
| [Engine.m](../macos/Engine.m)、[HID.m](../macos/HID.m)、[Input.m](../macos/Input.m) | Quartz 事件、键盘映射、系统大小写和输入源 |
| [Main.m](../macos/Main.m) | AppKit 设置、菜单栏、屏幕提示、登录项 |
| [build.sh](../macos/build.sh)、[tests/](../macos/tests/) | 测试、构建和打包 |

在已安装 Xcode 命令行工具的 Mac，从仓库根目录运行 `bash macos/build.sh`。若使用[独立源码包](../dist-macos/0.1.0/VimTip-0.1.0-macOS-source.zip?raw=true)，在解压后的源码目录运行 `bash build.sh`。脚本先执行自动测试，再生成通用安装包和校验文件。

同一个 PKG 在 GitHub 托管的 Apple Silicon 和 Intel Mac 上安装成功，并从「应用程序」目录验证了设置三页和 HUD 的创建。自动测试还覆盖短按边界、组合键顺序、HID 映射冲突、输入源分类和模拟 Quartz 事件。实体键盘 LED、第三方输入法内部状态、多屏显示和真实登录仍待实机验收。[工作总结与校验记录](../dist-macos/0.1.0/工作总结.md) · [GitHub Actions 日志](https://github.com/lywcoder/VimTip/actions/runs/48719998330)
