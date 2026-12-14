# PROTOTYPE - unified interactive /showcli with subcommand subtrees.
# THROWAWAY: answers "does this drill-down interaction feel right".
# Run: . .\prototype\showcli-interactive.ps1  then  /showcli
#
# Interaction model (all prompts in English; descriptions stay Chinese):
#   top level: number = group, command = detail, /show<command> = subtree, q = quit
#   group:     b = back, command = detail, /show<command> = subtree, q = quit
#   subtree:   number = category, b = back, q = quit
#   leaves:    subcommand = full usage, b = back, q = quit

$script:TopTree = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot '..\data\cli-index.psd1')

$script:GitTree = [ordered]@{
    'Repository setup' = @(
        @{ Name = 'init';   Usage = 'git init [目录]';           Desc = '在当前目录初始化 Git 仓库';       Example = 'git init my-project' }
        @{ Name = 'clone';  Usage = 'git clone <url> [目录]';    Desc = '克隆远程仓库到本地';              Example = 'git clone https://github.com/x/y.git' }
    )
    'Sync pull/push' = @(
        @{ Name = 'pull';   Usage = 'git pull [remote] [branch]'; Desc = '拉取远程更新并合并到当前分支';    Example = 'git pull origin main' }
        @{ Name = 'push';   Usage = 'git push [remote] [branch]'; Desc = '把本地提交推送到远程仓库';        Example = 'git push origin main' }
        @{ Name = 'fetch';  Usage = 'git fetch [remote]';         Desc = '拉取远程更新但不合并';            Example = 'git fetch origin' }
        @{ Name = 'remote'; Usage = 'git remote [-v]';            Desc = '查看或管理远程仓库地址';          Example = 'git remote -v' }
    )
    'Commit & staging' = @(
        @{ Name = 'add';    Usage = 'git add <文件|目录>';       Desc = '把改动加入暂存区';                Example = 'git add .' }
        @{ Name = 'commit'; Usage = 'git commit -m "消息"';      Desc = '提交暂存区的改动';                Example = 'git commit -m "fix bug"' }
        @{ Name = 'status'; Usage = 'git status';                Desc = '查看工作区与暂存区状态';          Example = 'git status' }
        @{ Name = 'diff';   Usage = 'git diff [文件]';           Desc = '查看未暂存的改动';                Example = 'git diff src/main.ps1' }
        @{ Name = 'reset';  Usage = 'git reset [--soft|--hard] <commit>'; Desc = '回退提交或改动';         Example = 'git reset --hard HEAD~1' }
        @{ Name = 'restore'; Usage = 'git restore <文件>';       Desc = '撤销工作区的改动';                Example = 'git restore .' }
    )
    'Branching' = @(
        @{ Name = 'branch';  Usage = 'git branch [-a|-d <名字>]'; Desc = '列出、创建或删除分支';          Example = 'git branch -d old-feature' }
        @{ Name = 'checkout'; Usage = 'git checkout <分支>';      Desc = '切换分支或恢复文件';              Example = 'git checkout main' }
        @{ Name = 'switch';  Usage = 'git switch <分支>';         Desc = '切换分支（新版推荐）';            Example = 'git switch -c new-feature' }
        @{ Name = 'merge';   Usage = 'git merge <分支>';          Desc = '把指定分支合并到当前分支';        Example = 'git merge feature-x' }
        @{ Name = 'rebase';  Usage = 'git rebase <分支>';         Desc = '把当前分支变基到指定分支';        Example = 'git rebase main' }
        @{ Name = 'stash';   Usage = 'git stash [pop|list]';      Desc = '暂存当前改动或恢复';              Example = 'git stash pop' }
    )
    'History' = @(
        @{ Name = 'log';    Usage = 'git log [--oneline --graph]'; Desc = '查看提交历史';                 Example = 'git log --oneline --graph' }
        @{ Name = 'show';   Usage = 'git show <commit>';           Desc = '查看某次提交的详细内容';        Example = 'git show HEAD' }
        @{ Name = 'blame';  Usage = 'git blame <文件>';            Desc = '查看文件每行的修改者';          Example = 'git blame src/main.ps1' }
        @{ Name = 'reflog'; Usage = 'git reflog';                  Desc = '查看所有 HEAD 变更记录';        Example = 'git reflog' }
    )
    'Tags & config' = @(
        @{ Name = 'tag';    Usage = 'git tag [-a <名字>]';         Desc = '创建或列出标签';                Example = 'git tag -a v1.0 -m "release"' }
        @{ Name = 'config'; Usage = 'git config [--global] <键>';  Desc = '查看或设置 Git 配置';           Example = 'git config --global user.name' }
    )
}

# subtrees indexed by top-level command name; commands without an entry are leaves
$script:Subtrees = @{ 'git' = $script:GitTree }

$script:R = [string][char]27 + '[0m'
$script:O = [string][char]27 + '[38;2;255;117;0m'
$script:M = [string][char]27 + '[38;2;133;132;127m'
$script:I = [string][char]27 + '[38;2;242;241;238m'

function Find-TopEntry {
    param([string]$Name)
    foreach ($group in @($script:TopTree.Keys)) {
        foreach ($entry in @($script:TopTree[$group])) {
            if ($entry.Cmd -ieq $Name) { return @{ Group = $group; Entry = $entry } }
        }
    }
    return $null
}

function Find-GitLeaf {
    param([string]$Name)
    foreach ($cat in $script:GitTree.Keys) {
        foreach ($leaf in $script:GitTree[$cat]) {
            if ($leaf.Name -ieq $Name) { return @{ Category = $cat; Leaf = $leaf } }
        }
    }
    return $null
}

