# 如何参与 VimTip

欢迎提交可复现的问题、界面建议和小范围修改。请先阅读[隐私说明](PRIVACY.md)与[第三方组件说明](THIRD_PARTY_NOTICES.md)。当前没有给自有代码新增授权。

1. 从 main 建立分支，保持一个改动对应一个问题。不要提交个人配置、签名证书、缓存或安装产物。
2. Windows 参考[构建步骤](windows/README.md)，执行 `windows/tests/verify.ps1`。安装升级脚本只在 GitHub 的临时 Windows 用户运行。macOS 参考[构建指南](docs/macos.md)。
3. 测试轻点、长按、快速 Ctrl 组合、两种 Shift 顺序、暂停和退出。界面修改请提供去除个人信息的截图、缩放比例和显示分辨率。
4. 网页在 `demo/index.html`，可直接打开。仓库根目录执行 `python -m pip install playwright==1.56.0 pillow`，在已安装 Chrome 和中文字体的环境执行 `python demo/check.py`。生成的 demo-shots 仅用于检查。
5. 在 PR 中说明修改动机、验证结果和未覆盖环境。使用 Issues 报告一般问题，安全问题见 [SECURITY.md](SECURITY.md)。

## 发布约定

Windows 发行文件只上传 GitHub Releases。构建、配置回归、实际安装升级和离线包校验全部通过后，发布工作才可执行。每个版本使用独立标签和发行说明；已存在的版本不覆盖。GitHub Pages 只发布测试通过的单文件网页。
