# VimTip for Windows

[返回项目首页](../README.md) · [macOS 指南](macos.md)

## 安装与上手

1. 下载并解压 [VimTip 1.1.2 Windows x64](../VimTip-1.1.2-Windows-x64.zip?raw=true)。运行其中的 `VimTip-1.1.2-Setup-x64.exe`。安装包自带 AutoHotkey 运行时，按当前用户安装，可选择创建桌面快捷方式。
2. 从开始菜单打开 **VimTip**。在「键位与测试」的试打区选中文字，按住 CapsLock，依次按 C、V。单独轻点 CapsLock 会发送 Esc，测试页会显示识别结果、耗时和输入法反馈。
3. 在「常规」打开「登录 Windows 时启动」。关闭设置窗口后程序继续驻留。双击托盘里的绿色 **V** 重新打开设置，右键菜单可暂停或退出。

适用于 **Windows 10／11 x64**。完整键位见[默认键位表](../README.md#默认键位)。

## 设置与输入法

| 页面 | 可调整内容 |
| --- | --- |
| 键位与测试 | 短按阈值 **50–1000 毫秒**，默认 **260 毫秒**。分别控制轻点 CapsLock 和按物理 Esc 是否切英文。 |
| 屏幕提示 | 独立开关和预览中／英、A／a。提示显示在各显示器中央，停留 **100–5000 毫秒**，默认 **650 毫秒**。 |
| 常规 | 登录自启、暂停或恢复映射、查看配置路径、恢复默认设置、还原已备份的旧脚本启动项。 |

修改按键和提示选项后点击「应用设置」。登录启动选项即时生效。设置文件位于 `%APPDATA%\VimTip\settings.ini`。

单按 Shift 的切换动作由输入法处理。VimTip 读取前台应用的输入法状态，无法确认时显示「未知」或「未确认切换」，并跳过相应的屏幕提示。遇到这种情况，可以先确认当前输入法是否启用了单按 Shift 切换中英文。

## 升级、卸载与旧脚本

- 再次运行新版安装程序即可覆盖更新。默认安装目录为 `%LOCALAPPDATA%\Programs\VimTip`。更新会沿用个人配置，并更新已启用的 VimTip 自启快捷方式。从便携版迁移时，先松开组合键并退出旧实例。
- 如果启动文件夹里有指向用户主目录下 `config.ahk` 的快捷方式，开启登录自启时可以按提示备份并切换。如需切回，在「常规」选择「还原旧版登录启动项」。
- 在 Windows「设置 → 应用」中卸载。卸载会清理应用和快捷方式，保留个人配置。如果存在旧脚本启动项备份，可以在卸载窗口选择还原。

## 从源码运行与构建

发行 ZIP 内含 `VimTip-1.1.2-Source.zip`。再解压一次即可得到以下文件。

| 位置 | 用途 |
| --- | --- |
| `src/VimTip.ahk`、`src/Core.ahk` | 入口、全局按键判定和输入法逻辑 |
| `src/Panel.ahk`、`src/Widgets.ahk`、`src/Hud.ahk` | 托盘、设置控件和屏幕提示 |
| `src/Settings.ahk`、`src/Startup.ahk` | 配置与自启迁移 |
| `installer/`、`tests/` | C# 安装器、构建脚本和测试 |

调试时，先退出已运行的 VimTip，再用 **AutoHotkey v2** 启动 `src/VimTip.ahk`。打包需要 Windows x64、Python 3 和 .NET Framework 4.x 的 C# 编译器。将 `runtime-source.zip` 解压到源码根目录下的 `runtime`，按里面的 `BUILD.md` 构建 AutoHotkey 运行时，再在源码根目录执行：

```powershell
$runtime = (Resolve-Path '.\runtime\bin\AutoHotkey64.exe').Path
.\installer\build.ps1 -Runtime $runtime
```

输出位于 `build\`。下面的命令运行内置自测并读取结果。

```powershell
$testDir = Join-Path $env:TEMP ("VimTip-test-" + [guid]::NewGuid())
$app = Start-Process '.\build\VimTip.exe' -ArgumentList "--self-test `"$testDir`"" -Wait -PassThru
Get-Content (Join-Path $testDir 'result.txt')
if ($app.ExitCode -ne 0) { throw "VimTip 自测失败，退出码 $($app.ExitCode)" }
```

如果持有原版 `config.ahk`，可用 `python .\tests\compare.py $runtime 'C:\path\to\config.ahk'` 对照 22 组模拟输入。AutoHotkey 运行时许可见源码包中的 `AutoHotkey-LICENSE.txt`。
