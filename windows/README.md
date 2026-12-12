# VimTip for Windows 1.2.0

[安装、使用与源码构建图文教程](../docs/windows.md)

通过 AutoHotkey v2 运行 [src/VimTip.ahk](src/VimTip.ahk) 即可调试。请先从系统托盘退出正在运行的 VimTip。

在 Visual Studio 2022 Developer PowerShell 中进入本目录，运行以下命令构建 Windows x64 版本。

```powershell
.\build-runtime.ps1
.\installer\build.ps1 -Runtime "$PWD\runtime\bin\AutoHotkey64.exe"
.\tests\verify.ps1
```

安装器位于 `build\VimTip-1.2.0-Setup-x64.exe`。运行时与 PCRE 的源码、构建说明和许可随 `runtime-source.zip` 提供。用于实际安装升级的 `tests\wizard-smoke.ps1` 仅在 GitHub 托管的临时 Windows 用户下执行。
