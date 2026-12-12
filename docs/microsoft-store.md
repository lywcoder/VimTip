# VimTip 的 SmartScreen 与 Microsoft Store 发布指南

更新于 2026-12-12，适用于 Windows x64 桌面版。这里记录的是上架步骤，目前公开发行的是 [GitHub 上的 1.2.0 Setup](https://github.com/lywcoder/VimTip/releases/tag/v1.2.0)。

## 先选分发方式

| 用户在哪里安装 | 发布者需要做什么 | 用户会看到什么 |
| --- | --- | --- |
| Microsoft Store 的 MSIX | 使用商店身份打包，完成认证，微软对商店分发的包重新签名 | 从商店安装时不触发下载文件的 SmartScreen 信誉警告 |
| Microsoft Store 的 EXE / MSI | 自行给安装器和包含的可执行文件做受信任的 Authenticode 签名，并满足安装程序提交要求 | 商店安装与直接下载是两条不同路径，权限提示仍可能出现 |
| GitHub Releases 的 Setup | 使用可信代码签名证书或符合所在地资格的签名服务，保持发布者身份稳定，附可信时间戳 | 数字签名能确认发布者，不能保证新文件从第一次下载起就无提示 |

VimTip 推荐首选 **Microsoft Store + MSIX**，继续给熟悉 GitHub 的用户保留 Setup。上架成功后，把网站主按钮改为实际商店链接，保留 GitHub 备用下载。微软不会替原有的 GitHub 文件补签。不要关闭 SmartScreen、要求用户导入开发证书，或仅为了消除警告购买 EV 证书。

若屏幕上写的是「是否允许此应用对设备进行更改」，这是 UAC 权限确认。若安全中心给出了具体威胁名称，应暂停分发并核实；不要把所有拦截都当作信誉不足。

[微软的 SmartScreen 说明](https://learn.microsoft.com/windows/apps/package-and-deploy/smartscreen-reputation) · [代码签名方式对照](https://learn.microsoft.com/windows/apps/package-and-deploy/code-signing-options)

## 第一步　本人注册开发者账号

1. 从 [Microsoft Store 开发者官网](https://storedeveloper.microsoft.com/) 进入 **Get started for free**。个人非商业项目可选 **Individual developer**。若代表公司或以企业名义发行，请按实际情况选择。个人账号不能直接改成公司账号。
2. 使用长期持有的 Microsoft 账号，选择真实国家或地区。新个人注册流程在受支持市场免注册费。出现收费页时先核对入口、账号类型和地区。
3. 按页面提示完成身份验证，可能需要手机、本人证件和自拍。只在微软指定的验证流程中处理这些资料，切勿上传到 GitHub 或发送给他人。
4. 核对公开的发布者名称，确认开发者协议后进入 **Partner Center → Apps and games**。已有账号可直接进入 [Partner Center](https://partner.microsoft.com/dashboard)。

[个人注册说明](https://learn.microsoft.com/windows/apps/publish/whats-new-individual-developer) · [账号类型与开通步骤](https://learn.microsoft.com/windows/apps/publish/partner-center/open-a-developer-account?tabs=individual)

## 第二步　保留名称，取出商店包身份

1. 在 **Apps and games** 点击 **New product → MSIX or PWA app**，不要选择 EXE/MSI 提交通道。
2. 输入 **VimTip** 并点 **Check availability**。可用时选 **Reserve product name**。如果已被占用，可考虑 **VimTip Keyboard**，以后台实际结果为准。微软的名称保留期为三个月，未使用会释放。
3. 进入产品的 **Product identity**，通常位于 **Product management** 下。把下表的三个值逐字复制到商店打包配置。另记下实际保留的产品显示名。

| 后台字段 | 在 AppxManifest.xml 中的位置 |
| --- | --- |
| Package/Identity/Name | Identity 的 Name |
| Package/Identity/Publisher | Identity 的 Publisher，保留完整的 CN=… |
| Package/Properties/PublisherDisplayName | Properties 下的 PublisherDisplayName |

这些值用于构建身份。不要把商店 ID、包系列名、登录邮箱或自行拟定的名称填进这三项。交接构建只需这些字段及保留名称，不需要密码、证件、验证码、私钥或访问令牌。

[预留名称](https://learn.microsoft.com/windows/apps/publish/publish-your-app/msix/reserve-your-apps-name) · [微软上架核对表](https://learn.microsoft.com/windows/apps/publish/store-readiness-checklist)

## 第三步　把打包试验改成可提交的商店版

现有 [MSIX 分支](https://github.com/lywcoder/VimTip/tree/windows/msix-probe/packaging/msix) 在 [云端测试](https://github.com/lywcoder/VimTip/actions/runs/48922480789) 中完成 MakeAppx 打包、解包和载荷哈希比对。尚未进行安装注册、真机兼容性测试或微软审核。

- 现有清单里的 `VimTip.PackagingTest` 与 `CN=VimTip Packaging Test` 是测试值。替换三项包身份，更新应用显示名和图标，按后台保留的名称填写。首个正式包可按实际版本使用四段版本号，例如 `1.2.0.0`。后续更新增加版本号。
- 从 Release 构建的 VimTip.exe、图标、必要运行库和许可文件生成 x64 包。不要直接向 MSIX 通道上传 Setup.exe，也不要改文件后缀。测试脚本仅向临时目录写包，正式工作流还需导出商店提交文件。
- 传统版使用启动目录快捷方式。商店版需要评估并适配 [StartupTask](https://learn.microsoft.com/uwp/api/windows.applicationmodel.startuptask)，尊重用户在 Windows 中关闭自启的选择。检查包内文件和用户配置的路径，以及升级后旧快捷方式是否失效。
- 先决定旧版迁移策略。测试旧 Setup 与商店版共存、启动互斥、用户设置导入及卸载。不要让两个实例重复映射同一键盘。
- 清单中的 `runFullTrust` 属于受限能力。它用于运行 Win32 桌面进程，不代表自动取得管理员权限。提交时按实际需要说明用途，最终由微软审核。

[桌面应用手工打包](https://learn.microsoft.com/windows/msix/desktop/desktop-to-uwp-manual-conversion) · [受限能力](https://learn.microsoft.com/windows/apps/package-and-deploy/app-capability-declarations#restricted-capabilities)

## 第四步　安装测试与认证预检

在隔离的 Windows 10 / 11 x64 测试机上安装正式配置的候选包。本地测试如需开发证书，仅用于测试设备。商店分发的 MSIX 不需要购买商用签名证书。

- [ ] 用标准用户首次启动，检查托盘、退出、暂停与恢复。
- [ ] 开启「输入法状态」，在记事本中单按 Shift。对照输入法实际状态验证「中／英」，确认多屏提示、650 毫秒自动隐藏及不抢焦点。再测试不支持的输入法。
- [ ] 测试 CapsLock 轻点、长按、快速 Ctrl+C、Shift 后接 CapsLock、物理 Esc 与开关。退出后确认无修饰键残留。
- [ ] 测试深浅色、键盘导航、125% / 150% / 200% 缩放、登录启动、更新和卸载。
- [ ] 用 Windows SDK 的 **Windows App Certification Kit** 检查已安装的候选包，保存报告并处理失败项。通过本地检查仍需线上认证。

## 第五步　提交商店资料

在产品页创建提交，按 Partner Center 实际显示的必填项填写。

| 栏目 | VimTip 填写建议 |
| --- | --- |
| Pricing and availability | 个人免费版可设为 Free，按计划选择市场。首次发布可选认证通过后手动发布 |
| Properties | 选择适合的实用工具或效率类别，填写官网、技术支持和隐私政策 |
| Age ratings | 如实完成问卷 |
| Packages | 上传商店构建输出，支持 .msix，微软推荐可用时上传 .msixupload。核对 x64、最低系统版本和包身份 |
| Store listings | 先提供简体中文文案。至少一张真实截图，建议四张。检查截图尺寸、图标和产品名称 |
| Submission options | 完成受限能力说明与审核操作步骤，确认所有必填项后提交 |

**可用链接**

- 官网　https://lywcoder.github.io/VimTip/
- 支持　https://github.com/lywcoder/VimTip/issues
- 隐私说明草稿　https://github.com/lywcoder/VimTip/blob/main/PRIVACY.md

打包的 Win32 桌面应用需要隐私政策网址。提交前按实际商店版更新隐私说明，核对输入事件、当前应用名称、配置位置、保留与清理方式、网络传输和联系渠道，确保未登录也能访问。审核截图请实拍商店候选版，分别展示「中／英」浮层、试打与键位识别、提示配置和浅色设置。不要拿网页模拟图代替应用实拍。

[商店提交字段](https://learn.microsoft.com/windows/apps/publish/publish-your-app/msix/create-app-submission) · [上传软件包](https://learn.microsoft.com/windows/apps/publish/publish-your-app/msix/upload-app-packages) · [商店政策](https://learn.microsoft.com/windows/apps/publish/store-policies)

### 简介草稿

VimTip 在你轻点 Shift 后，用屏幕中央的半透明「中／英」提示显示可识别的输入法状态。轻点 CapsLock 发送 Esc 并尝试切回英文，按住则作为左 Ctrl。支持多屏提示、时长调整和托盘暂停。输入法状态识别取决于系统与输入法支持。

### runFullTrust 说明草稿

> VimTip uses a Win32 desktop process to provide user-controlled keyboard remapping across desktop applications. It uses keyboard and mouse hooks to distinguish a CapsLock tap from a Ctrl chord, reads the active input method where supported, and displays a non-activating overlay on each monitor. Users can pause the mapping or exit from the tray. The app does not transmit typed text or keystrokes. It does not require administrator privileges for normal operation.

### 审核备注草稿

> No sign-in is required. Launch VimTip and open the tray settings. Under 屏幕提示, preview 中 to verify the overlay without an IME. For live switching, use an IME configured for Shift toggling, such as Microsoft Pinyin. In Notepad, tap Shift alone. The indicator disappears after 650 ms by default. In 键位与测试, select sample text and use CapsLock+C and CapsLock+V. Tap CapsLock alone to send Esc. Use the tray menu to pause or exit. Input state detection depends on the IME.

提交前按候选包实测结果校对草稿。认证后，如果选择了手动发布，还需执行发布。在一台干净设备通过真实商店链接安装成功之后，再把官网主下载按钮切到商店。

## 继续分发 GitHub Setup 时怎样签名

将来有受公众信任的代码签名身份后，调整 `windows/installer/build.ps1`，先签名 VimTip.exe 和 Uninstall.exe，再压缩嵌入，最后签名 Setup。使用 SHA-256 和签名服务提供的可信 RFC 3161 时间戳。完成签名后再生成 SHA256SUMS.txt。不要把私钥或密码写入脚本和仓库，不要覆盖已经发布的 1.2.0，使用新版本发行。

在安装了 Windows SDK 的开发者终端中，可用以下命令确认发布者、签名有效性和文件摘要。把路径换成实际文件名。

```powershell
$file = '.\VimTip-1.2.0-Setup-x64.exe'
Get-AuthenticodeSignature -FilePath $file | Format-List Status,SignerCertificate,TimeStamperCertificate
Get-FileHash -Path $file -Algorithm SHA256
signtool verify /pa /v $file
```

现有 1.2.0 预期为 NotSigned，最后一条签名验证会失败。日后正式签名版本应显示 Valid，同时核对证书发布者与时间戳。哈希只能验证文件是否与发行记录一致。即使签名通过，直接下载的新文件仍可能触发信誉提示。

[SignTool 参数与验证](https://learn.microsoft.com/windows/win32/seccrypto/signtool)
