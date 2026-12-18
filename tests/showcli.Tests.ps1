# SHOWCLI tests - seams: index load, lookup, subtree, render, dispatch
$SHOWCLI_NOBOOT = $true
. "$PSScriptRoot\..\src\showcli.ps1"

$TestTree = [ordered]@{
    'Utility 测试' = @(
        @{ Cmd = 'Get-Thing'; Desc = '获取事物' }
        @{ Cmd = 'Set-Thing'; Desc = '设置事物' }
    )
    'Core 测试' = @(
        @{ Cmd = 'Get-Date'; Desc = '获取当前日期' }
    )
    'DSU Theme' = @(
        @{ Cmd = '/day'; Desc = '切换到白天主题' }
    )
}
$TestSubtrees = @{
    'git' = @{
        'Sync pull/push' = @(
            @{ Cmd = 'pull'; Desc = '拉取远程更新并合并到当前分支'; Usage = 'git pull [remote] [branch]'; Example = 'git pull origin main' }
        )
    }
}

Describe 'Import-CliIndex' {
    It 'loads a data file into the tree' {
        $p = Join-Path $env:TEMP ('cli-test-' + [guid]::NewGuid() + '.psd1')
        Set-Content -LiteralPath $p -Value '@{ "A 组" = @( @{ Cmd = "X"; Desc = "说明" } ) }' -Encoding UTF8
        try {
            $t = Import-CliIndex -Path $p
            $t['A 组'][0].Cmd | Should Be 'X'
            $t['A 组'][0].Desc | Should Be '说明'
        }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }

    It 'throws when the data file is missing' {
        { Import-CliIndex -Path (Join-Path $env:TEMP ('missing-' + [guid]::NewGuid() + '.psd1')) } | Should Throw
    }
}

# Seam 1b: the shipped index data is complete and well-formed
Describe 'Shipped cli-index.psd1' {
    It 'contains 62 top-level entries across 5 groups with no duplicates' {
        $t = Import-CliIndex
        $all = @()
        foreach ($g in @($t.Keys)) {
            foreach ($e in @($t[$g])) { $all += $e.Cmd }
        }
        $t.Keys.Count | Should Be 5
        $all.Count | Should Be 62
        @($all | Group-Object | Where-Object Count -gt 1).Count | Should Be 0
    }

    It 'every entry carries a non-empty description' {
        $t = Import-CliIndex
        foreach ($g in @($t.Keys)) {
            foreach ($e in @($t[$g])) {
                $e.Desc | Should Not BeNullOrEmpty
            }
        }
    }

    It 'includes deepcode commands under the DEEPCODE group and drops DSU Theme' {
        $t = Import-CliIndex
        $cmds = @($t['DEEPCODE'] | ForEach-Object { $_.Cmd })
        ($cmds -join ',') | Should Be 'deepcode,/calm,/wind,/vortex,/gravity,/rain,/burst,/ask,/model,/showcli,/help,/exit'
        $t.ContainsKey('DSU Theme') | Should Be $false
    }

    It 'no longer ships the 252 core cmdlets (old inventory dropped)' {
        $t = Import-CliIndex
        (Find-CliEntry -Name 'Get-Date' -Tree $t) | Should Be $null
        (Find-CliEntry -Name 'Set-Content' -Tree $t) | Should Be $null
    }

    It 'ships the curated tool groups' {
        $t = Import-CliIndex
        $t.Keys -contains 'DEV TOOLS' | Should Be $true
        $t.Keys -contains 'SYSTEM' | Should Be $true
        $t.Keys -contains 'FILES' | Should Be $true
        $t.Keys -contains 'LAUNCHERS' | Should Be $true
    }

    It 'ships a git subtree with 6 categories and 24 fully-described leaves' {
        $null = Import-CliIndex
        $git = Find-CliSubtree -Command 'git'
        $null -ne $git | Should Be $true
        @($git.Keys).Count | Should Be 6
        $leafCount = 0
        foreach ($cat in @($git.Keys)) {
            foreach ($leaf in @($git[$cat])) {
                $leafCount++
                $leaf.Cmd | Should Not BeNullOrEmpty
                $leaf.Desc | Should Not BeNullOrEmpty
                $leaf.Usage | Should Not BeNullOrEmpty
                $leaf.Example | Should Not BeNullOrEmpty
            }
        }
        $leafCount | Should Be 24
    }

    It 'ships subtrees for all seven subcommand tools with 65 fully-described leaves' {
        $null = Import-CliIndex
        $expected = @('git', 'conda', 'npm', 'pnpm', 'pip', 'winget', 'netsh') | Sort-Object
        ($script:CliSubtrees.Keys | Sort-Object) -join ',' | Should Be ($expected -join ',')
        $leafCount = 0
        foreach ($cmd in $expected) {
            $tree = Find-CliSubtree -Command $cmd
            $null -ne $tree | Should Be $true
            foreach ($cat in @($tree.Keys)) {
                foreach ($leaf in @($tree[$cat])) {
                    $leafCount++
                    $leaf.Cmd | Should Not BeNullOrEmpty
                    $leaf.Desc | Should Not BeNullOrEmpty
                    $leaf.Usage | Should Not BeNullOrEmpty
                    $leaf.Example | Should Not BeNullOrEmpty
                }
            }
        }
        $leafCount | Should Be 65
    }

    It 'keeps usage templates free of Chinese placeholders' {
        $null = Import-CliIndex
        foreach ($cmd in @($script:CliSubtrees.Keys)) {
            $tree = Find-CliSubtree -Command $cmd
            foreach ($cat in @($tree.Keys)) {
                foreach ($leaf in @($tree[$cat])) {
                    $leaf.Usage | Should Not Match '[\u4e00-\u9fff]'
                }
            }
        }
    }

    It 'gives every subtree-less top-level command a usage template' {
        $t = Import-CliIndex
        foreach ($g in @($t.Keys)) {
            foreach ($e in @($t[$g])) {
                if ($null -ne (Find-CliSubtree -Command $e.Cmd)) { continue }
                $e['Usage'] | Should Not BeNullOrEmpty
            }
        }
    }

    It 'keeps top-level usage templates free of Chinese placeholders' {
        $t = Import-CliIndex
        foreach ($g in @($t.Keys)) {
            foreach ($e in @($t[$g])) {
                foreach ($u in @($e['Usage'])) {
                    $u | Should Not Match '[\u4e00-\u9fff]'
                }
                foreach ($x in @($e['Example'])) {
                    $x | Should Not Match '[\u4e00-\u9fff]'
                }
            }
        }
    }
}

