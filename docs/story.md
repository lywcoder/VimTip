# 按完 Shift，眼睛还留在这一行

写代码时，我常在两种语言之间来回切换。上一行是 `return 0;`，下一行要写「计算最短路径」。我按一下 Shift，手还放在键盘上，眼睛却先去找任务栏里的输入法图标。

写完注释还有个小麻烦。在 Neovim 里按 Esc，再按 j，本来想去下一行，结果蹦出了拼音候选框。退出插入模式和切回英文是两个动作。

我把每天开机都会用的 AutoHotkey 脚本做成了 VimTip。一开始只是想让自己少看几眼任务栏，后来又把小指旁的 CapsLock 派上了用场。

**[不用安装，先试试 Shift 和 CapsLock](https://lywcoder.github.io/VimTip/)**。网页里的「中」是静态预览。点一下 Shift 看「英」，再点一下看「中」。试着按住 CapsLock，最后轻点一下，留意底部的模式变化。

[![中英状态提示与 CapsLock 双键位的网页模拟](images/demo/demo.gif)](https://lywcoder.github.io/VimTip/)

## 让「中」和「英」出现在视线里

我喜欢 macOS 那种半透明的提示框。按键之后，屏幕中央短暂浮出一个字，用完自己消失。VimTip 把这种反馈带进了日常打字。哪怕只写邮件、回消息、不用 Vim，也可以用到这个功能。

轻点一次 Shift，VimTip 会在松手后读取输入状态。如果能识别，就在每台显示器中央显示「中」或「英」。默认停留 650 毫秒，不会把光标从编辑器里抢走。看不清时，可以在「屏幕提示」里把时间改成 1000 毫秒，先点预览再决定。

![Windows 屏幕提示设置与预览](images/windows/hud.png)

这里有个边界。真正处理 Shift 的是你正在使用的输入法或系统。macOS 上读取的是输入源，第三方输入法在内部切换模式时，系统有时看不到区别。无法判断时，VimTip 会跳过提示。

## 轻点退出，按住组合

写完中文注释，我现在轻点 CapsLock。它发出 Esc，并尝试切回英文。光标回到普通模式后，我可以接着按 j。

按住同一颗键，它又是左 Ctrl。这里需要处理一个容易忽略的细节。快速复制时，按下 CapsLock、敲 C、松开两键，整套动作可能用不了 260 毫秒。如果只按时长判断，复制完就会多发一次 Esc。

VimTip 会先判断是否发生过组合。组合成立，松手只释放 Ctrl。你可以在 Windows 的试打区选中一行字，按住 CapsLock 依次敲 C、V，再看「最近一次识别」。Mac 上这里映射的是 Control，图形应用里复制通常仍用 ⌘C。

偶尔需要大写锁定时，先按住 Shift，再按 CapsLock，松手后就会看到「A」或「a」。这组提示和中英文提示可以分别开关。

## 把常驻工具交给你之前

键盘工具要接触输入事件。Windows 版用键盘和鼠标钩子识别组合，Mac 版需要辅助功能和输入监控权限。你可以查看[隐私说明](../PRIVACY.md)和[源码](https://github.com/lywcoder/VimTip)，也能随时从托盘或菜单栏退出。

[Windows 1.2.0](https://github.com/lywcoder/VimTip/releases/tag/v1.2.0) 的 Setup 还没有数字签名，[macOS 0.1.0](macos.md) 尚未公证。下载时请对照同一版本的 SHA-256。只想看看效果的话，打开[网页演示](https://lywcoder.github.io/VimTip/)就够了。

如果你愿意试一试，我最想知道的是，你用哪个编辑器、哪款输入法，轻点 Shift 后的提示是否准确？轻点 CapsLock 后再按 j，光标有没有走到下一行？欢迎把系统版本、输入法、应用和按键顺序写进 [Issue](https://github.com/lywcoder/VimTip/issues/new)。不用贴出真实工作内容。
