# 写完中文注释，我想直接按 j

在 Neovim 里写完一行 `// 计算最短路径`，我习惯按 Esc，再按 j 去下一行。有时光标停在原地，旁边冒出了一个拼音候选框。Vim 已经退回普通模式，输入法还留在中文。

我每天开机都会运行一个 AutoHotkey 脚本。后来，我把它做成了 VimTip。现在 Windows 上能从托盘打开设置，Mac 上也有了菜单栏版本。

**[先在浏览器试一试](https://lywcoder.github.io/VimTip/)**，不用安装。点一下绿色的 CapsLock，再按住半秒松手，看看编辑器底部的区别。网页模拟这两种操作，不会改动你的键盘。

[![十五秒按键模拟](images/demo/demo.gif)](https://lywcoder.github.io/VimTip/)

## 260 毫秒以内，也可能是 Ctrl

我把 CapsLock 分给了两个动作。轻点发送 Esc，并尝试切回英文。按住时，它从按下的那一刻就充当左 Ctrl。

这里有个很容易忽略的细节。复制熟练以后，按下 CapsLock、敲 C、松开两键，整套动作可能用不了 260 毫秒。如果只按时长来判断，复制之后还会多发一次 Esc。放在弹窗里，这一下就有可能把窗口关掉。

所以 VimTip 会先看有没有组合操作。发生了组合，松手就只释放 Ctrl。单独按下又松开，才需要判断是不是一次轻点。

你可以在 Windows 的试打区选中一行文字，按住 CapsLock，依次按 C、V。松开后，看看「最近一次识别」里显示的动作。再轻点一次，对照一下两次识别结果。Mac 用户要注意，这里映射的是 Control，图形应用里复制通常还是 ⌘C。

## 大写键去哪儿了？

先按 Shift，再按 CapsLock，松开后就能切换大小写。调换顺序则是 Ctrl + Shift。只按一下 Shift 时，VimTip 会尝试读取输入法状态，在屏幕中间短暂显示「中」或「英」。遇到无法识别的输入法，工具会跳过提示。

![浅色设置页，截自隔离测试](images/windows/light.png)

Windows 1.2.0 把复制和粘贴的提示移到了输入框上面。试打区的空白也能点击，数字和毫秒单位放到了一起。喜欢深色可以保持默认，白天也可以点左下角「外观」换成浅色或跟随系统。

## 把常驻工具交给你之前

键盘工具要接触输入事件。Windows 版用键盘和鼠标钩子识别组合，Mac 版需要辅助功能和输入监控权限。你可以查看[隐私说明](../PRIVACY.md)和[源码](https://github.com/lywcoder/VimTip)，也能随时从托盘或菜单栏退出。

[Windows 1.2.0](https://github.com/lywcoder/VimTip/releases/tag/v1.2.0) 的 Setup 还没有数字签名，[macOS 0.1.0](macos.md) 尚未公证。下载时请对照同一版本的 SHA-256。只想看看效果的话，打开[网页演示](https://lywcoder.github.io/VimTip/)就够了。

如果你愿意试一试，我最想知道的是，你用哪个编辑器、哪款输入法，轻点 CapsLock 后按 j，光标有没有走到下一行？欢迎把系统版本、输入法、应用和按键顺序写进 [Issue](https://github.com/lywcoder/VimTip/issues/new)。不用贴出真实工作内容。