Describe 'Find-CliEntry' {
    It 'finds a command case-insensitively' {
        $r = Find-CliEntry -Name 'get-thing' -Tree $TestTree
        $r.Entry.Cmd | Should Be 'Get-Thing'
        $r.Group | Should Be 'Utility 测试'
    }

    It 'finds a slash-named command' {
        $r = Find-CliEntry -Name '/day' -Tree $TestTree
        $r.Group | Should Be 'DSU Theme'
    }

    It 'returns null for an unknown command' {
        Find-CliEntry -Name 'No-Such' -Tree $TestTree | Should Be $null
    }
}

Describe 'Find-CliSubtree and Find-CliSubEntry' {
    It 'finds a subtree case-insensitively' {
        $null -ne (Find-CliSubtree -Command 'GIT' -Subtrees $TestSubtrees) | Should Be $true
    }

    It 'returns null when a command has no subtree' {
        Find-CliSubtree -Command 'calc' -Subtrees $TestSubtrees | Should Be $null
    }

    It 'finds a leaf and its category' {
        $null = Import-CliIndex
        $r = Find-CliSubEntry -Command 'git' -Name 'pull'
        $r.Category | Should Be 'Sync pull/push'
        $r.Leaf.Usage | Should Be 'git pull [remote] [branch]'
    }

    It 'finds leaves in other subtrees too' {
        $null = Import-CliIndex
        $r = Find-CliSubEntry -Command 'pip' -Name 'freeze'
        $r.Category | Should Be 'Packages'
        $r.Leaf.Usage | Should Be 'pip freeze [> requirements.txt]'
    }
}

Describe 'Format-CliDetail' {
    It 'keeps the Chinese description and uses English fields around it' {
        $entry = @{ Cmd = 'Get-Date'; Desc = '获取当前日期和时间' }
        $out = (Format-CliDetail -Entry $entry -Group 'Microsoft.PowerShell.Utility') -join "`n"
        $out | Should Match 'Get-Date: \[获取当前日期和时间\]'
        $out | Should Match 'Category: Microsoft.PowerShell.Utility'
    }

    It 'advertises the subtree for commands that have one' {
        $script:CliSubtrees = $TestSubtrees
        $entry = @{ Cmd = 'git'; Desc = '版本控制：管理代码仓库与提交' }
        $out = (Format-CliDetail -Entry $entry -Group 'DEV TOOLS') -join "`n"
        $out | Should Match 'Type /showgit for its subcommand tree'
    }

    It 'does not advertise a subtree for plain commands' {
        $script:CliSubtrees = $TestSubtrees
        $entry = @{ Cmd = 'calc'; Desc = '打开计算器' }
        $out = (Format-CliDetail -Entry $entry -Group 'LAUNCHERS') -join "`n"
        $out | Should Not Match 'subcommand tree'
    }

    It 'renders paired usage and example lines for subtree-less commands' {
        $script:CliSubtrees = @{}
        $entry = @{
            Cmd = 'scp'; Desc = '在本地与服务器之间传文件'
            Usage = @('scp <file> user@host:<path>', 'scp user@host:<path> <local>')
            Example = @('scp report.pdf matri@192.168.1.5:~/docs', 'scp matri@192.168.1.5:~/data.csv .')
        }
        $out = (Format-CliDetail -Entry $entry -Group 'DEV TOOLS') -join "`n"
        $out | Should Match 'Usage: scp <file> user@host:<path>'
        $out | Should Match 'Example: scp report.pdf matri@192.168.1.5:~/docs'
        $out | Should Match 'Usage: scp user@host:<path> <local>'
        $out | Should Match 'Example: scp matri@192.168.1.5:~/data.csv .'
    }

    It 'suppresses the usage block for commands that have a subtree' {
        $script:CliSubtrees = $TestSubtrees
        $entry = @{ Cmd = 'git'; Desc = '版本控制：管理代码仓库与提交'; Usage = @('git pull'); Example = @('git pull origin main') }
        $out = (Format-CliDetail -Entry $entry -Group 'DEV TOOLS') -join "`n"
        $out | Should Match 'Type /showgit for its subcommand tree'
        $out | Should Not Match 'Usage: '
    }

    It 'renders a usage-only entry without an example line' {
        $script:CliSubtrees = @{}
        $entry = @{ Cmd = 'calc'; Desc = '打开计算器'; Usage = @('calc') }
        $out = (Format-CliDetail -Entry $entry -Group 'LAUNCHERS') -join "`n"
        $out | Should Match 'Usage: calc'
        $out | Should Not Match 'Example: '
    }

    It 'shows no usage block when the entry has no usage data' {
        $script:CliSubtrees = @{}
        $entry = @{ Cmd = 'calc'; Desc = '打开计算器' }
        $out = (Format-CliDetail -Entry $entry -Group 'LAUNCHERS') -join "`n"
        $out | Should Not Match 'Usage: '
    }
}

