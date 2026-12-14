# Build the CLI index data file from the curated inventory below.
# Each entry is validated against this machine's Get-Command; a missing
# command throws. Run without arguments to write data/cli-index.psd1.
# To add or drop a command: edit the inventory table, then rerun this script.

$ErrorActionPreference = 'Stop'

$inventory = [ordered]@{
    'DEV TOOLS' = @(
        @{ Cmd = 'git';      Desc = '版本控制：管理代码仓库与提交' }
        @{ Cmd = 'winget';   Desc = '命令行安装或卸载软件包' }
        @{ Cmd = 'conda';    Desc = '管理 Python 环境与包' }
        @{ Cmd = 'ssh';      Desc = '远程登录服务器' }
        @{ Cmd = 'scp';      Desc = '在本地与服务器之间传文件' }
        @{ Cmd = 'node';     Desc = '运行 JavaScript 程序' }
        @{ Cmd = 'npm';      Desc = '安装与管理 Node.js 包' }
        @{ Cmd = 'pnpm';     Desc = '高效的 Node.js 包管理器' }
        @{ Cmd = 'python';   Desc = '运行 Python 解释器' }
        @{ Cmd = 'pip';      Desc = '安装与管理 Python 包' }
        @{ Cmd = 'tar';      Desc = '打包或解压归档文件' }
    )
    'SYSTEM' = @(
        @{ Cmd = 'tasklist';   Desc = '列出正在运行的进程' }
        @{ Cmd = 'taskkill';   Desc = '按名字或 PID 结束进程' }
        @{ Cmd = 'shutdown';   Desc = '关机、重启或注销' }
        @{ Cmd = 'ipconfig';   Desc = '查看网络适配器信息' }
        @{ Cmd = 'ping';       Desc = '测试到主机的连通性' }
        @{ Cmd = 'tracert';    Desc = '追踪到达主机的路由' }
        @{ Cmd = 'nslookup';   Desc = '查询域名解析结果' }
        @{ Cmd = 'netsh';      Desc = '配置网络、防火墙等' }
        @{ Cmd = 'powercfg';   Desc = '管理电源计划与休眠' }
        @{ Cmd = 'systeminfo'; Desc = '查看系统硬件软件概况' }
        @{ Cmd = 'schtasks';   Desc = '创建或查看计划任务' }
        @{ Cmd = 'setx';       Desc = '永久设置用户环境变量' }
        @{ Cmd = 'whoami';     Desc = '显示当前用户身份' }
        @{ Cmd = 'clip';       Desc = '把输出复制到剪贴板' }
    )
    'FILES' = @(
        @{ Cmd = 'robocopy'; Desc = '强大的文件复制与同步' }
        @{ Cmd = 'xcopy';    Desc = '复制文件与目录树' }
        @{ Cmd = 'findstr';  Desc = '在文本中搜索字符串' }
        @{ Cmd = 'attrib';   Desc = '查看或修改文件属性' }
        @{ Cmd = 'cipher';   Desc = '加密或擦除磁盘数据' }
        @{ Cmd = 'subst';    Desc = '把路径映射成盘符' }
        @{ Cmd = 'fsutil';   Desc = '文件系统高级管理' }
        @{ Cmd = 'tree';     Desc = '以树状图显示目录结构' }
    )
    'LAUNCHERS' = @(
        @{ Cmd = 'notepad';       Desc = '打开记事本' }
        @{ Cmd = 'calc';          Desc = '打开计算器' }
        @{ Cmd = 'control';       Desc = '打开控制面板' }
        @{ Cmd = 'taskmgr';       Desc = '打开任务管理器' }
        @{ Cmd = 'regedit';       Desc = '打开注册表编辑器' }
        @{ Cmd = 'devmgmt.msc';   Desc = '打开设备管理器' }
        @{ Cmd = 'services.msc';  Desc = '打开服务管理' }
        @{ Cmd = 'eventvwr';      Desc = '打开事件查看器' }
        @{ Cmd = 'diskmgmt.msc';  Desc = '打开磁盘管理' }
        @{ Cmd = 'compmgmt.msc';  Desc = '打开计算机管理' }
        @{ Cmd = 'mspaint';       Desc = '打开画图' }
        @{ Cmd = 'explorer';      Desc = '打开资源管理器' }
        @{ Cmd = 'cleanmgr';      Desc = '打开磁盘清理' }
        @{ Cmd = 'perfmon';       Desc = '打开性能监视器' }
        @{ Cmd = 'resmon';        Desc = '打开资源监视器' }
        @{ Cmd = 'dxdiag';        Desc = '打开 DirectX 诊断' }
        @{ Cmd = 'msinfo32';      Desc = '打开系统信息' }
    )
}

# --- validate every command exists on this machine ---
$missing = @()
foreach ($group in $inventory.Keys) {
    foreach ($entry in $inventory[$group]) {
        if (-not (Get-Command $entry.Cmd -ErrorAction SilentlyContinue)) {
            $missing += ($group + ' / ' + $entry.Cmd)
        }
    }
}
if ($missing.Count -gt 0) {
    throw ("Commands not found on this machine:`n  " + ($missing -join "`n  "))
}

# --- emit data/cli-index.psd1 ---
$outPath = Join-Path $PSScriptRoot '..\data\cli-index.psd1'
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('@{')
$count = 0
foreach ($group in $inventory.Keys) {
    [void]$sb.AppendLine("    '$group' = @(")
    foreach ($entry in $inventory[$group]) {
        $desc = ([string]$entry.Desc) -replace "'", "''"
        [void]$sb.AppendLine("        @{ Cmd = '$($entry.Cmd)'; Desc = '$desc' }")
        $count++
    }
    [void]$sb.AppendLine('    )')
}
[void]$sb.AppendLine("    'DSU Theme' = @(")
[void]$sb.AppendLine("        @{ Cmd = '/day'; Desc = '切换到白天（暖白）主题' }")
[void]$sb.AppendLine("        @{ Cmd = '/night'; Desc = '切换到黑夜（深色）主题' }")
[void]$sb.AppendLine("        @{ Cmd = '/showcli'; Desc = '展示命令行索引树' }")
[void]$sb.AppendLine('    )')
[void]$sb.AppendLine('}')

New-Item -ItemType Directory -Force -Path (Split-Path $outPath) | Out-Null
[System.IO.File]::WriteAllText($outPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($true)))
Write-Host "Wrote $outPath with $count curated commands + 3 theme commands."
