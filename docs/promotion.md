# VimTip 发布素材

## V2EX · 分享创造

**我把每天开机自启的 AHK 脚本做成了 VimTip，轻点是 Esc，按住是 Ctrl**

写完中文注释，按 Esc 再按 j，结果跳出来的是拼音候选框。为了少做一次切换，我把 CapsLock 设成轻点发 Esc 并尝试切英文，按住当左 Ctrl。

这次补上了 Windows 的深浅色设置和试打区。你可以很快地按 CapsLock + C，松手时不会再额外发一次 Esc。Mac 也有版本，映射的是 Control。Windows 还没签名，Mac 还没公证，想先看看效果可以直接试网页。

[在线体验](https://lywcoder.github.io/VimTip/) · [源码、下载与权限说明](https://github.com/lywcoder/VimTip)

想收集不同输入法在 Vim、终端和 VS Code 里的实测体验。方便的话，请带上系统版本和输入法名字。

## B 站 · 30 秒演示脚本

| 时间 | 画面 | 口播 |
| --- | --- | --- |
| 0–5 秒 | 在 Neovim 里写中文，退出后按 j | 写完中文注释，你的 j 有没有跑进拼音框？ |
| 5–12 秒 | 用已验证的输入法轻点 CapsLock，按 j 移动 | 我把 CapsLock 变成了 Esc，顺便让它尝试切回英文。 |
| 12–20 秒 | Windows 试打区选中文字，快速复制粘贴 | 按住就是左 Ctrl。快速组合也不会多发一次 Esc。 |
| 20–26 秒 | 侧栏点击外观，对比深浅色 | 识别结果和短按时间都能在这里看。 |
| 26–30 秒 | 打开展示页 | 搜索 VimTip，先用网页试试。 |

录制时只用测试文字。若使用[网页动图](images/demo/demo.gif)，标注“网页模拟”。简介附[开发手记](story.md)、下载页、未签名和未公证说明。

## English community post

**VimTip — tap CapsLock for Esc, hold for left Ctrl, request English input when leaving insert mode**

I built this for the moment when I finish a Chinese comment, press Esc, and my next Vim command goes into the IME. A quick Ctrl chord suppresses the trailing Esc even within the tap threshold. Windows and macOS are supported. The UI is in Chinese, and IME behavior varies. Windows builds are unsigned and the macOS package is not notarized.

[Try the browser simulation](https://lywcoder.github.io/VimTip/) · [English guide and source](https://github.com/lywcoder/VimTip/blob/main/README.en.md)

I'd especially appreciate reports with your editor, OS and IME combination.
