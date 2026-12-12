# 编译与自测

在 Windows x64 上打开 Windows PowerShell，切换到本目录。编译需要 .NET Framework 4.x 的 C# 编译器和 UI Automation 程序集。

```powershell
.\build.ps1
```

编译结果会覆盖仓库内的 `quota-widget\QuotaWidget.exe`，不会替换本机已安装的版本。

| 文件 | 用途 |
| --- | --- |
| [QuotaWidget.cs](QuotaWidget.cs) | 绘制横条和详情，处理定位、拖动、刷新及卸载确认。 |
| [NativeQuotaWake.cs](NativeQuotaWake.cs) | 保留原有的唤醒检测代码和测试入口。日常额度显示不启动自动唤醒。 |
| [widget.manifest](widget.manifest) | 声明程序的运行权限和 DPI 感知设置。 |
| [build.ps1](build.ps1) | 查找编译器和依赖程序集，生成 Windows 可执行文件。 |

## 在临时目录运行布局自测

```powershell
$testDir = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ([guid]::NewGuid().ToString()))
$exe = Copy-Item ..\quota-widget\QuotaWidget.exe -Destination $testDir.FullName -PassThru
Start-Process -FilePath $exe.FullName -ArgumentList '--self-test' -Wait
Get-Content (Join-Path $testDir.FullName 'test-result.txt')
```

自测会检查横条定位、面板展开方向、卸载按钮背景和窗口跟随行为。结果以 `PASS` 或 `FAIL` 开头。
