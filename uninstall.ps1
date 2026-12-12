<#
.SYNOPSIS
    核对快捷方式目标并清理悬浮窗文件。
.DESCRIPTION
    只移除指向当前安装程序的快捷方式，保留独立查询工具、备份和其他文件。
.PARAMETER KeepFiles
    仅停止悬浮窗并移除它的快捷方式，保留已安装的程序文件。
.PARAMETER WaitForPid
    供悬浮窗内部卸载流程使用，等待指定进程退出后再清理文件。
#>
param(
    [int]$WaitForPid = 0,
    [switch]$KeepFiles,
    [string]$InstallRoot = (Join-Path $env:LOCALAPPDATA 'CodexQuotaTools'),
    [string]$StartupDirectory = [Environment]::GetFolderPath('Startup'),
    [string]$DesktopDirectory = [Environment]::GetFolderPath('Desktop')
)
$ErrorActionPreference='Stop'
try {
    $folder = [IO.Path]::GetFullPath((Join-Path $InstallRoot 'quota-widget'))
    if ($WaitForPid -gt 0) {
        # The in-app action always operates on its own installation.
        if ((Split-Path -Leaf $PSScriptRoot) -ne 'quota-widget') { throw 'Unexpected widget directory.' }
        $folder = $PSScriptRoot
        $record = Join-Path $folder 'shortcuts.json'
        if (Test-Path -LiteralPath $record -PathType Leaf) {
            $dirs = Get-Content -LiteralPath $record -Encoding UTF8 -Raw | ConvertFrom-Json
            $StartupDirectory = $dirs.startup
            $DesktopDirectory = $dirs.desktop
        }
    }
    $widget = Join-Path $folder 'QuotaWidget.exe'
    foreach ($dir in @((Split-Path -Parent $folder),$folder)) {
        if ((Test-Path -LiteralPath $dir) -and ((Get-Item -LiteralPath $dir -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Cannot uninstall through a directory link: $dir"
        }
    }
    if ($WaitForPid -gt 0) {
        $parent = Get-Process -Id $WaitForPid -ErrorAction SilentlyContinue
        if ($parent) {
            if ($parent.Path -ne $widget) { throw 'Unexpected caller.' }
            if (-not $parent.WaitForExit(15000)) { throw 'Widget did not exit.' }
        }
    } else {
        foreach ($running in @(Get-Process -Name QuotaWidget -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $widget })) {
            $running.Kill()
            if (-not $running.WaitForExit(15000)) { throw 'Widget did not exit.' }
        }
    }
    $shell = New-Object -ComObject WScript.Shell
    foreach ($link in @((Join-Path $StartupDirectory 'CodexQuotaWidget.lnk'),(Join-Path $DesktopDirectory '打开额度状态栏.lnk'))) {
        if (Test-Path -LiteralPath $link -PathType Leaf) {
            if ($shell.CreateShortcut($link).TargetPath -eq $widget) {
                Remove-Item -LiteralPath $link -Force
            } else { Write-Warning "Unrelated shortcut preserved: $link" }
        }
    }
    if (-not $KeepFiles) {
        foreach ($name in @('QuotaWidget.exe','credit-details.ps1','horizontal-position.json','sidebar-position.json','position.json','display-status.json','button-probe.txt','card-layer-error.txt','shortcuts.json','remove-widget.ps1')) {
            $file=Join-Path $folder $name
            if (Test-Path -LiteralPath $file -PathType Leaf) {
                $deadline=[DateTime]::UtcNow.AddSeconds(8)
                while ($true) {
                    try { Remove-Item -LiteralPath $file -Force; break }
                    catch {
                        if ([DateTime]::UtcNow -ge $deadline) { throw }
                        Start-Sleep -Milliseconds 250
                    }
                }
            }
        }
        if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) {
            [IO.Directory]::Delete($folder,$false)
        }
    }
    Write-Output 'Widget removed. Quota timer, backups and unrelated files preserved.'
} catch {
    if ($WaitForPid -gt 0) {
        Add-Type -AssemblyName System.Windows.Forms
        [void][System.Windows.Forms.MessageBox]::Show("卸载未完成，请使用安装包内的 uninstall.cmd 重试。"+[Environment]::NewLine+$_.Exception.Message,'Codex 额度悬浮窗')
    }
    throw
}
