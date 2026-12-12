# MSIX 打包试验

目标是用 Windows SDK 对 x64 桌面入口、图标和打包文件进行基础验证。仓库根目录按 [Windows 构建指南](../../windows/README.md) 生成应用后，执行 `./packaging/msix/verify.ps1`。在临时目录生成未签名测试包，解包并核对可执行文件、许可文本与图标。此流程不安装、不导入证书、不上传测试包。

## 正式发布前仍需完成

- 使用所有者 Partner Center 的真实包标识替换占位值，说明需要 runFullTrust 的理由。
- 在隔离 Windows 10、11 环境验证签名后的安装、升级、卸载、托盘、全局组合键、中英文切换和多屏提示。
- 目前的启动项沿用传统快捷方式，需要验证打包后的启动项声明与用户授权，避免依赖安装目录中的版本路径。验证新旧设置文件的可见性和自启动迁移。
- 真实商店安装验证完成前，GitHub 上只推荐正式 Setup，不把打包测试通过称为微软商店认证。

[微软桌面应用打包说明](https://learn.microsoft.com/windows/msix/desktop/desktop-to-uwp-manual-conversion) · [MakeAppx](https://learn.microsoft.com/windows/msix/package/create-app-package-with-makeappx-tool)
