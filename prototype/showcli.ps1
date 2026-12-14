# PROTOTYPE - /showcli CLI index tree. THROWAWAY: answers "what should the tree
# look like and how do you 'open' a node". Three structurally different variants:
#   /showcli          -> Variant B (index tree + subcommand detail)
#   /showcli A        -> Variant A (two-stage guided drill-down)
#   /showcli C        -> Variant C (OSC 8 hyperlink tree, Ctrl+Click in WT)
#   /showcli <cmd>    -> detail page for one command (e.g. /showcli /clear)
# Data below is DEMO data; the real command inventory is not decided yet.

# ---------- demo data ----------
$script:PrototypeCliTree = [ordered]@{
    '主题切换' = @(
        @{ Cmd = '/day';     Desc = '切换到白天（暖白）主题' }
        @{ Cmd = '/night';   Desc = '切换到黑夜（深色）主题' }
    )
    'CLI 索引' = @(
        @{ Cmd = '/showcli'; Desc = '展示本命令行索引树' }
    )
    '会话控制' = @(
        @{ Cmd = '/clear';   Desc = '清除当前终端屏幕输出' }
        @{ Cmd = '/reload';  Desc = '重新加载 PowerShell 配置文件（演示占位）' }
    )
    '导航' = @(
        @{ Cmd = '/repo';    Desc = '跳转到 powershell-theme 仓库目录（演示占位）' }
    )
}

# demo doc URLs (Variant C)
$script:PrototypeCliUrl = @{
    '/day'     = 'https://github.com/TianruiDai/powershell-theme#%E7%94%A8%E6%B3%95'
    '/night'   = 'https://github.com/TianruiDai/powershell-theme#%E7%94%A8%E6%B3%95'
    '/showcli' = 'https://github.com/TianruiDai/powershell-theme'
    '/clear'   = 'https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/clear-host'
    '/reload'  = 'https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_profiles'
    '/repo'    = 'https://github.com/TianruiDai/powershell-theme'
}

$script:PrototypeReset = [string][char]27 + '[0m'
$script:PrototypeOrange = [string][char]27 + '[38;2;255;117;0m'
$script:PrototypeMuted = [string][char]27 + '[38;2;122;120;115m'
$script:PrototypeInk = [string][char]27 + '[38;2;10;10;10m'

function Get-PrototypeCmd {
    param([string]$Name)
    foreach ($group in $script:PrototypeCliTree.Keys) {
        foreach ($entry in $script:PrototypeCliTree[$group]) {
            if ($entry.Cmd -ieq $Name) { return $entry }
        }
    }
    return $null
}

function Get-PrototypeGroupOf {
    param([string]$Name)
    foreach ($group in $script:PrototypeCliTree.Keys) {
        foreach ($entry in $script:PrototypeCliTree[$group]) {
            if ($entry.Cmd -ieq $Name) { return $group }
        }
    }
    return $null
}

# ---------- Variant A: two-stage guided drill-down ----------
function Show-PrototypeVariantA {
    Write-Host ''
    Write-Host ("$script:PrototypeOrange" + 'CLI 索引' + "$script:PrototypeReset")
    $groups = @($script:PrototypeCliTree.Keys)
    for ($i = 0; $i -lt $groups.Count; $i++) {
        $n = $script:PrototypeCliTree[$groups[$i]].Count
        Write-Host ("  {0}. {1}  ({2})" -f ($i + 1), $groups[$i], $n)
    }
    Write-Host ''
    while ($true) {
        try { $pick = Read-Host ($script:PrototypeMuted + '输入分类编号，q 退出' + $script:PrototypeReset) }
        catch { Write-Host '变体 A 是交互式向导，请在交互终端里体验'; return }
        if ($pick -ieq 'q') { return }
        if ($pick -notmatch '^\d+$' -or [int]$pick -lt 1 -or [int]$pick -gt $groups.Count) {
            Write-Host '  编号无效'
            continue
        }
        $group = $groups[[int]$pick - 1]
        Write-Host ''
        Write-Host ("$script:PrototypeOrange" + $group + "$script:PrototypeReset")
        foreach ($entry in $script:PrototypeCliTree[$group]) {
            Write-Host ("  {0}  {1}: [{2}]" -f $entry.Cmd, $entry.Cmd, $entry.Desc)
        }
        Write-Host ''
        while ($true) {
            try { $cmdPick = Read-Host ($script:PrototypeMuted + '输入命令名看详情（如 /day），b 返回，q 退出' + $script:PrototypeReset) }
            catch { Write-Host '变体 A 需要交互终端'; return }
            if ($cmdPick -ieq 'q') { return }
            if ($cmdPick -ieq 'b') { break }
            $entry = Get-PrototypeCmd -Name $cmdPick
            if ($null -eq $entry) { Write-Host '  未收录该命令'; continue }
            Write-Host ''
            Show-PrototypeDetail -Entry $entry
            Write-Host ''
        }
    }
}

