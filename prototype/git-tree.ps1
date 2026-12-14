# PROTOTYPE - git subtree: command -> operation category -> subcommand leaf
# with full usage. THROWAWAY: answers "what should the per-command usage tree
# look like". Run: . .\prototype\git-tree.ps1  then  /showgit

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

$script:GitReset = [string][char]27 + '[0m'
$script:GitOrange = [string][char]27 + '[38;2;255;117;0m'
$script:GitMuted = [string][char]27 + '[38;2;133;132;127m'
$script:GitInk = [string][char]27 + '[38;2;242;241;238m'

function Find-GitLeaf {
    param([string]$Name)
    foreach ($cat in $script:GitTree.Keys) {
        foreach ($leaf in $script:GitTree[$cat]) {
            if ($leaf.Name -ieq $Name) { return @{ Category = $cat; Leaf = $leaf } }
        }
    }
    return $null
}

function Format-GitUsage {
    param($Leaf, [string]$Category)
    $lines = @('')
    $lines += ($script:GitOrange + ('╔═ git ' + $Leaf.Name + ' ' + ('═' * 8)) + $script:GitReset)
    $lines += ('║ git ' + $Leaf.Name + ': [' + $Leaf.Desc + ']')
    $lines += ('║ Usage: ' + $Leaf.Usage)
    $lines += ('║ Example: ' + $Leaf.Example)
    $lines += ('║ Category: ' + $Category)
    $lines += ('╚' + ('═' * 36))
    return $lines
}

function Format-GitTree {
    $lines = @('')
    $lines += ($script:GitOrange + 'GIT' + $script:GitReset)
    $cats = @($script:GitTree.Keys)
    for ($i = 0; $i -lt $cats.Count; $i++) {
        $cat = $cats[$i]
        $isLast = ($i -eq $cats.Count - 1)
        $branch = if ($isLast) { '└─' } else { '├─' }
        $lines += (($script:GitInk + '  {0} {1}' + $script:GitReset) -f $branch, $cat)
        $leaves = @($script:GitTree[$cat])
        for ($j = 0; $j -lt $leaves.Count; $j++) {
            $leaf = $leaves[$j]
            $sub = if ($j -eq $leaves.Count - 1) { '└─' } else { '├─' }
            $prefix = if ($isLast) { '     ' } else { '  │  ' }
            $lines += ('{0} {1} {2}  [{3}]' -f $prefix, $sub, $leaf.Name, $leaf.Desc)
        }
    }
    $lines += ''
    $lines += ($script:GitMuted + 'Full usage: /showgit <子命令>   例: /showgit pull' + $script:GitReset)
    return $lines
}

function /showgit {
    param([string]$Arg)
    if (-not $Arg) {
        Format-GitTree | ForEach-Object { Write-Host $_ }
        return
    }
    $hit = Find-GitLeaf -Name $Arg
    if ($null -eq $hit) {
        Write-Host ("No git subcommand: $Arg")
        return
    }
    Format-GitUsage -Leaf $hit.Leaf -Category $hit.Category | ForEach-Object { Write-Host $_ }
}
