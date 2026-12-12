# VimTip 推广素材

**中英切换，看得见。CapsLock，一键两用。**

[网页演示](https://lywcoder.github.io/VimTip/) · [两项功能的动图](images/demo/demo.gif) · [桌面端封面](images/demo/1360.png) · [手机端封面](images/demo/390.png) · [开发手记](story.md)

## V2EX · 分享创造

### 我给 Windows 加了一个 macOS 风格的中英提示框，也让 CapsLock 兼任 Esc 和 Ctrl

打字的时候，有人和我一样，按完 Shift 还要瞄一眼任务栏，看看现在是中文还是英文吗？

我把日常开机自启的脚本做成了 VimTip。轻点 Shift 后，每块屏幕中央都会短暂浮出半透明的「中」或「英」，默认 650 毫秒，不抢焦点。切换本身交给输入法，能识别状态时才提示。就算平时不用 Vim，写文档和聊天也用得上。

另一半是给 Vim 用户的。轻点 CapsLock 发送 Esc，尝试切回英文。按住就是左 Ctrl，快速组合后松手不会多发 Esc。原来的大小写锁定用 Shift 再加 CapsLock。

[点这里直接试两个键](https://lywcoder.github.io/VimTip/)。网页只模拟，不会修改你的键盘。Windows 安装器还没签名，Mac 版还没公证。Mac 上读取的是系统输入源，Ctrl 对应 Control。

[项目源码、下载和权限说明](https://github.com/lywcoder/VimTip)

欢迎告诉我你用的系统、编辑器和输入法。Shift 提示能否准确跟上？CapsLock 在快速敲击时是否顺手？

## B 站 · 30 秒实拍

**标题**　按完 Shift 不用找任务栏了！一个中英提示框，加一颗双用途 CapsLock

| 时间 | 画面 | 口播 |
| --- | --- | --- |
| 0–4 秒 | 写中文注释，镜头在编辑器和任务栏之间切一次 | 每次按完 Shift，你会不会再看一眼右下角？ |
| 4–10 秒 | 用支持 Shift 的输入法，实拍两次切换，依次出现「中」「英」 | 现在看屏幕中央。一个半透明的字，告诉你接下来打的是什么。 |
| 10–15 秒 | 屏幕提示设置里把 650 换成 1000，点预览 | 默认只出现 650 毫秒。嫌快，可以让它多停一会儿。 |
| 15–21 秒 | Neovim 中写完中文注释，轻点 CapsLock，再按 j | 轻点 CapsLock 退出插入模式，同时尝试切回英文。 |
| 21–26 秒 | Windows 试打区选中文字，按住 CapsLock 再敲 C、V | 按住当 Ctrl，快速复制粘贴，松手也不会多发 Esc。 |
| 26–30 秒 | 官网并排展示 Shift 和 CapsLock，点一次 Shift | 搜索 VimTip，不用安装，两个按键都能在网页里试。 |

录屏只使用测试文字，隐藏桌面通知、账户和路径。若使用网页动图，请注明「网页模拟」。简介附官网、下载页、输入法兼容性及签名状态。

## English community post

### VimTip shows 中 or 英 after Shift and turns CapsLock into Esc and Ctrl

I used to glance at the taskbar every time I switched between Chinese comments and code. VimTip briefly shows a translucent 中 or 英 in the center of each display after a solo Shift tap. Your IME handles the switch. VimTip shows the state it can read. On macOS it sees the input source, which may not reflect a third-party IME’s internal mode.

For Vim, I also use CapsLock as Esc on tap and left Ctrl on hold. A tap can request English input when leaving insert mode. A fast chord never sends an extra Esc.

[Try both controls in your browser](https://lywcoder.github.io/VimTip/) · [English guide and source](https://github.com/lywcoder/VimTip/blob/main/README.en.md)

The UI is in Chinese. Windows builds are unsigned and the macOS package is not notarized. I’d love to hear which editors and IMEs work well for you.