function Show-CliTop {
    $groups = @($script:TopTree.Keys | Sort-Object)
    while ($true) {
        Write-Host ''
        Write-Host ($script:O + 'CLI INDEX' + $script:R)
        for ($i = 0; $i -lt $groups.Count; $i++) {
            $n = @($script:TopTree[$groups[$i]]).Count
            Write-Host ('  {0}. {1}  ({2})' -f ($i + 1), $groups[$i], $n)
        }
        Write-Host ''
        try { $pick = Read-Host ($script:M + 'Number = group, command = detail, /show<command> = subtree, q = quit' + $script:R) }
        catch { Write-Host 'Interactive mode needs a real terminal.'; return }
        if ($pick -ieq 'q') { return }
        if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $groups.Count) {
            Show-CliGroup -Group $groups[[int]$pick - 1]
            continue
        }
        if ($pick -match '^/show(.+)$') {
            $cmd = $Matches[1]
            if ($script:Subtrees.ContainsKey($cmd)) { Show-Subtree -Command $cmd; continue }
            Write-Host "  No subtree for '$cmd'."
            continue
        }
        $hit = Find-TopEntry -Name $pick
        if ($null -ne $hit) { Show-CliDetail -Hit $hit; continue }
        Write-Host "  Command not found: $pick"
    }
}

function Show-CliGroup {
    param([string]$Group)
    while ($true) {
        Write-Host ''
        Write-Host ($script:O + $Group + $script:R)
        foreach ($entry in @($script:TopTree[$Group])) {
            Write-Host ('  ' + $entry.Cmd + '  [' + $entry.Desc + ']')
        }
        Write-Host ''
        try { $pick = Read-Host ($script:M + 'b = back, q = quit, command = detail, /show<command> = subtree' + $script:R) }
        catch { Write-Host 'Interactive mode needs a real terminal.'; return }
        if ($pick -ieq 'q') { return }
        if ($pick -ieq 'b') { return }
        if ($pick -match '^/show(.+)$') {
            $cmd = $Matches[1]
            if ($script:Subtrees.ContainsKey($cmd)) { Show-Subtree -Command $cmd; return }
            Write-Host "  No subtree for '$cmd'."
            continue
        }
        $hit = Find-TopEntry -Name $pick
        if ($null -ne $hit) { Show-CliDetail -Hit $hit; continue }
        Write-Host "  Command not found: $pick"
    }
}

function Show-CliDetail {
    param($Hit)
    $lines = @('')
    $lines += ($script:O + ('╔═ ' + $Hit.Entry.Cmd + ' ' + ('═' * 10)) + $script:R)
    $lines += ('║ ' + $Hit.Entry.Cmd + ': [' + $Hit.Entry.Desc + ']')
    $lines += ('║ Category: ' + $Hit.Group)
    if ($script:Subtrees.ContainsKey($Hit.Entry.Cmd)) {
        $lines += ('║ Type /show' + $Hit.Entry.Cmd + ' for its subcommand tree.')
    }
    $lines += ('╚' + ('═' * 36))
    $lines | ForEach-Object { Write-Host $_ }
}

function Show-Subtree {
    param([string]$Command)
    $tree = $script:Subtrees[$Command]
    $cats = @($tree.Keys)
    while ($true) {
        Write-Host ''
        Write-Host ($script:O + $Command.ToUpperInvariant() + $script:R)
        for ($i = 0; $i -lt $cats.Count; $i++) {
            $n = @($tree[$cats[$i]]).Count
            Write-Host ('  {0}. {1}  ({2})' -f ($i + 1), $cats[$i], $n)
        }
        Write-Host ''
        try { $pick = Read-Host ($script:M + 'Number = category, b = back, q = quit' + $script:R) }
        catch { Write-Host 'Interactive mode needs a real terminal.'; return }
        if ($pick -ieq 'q') { return }
        if ($pick -ieq 'b') { return }
        if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $cats.Count) {
            Show-Leaves -Command $Command -Category $cats[[int]$pick - 1]
            continue
        }
        Write-Host '  Invalid number.'
    }
}

function Show-Leaves {
    param([string]$Command, [string]$Category)
    $tree = $script:Subtrees[$Command]
    while ($true) {
        Write-Host ''
        Write-Host ($script:O + $Category + $script:R)
        foreach ($leaf in @($tree[$Category])) {
            Write-Host ('  ' + $leaf.Name + '  [' + $leaf.Desc + ']')
        }
        Write-Host ''
        try { $pick = Read-Host ($script:M + 'Subcommand = full usage, b = back, q = quit' + $script:R) }
        catch { Write-Host 'Interactive mode needs a real terminal.'; return }
        if ($pick -ieq 'q') { return }
        if ($pick -ieq 'b') { return }
        $hit = Find-GitLeaf -Name $pick
        if ($null -ne $hit) { Show-GitUsage -Leaf $hit.Leaf -Category $hit.Category; continue }
        Write-Host "  Subcommand not found: $pick"
    }
}

function Show-GitUsage {
    param($Leaf, [string]$Category)
    $lines = @('')
    $lines += ($script:O + ('╔═ git ' + $Leaf.Name + ' ' + ('═' * 8)) + $script:R)
    $lines += ('║ git ' + $Leaf.Name + ': [' + $Leaf.Desc + ']')
    $lines += ('║ Usage: ' + $Leaf.Usage)
    $lines += ('║ Example: ' + $Leaf.Example)
    $lines += ('║ Category: ' + $Category)
    $lines += ('╚' + ('═' * 36))
    $lines | ForEach-Object { Write-Host $_ }
}

function /showcli {
    Show-CliTop
}
