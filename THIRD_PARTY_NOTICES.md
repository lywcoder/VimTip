# 第三方组件 / Third-party notices

VimTip 的自有代码沿用已有授权状态。本文件仅说明第三方组件，不为项目整体新增许可证。

| 组件 | 用途 | 源码与许可 |
| --- | --- | --- |
| AutoHotkey v2.0.21 | Windows 键位映射、托盘、设置及屏幕提示运行时 | [GPL v2 文本](windows/AutoHotkey-LICENSE.txt) · [随附源码](windows/runtime-source.zip) |
| PCRE | AutoHotkey 运行时中的正则表达式组件 | 许可、版权声明及源码保留在同一份运行时源码包内 |

Windows 对运行时使用 VimTip 图标与版本资源。构建时由 `windows/build-runtime.ps1` 更新解压目录中的版本号，`windows/build.py` 嵌入脚本。每个新版 Windows 发行版都附带对应的完整 Source.zip。独立安装包用户可从 [Releases](https://github.com/lywcoder/VimTip/releases) 下载同版本源码和许可。离线合集解压后，请先解开 Source.zip 查看上述相对路径。
