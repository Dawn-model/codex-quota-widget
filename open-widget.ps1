<#
.SYNOPSIS
    启动悬浮窗或恢复已隐藏的横条。
.DESCRIPTION
    已有实例运行时会通知它恢复显示。首次使用前请先运行 install.cmd。
.EXAMPLE
    .\open-widget.ps1
#>
$ErrorActionPreference = 'Stop'
$widget = Join-Path $env:LOCALAPPDATA 'CodexQuotaTools\quota-widget\QuotaWidget.exe'
if (-not (Test-Path -LiteralPath $widget -PathType Leaf)) {
    throw 'The quota widget is not installed. Run install.cmd first.'
}
Start-Process -FilePath $widget -WorkingDirectory (Split-Path -Parent $widget)