# ---------- Variant B: full index tree + subcommand detail ----------
function Show-PrototypeVariantB {
    Write-Host ''
    Write-Host ("$script:PrototypeOrange" + 'CLI 索引树' + "$script:PrototypeReset")
    $groups = @($script:PrototypeCliTree.Keys)
    for ($i = 0; $i -lt $groups.Count; $i++) {
        $group = $groups[$i]
        $isLast = ($i -eq $groups.Count - 1)
        $branch = if ($isLast) { '└─' } else { '├─' }
        Write-Host (("$script:PrototypeInk" + "  {0} {1}" + "$script:PrototypeReset") -f $branch, $group)
        $entries = $script:PrototypeCliTree[$group]
        for ($j = 0; $j -lt $entries.Count; $j++) {
            $e = $entries[$j]
            $sub = if ($j -eq $entries.Count - 1) { '└─' } else { '├─' }
            $prefix = if ($isLast) { '     ' } else { '  │  ' }
            Write-Host ("{0} {1}{2}: [{3}]" -f $prefix, $sub, $e.Cmd, $e.Desc)
        }
    }
    Write-Host ''
    Write-Host ($script:PrototypeMuted + '点开详情: /showcli <命令名>   例: /showcli /clear' + $script:PrototypeReset)
    Write-Host ($script:PrototypeMuted + '切换原型变体: /showcli A | /showcli C' + $script:PrototypeReset)
}

# ---------- Variant C: OSC 8 hyperlink tree ----------
function Show-PrototypeVariantC {
    Write-Host ''
    Write-Host ("$script:PrototypeOrange" + 'CLI 索引树（Ctrl+点击命令名打开文档）' + "$script:PrototypeReset")
    $groups = @($script:PrototypeCliTree.Keys)
    for ($i = 0; $i -lt $groups.Count; $i++) {
        $group = $groups[$i]
        $isLast = ($i -eq $groups.Count - 1)
        $branch = if ($isLast) { '└─' } else { '├─' }
        Write-Host (("$script:PrototypeInk" + "  {0} {1}" + "$script:PrototypeReset") -f $branch, $group)
        $entries = $script:PrototypeCliTree[$group]
        for ($j = 0; $j -lt $entries.Count; $j++) {
            $e = $entries[$j]
            $sub = if ($j -eq $entries.Count - 1) { '└─' } else { '├─' }
            $prefix = if ($isLast) { '     ' } else { '  │  ' }
            $url = $script:PrototypeCliUrl[$e.Cmd]
            $osc = [string][char]27 + "]8;;$url" + [string][char]27 + '\'
            $close = [string][char]27 + ']8;;' + [string][char]27 + '\'
            Write-Host ("{0} {1}{2}{3}: [{4}]{5}" -f $prefix, $sub, $osc, $e.Cmd, $e.Desc, $close)
        }
    }
    Write-Host ''
    Write-Host ($script:PrototypeMuted + '切换原型变体: /showcli A | /showcli B' + $script:PrototypeReset)
}

# ---------- detail page ----------
function Show-PrototypeDetail {
    param($Entry)
    $group = Get-PrototypeGroupOf -Name $Entry.Cmd
    Write-Host ("$script:PrototypeOrange" + ('╔═ ' + $Entry.Cmd + ' ' + '═' * 10) + "$script:PrototypeReset")
    Write-Host ('║ ' + $Entry.Cmd + ': [' + $Entry.Desc + ']')
    Write-Host ('║ 分类: ' + $group)
    Write-Host ('║ 用法: 直接在提示符输入 ' + $Entry.Cmd)
    Write-Host ('╚' + '═' * 24)
}

# ---------- /showcli command ----------
function /showcli {
    param([string]$Arg)
    if (-not $Arg) {
        Show-PrototypeVariantB
        return
    }
    if ($Arg -ieq 'A') {
        Show-PrototypeVariantA
        return
    }
    if ($Arg -ieq 'B') { Show-PrototypeVariantB; return }
    if ($Arg -ieq 'C') { Show-PrototypeVariantC; return }
    $entry = Get-PrototypeCmd -Name $Arg
    if ($null -eq $entry) {
        Write-Host ("未收录命令: $Arg")
        return
    }
    Show-PrototypeDetail -Entry $entry
}
