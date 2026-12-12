# Codex 额度悬浮窗 · Windows

| v2.1.1 · 横向，向上展开 | v2.0.2 · 竖向，向右展开 |
| :---: | :---: |
| ![v2.1.1 白底金边横条，详情在上方展开](preview/浅色详情预览.png) | ![v2.0.2 粉色竖条，详情在右侧展开](preview/v2.0.2.png) |
| **[下载 v2.1.1 · Windows x64](https://github.com/Dawn-model/codex-quota-widget/releases/download/v2.1.1/CodexQuotaWidget-v2.1.1-Windows-x64.zip)** | **[下载 v2.0.2 · Windows x64](https://github.com/Dawn-model/codex-quota-widget/releases/download/v2.0.2/CodexQuotaWidget-v2.0.2-Windows-x64.zip)** |

两张图使用相同的示例数据。圆环和百分比表示剩余额度，下方显示重置时间。

## 选哪个版本？

- **v2.1.1（最新版）** 适合新版 Codex。横条默认放在左下角用户名和用量图标之间，左侧显示 5 小时额度，右侧显示周额度。单击向上展开，右键可以恢复默认位置。金色边框搭配白色或深灰色背景，额度数字与圆环同色。此版本修复了卸载按钮出现黑底的问题。
- **v2.0.2（保留版）** 适合侧边仍有空白区域、偏好粉色竖条的用户。卡片默认放在原生用量图标右侧，单击向右展开。卸载时请使用该版本安装包里的 `uninstall.cmd`。

主分支提供 v2.1.1 的源码和已编译程序。两个版本共用安装路径，安装另一个版本会替换当前版本。[查看全部发布记录](https://github.com/Dawn-model/codex-quota-widget/releases)

## 安装或更新

1. 在 Windows 10/11 x64 上打开并登录 Codex 桌面版，确保本机 Codex CLI 已登录。
2. 点击上表中所需版本的下载链接，完整解压 ZIP。
3. 双击 **`install.cmd`**，切回 Codex 并展开左侧栏。安装器会启动悬浮窗，创建开机启动项和桌面快捷方式“打开额度状态栏”。

升级会先备份旧程序和启动快捷方式到 `%LOCALAPPDATA%\CodexQuotaTools\backups`，保留已有查询脚本和配置。横版首次启动时自动定位，不沿用竖版坐标。安装路径为 `%LOCALAPPDATA%\CodexQuotaTools\quota-widget\QuotaWidget.exe`。

## v2.1.1 操作

- **展开与收起**　单击横条查看套餐、重置时间、可用重置卡、每张卡的到期时间和订阅到期时间。再次单击横条或点击面板外部即可收起。
- **移动**　按住左键拖动后，程序会记住相对 Codex 窗口的位置。右键选择“恢复默认位置”即可重新跟随用量图标。
- **刷新**　右键选择“立即刷新”。查询失败时保留最近一次读数，鼠标悬停可查看刷新提示。没有数据时显示“—”。
- **恢复显示**　双击桌面快捷方式，或按 Ctrl+Alt+Q。Pro 套餐沿用仅显示周额度的布局。
- **卸载**　点击详情右下角的垃圾桶，在确认框选择“是”。默认选项为“否”。也可双击安装包中的 `uninstall.cmd` 直接卸载。程序仅移除悬浮窗文件、位置记录、显示缓存和目标匹配的快捷方式。保留 Codex、账号、独立的 `quota-timer` 目录、升级备份和下载包。

<details>
<summary>查看 v2.1.1 深色模式</summary>

![v2.1.1 深色模式](preview/深色详情预览.png)

</details>

## 数据与隐私

额度约每 5 秒通过本机 Codex CLI 的 `account/rateLimits/read` 读取，重置时间使用中国标准时间。每隔约 5 分钟，程序使用当前用户本机的 Codex 登录凭据，向 ChatGPT 查询[重置卡](https://chatgpt.com/backend-api/wham/rate-limit-reset-credits)和[订阅权益](https://chatgpt.com/backend-api/accounts/check/v4-2023-04-27)。订阅到期时间按系统时区显示，实际续费以账号页面为准。程序不兑换重置卡，也不创建定时唤醒任务。接口可能因账户类型或客户端更新而不可用。请勿分享凭据、运行缓存或个人配置。

## 编译与检查

在 Windows PowerShell 中运行 `./source/build.ps1`，需要 .NET Framework 4.x 的 C# 编译器和 UI Automation 程序集。运行 `./status.ps1` 可查看安装路径与刷新状态。详细排查步骤见[安装指南](安装指南.md)。