Describe 'Format-CliSubUsage' {
    It 'renders the full usage with the Chinese description' {
        $leaf = @{ Cmd = 'pull'; Desc = '拉取远程更新并合并到当前分支'; Usage = 'git pull [remote] [branch]'; Example = 'git pull origin main' }
        $out = (Format-CliSubUsage -Command 'git' -Leaf $leaf -Category 'Sync pull/push') -join "`n"
        $out | Should Match 'git pull: \[拉取远程更新并合并到当前分支\]'
        $out | Should Match 'Usage: git pull \[remote\] \[branch\]'
        $out | Should Match 'Example: git pull origin main'
        $out | Should Match 'Category: Sync pull/push'
    }
}

Describe '/showcli dispatch' {
    It 'runs the interactive top level with no argument' {
        $script:CliTree = $TestTree
        Mock Read-Host { throw 'no terminal' }
        try {
            $out = /showcli
            ($out -join "`n") | Should Match 'CLI INDEX'
            ($out -join "`n") | Should Match 'Interactive mode needs a real terminal'
        }
        finally {
            . "$PSScriptRoot\..\src\showcli.ps1"
            $script:CliTree = $TestTree
        }
    }

    It 'opens the detail when the argument matches a command' {
        $script:CliTree = $TestTree
        $script:CliSubtrees = @{}
        $out = /showcli 'set-thing'
        ($out -join "`n") | Should Match 'Set-Thing: \[设置事物\]'
    }

    It 'advertises the subtree in the detail page' {
        $script:CliTree = @{ 'Core 测试' = @(@{ Cmd = 'git'; Desc = '版本控制：管理代码仓库与提交' }) }
        $script:CliSubtrees = $TestSubtrees
        $out = /showcli 'git'
        ($out -join "`n") | Should Match 'Type /showgit for its subcommand tree'
    }

    It 'enters a subtree with /show<command>' {
        $script:CliTree = $TestTree
        $script:CliSubtrees = $TestSubtrees
        Mock Read-Host { throw 'no terminal' }
        try {
            $out = /showcli '/showgit'
            ($out -join "`n") | Should Match 'GIT'
            ($out -join "`n") | Should Match 'Sync pull/push'
            ($out -join "`n") | Should Match 'Interactive mode needs a real terminal'
        }
        finally {
            . "$PSScriptRoot\..\src\showcli.ps1"
            $script:CliTree = $TestTree
            $script:CliSubtrees = $TestSubtrees
        }
    }

    It 'reports a missing subtree in English' {
        $script:CliTree = $TestTree
        $script:CliSubtrees = @{}
        $out = /showcli '/showcalc'
        ($out -join "`n") | Should Match "No subtree for 'calc'"
    }

    It 'reports an unknown command in English' {
        $script:CliTree = $TestTree
        $out = /showcli 'nope'
        ($out -join "`n") | Should Match 'No command found: nope'
        ($out -join "`n") | Should Match 'Type /showcli for the full index'
    }

    It 'q quits the whole /showcli without throwing' {
        $script:CliTree = $TestTree
        Mock Read-Host { 'q' }
        try {
            { /showcli } | Should Not Throw
        }
        finally {
            . "$PSScriptRoot\..\src\showcli.ps1"
            $script:CliTree = $TestTree
        }
    }
}
