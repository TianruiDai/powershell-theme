# SHOWCLI tests - five seams: index load, lookup, group render, detail render, dispatch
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
    'DSU 主题' = @(
        @{ Cmd = '/day'; Desc = '切换到白天主题' }
    )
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
    It 'contains 255 entries across 4 groups with no duplicates' {
        $t = Import-CliIndex
        $all = @()
        foreach ($g in @($t.Keys)) {
            foreach ($e in @($t[$g])) { $all += $e.Cmd }
        }
        $t.Keys.Count | Should Be 4
        $all.Count | Should Be 255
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

    It 'includes the DSU theme commands' {
        $t = Import-CliIndex
        $cmds = @($t['DSU 主题'] | ForEach-Object { $_.Cmd })
        ($cmds -join ',') | Should Be '/day,/night,/showcli'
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
        $r.Group | Should Be 'DSU 主题'
    }

    It 'returns null for an unknown command' {
        Find-CliEntry -Name 'No-Such' -Tree $TestTree | Should Be $null
    }
}

Describe 'Format-CliIndex' {
    It 'lists groups with their command counts' {
        $out = (Format-CliIndex -Tree $TestTree) -join "`n"
        $out | Should Match 'Utility 测试'
        $out | Should Match '\(2\)'
        $out | Should Match 'Core 测试'
        $out | Should Match 'DSU 主题'
        $out | Should Match '\(1\)'
    }
}

Describe 'Format-CliGroup' {
    It 'renders entries in the 命令: [说明] format' {
        $out = (Format-CliGroup -Group 'Utility 测试' -Tree $TestTree) -join "`n"
        $out | Should Match 'Get-Thing: \[获取事物\]'
        $out | Should Match 'Set-Thing: \[设置事物\]'
    }

    It 'throws for an unknown group' {
        { Format-CliGroup -Group '不存在' -Tree $TestTree } | Should Throw
    }
}

Describe 'Format-CliDetail' {
    It 'renders the detail box with the format spec' {
        $entry = @{ Cmd = '/clear'; Desc = '清除当前终端屏幕输出' }
        $out = (Format-CliDetail -Entry $entry -Group '会话控制') -join "`n"
        $out | Should Match '/clear: \[清除当前终端屏幕输出\]'
        $out | Should Match '分类: 会话控制'
        $out | Should Match '用法: 直接在提示符输入 /clear'
    }
}

# Theme-aware body colors: the ink must stay readable on the current theme
Describe 'Get-CliInk theme-aware colors' {
    It 'uses ink when the day theme is active' {
        $env:TERM_THEME = 'light'
        try { Get-CliInk | Should Be ([string][char]27 + '[38;2;10;10;10m') }
        finally { Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue }
    }

    It 'uses the night foreground otherwise' {
        Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue
        Get-CliInk | Should Be ([string][char]27 + '[38;2;242;241;238m')
    }

    It 'renders the index with a readable ink under the night theme' {
        $env:TERM_THEME = 'dark'
        try {
            $script:CliTree = $TestTree
            $out = (Format-CliIndex -Tree $TestTree) -join "`n"
            $out | Should Match ([regex]::Escape([string][char]27 + '[38;2;242;241;238m'))
        }
        finally { Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue }
    }
}

Describe '/showcli dispatch' {
    It 'shows the index with no argument' {
        $script:CliTree = $TestTree
        $out = /showcli
        ($out -join "`n") | Should Match 'Utility 测试'
    }

    It 'opens the group when the argument matches a group name' {
        $script:CliTree = $TestTree
        $out = /showcli 'Utility 测试'
        ($out -join "`n") | Should Match 'Get-Thing: \[获取事物\]'
    }

    It 'opens the detail when the argument matches a command' {
        $script:CliTree = $TestTree
        $out = /showcli 'set-thing'
        ($out -join "`n") | Should Match 'Set-Thing: \[设置事物\]'
    }

    It 'reports an unknown argument' {
        $script:CliTree = $TestTree
        $out = /showcli 'nope'
        ($out -join "`n") | Should Match '未收录'
    }

    It 'loads the shipped index lazily without leaking the tree object' {
        $script:CliTree = $null
        try {
            $out = /showcli
            ($out -join "`n") | Should Match 'Microsoft.PowerShell.Utility'
            ($out -join "`n") | Should Not Match 'System.Collections.Hashtable'
        }
        finally {
            $script:CliTree = $TestTree
        }
    }

    It 'rejects a substring that is not a group-name suffix' {
        $script:CliTree = $null
        try {
            $out = /showcli 'crosoft'
            ($out -join "`n") | Should Match '未收录'
        }
        finally {
            $script:CliTree = $TestTree
        }
    }

    It 'accepts a trailing group short-name' {
        $script:CliTree = $null
        try {
            $out = /showcli 'Management'
            ($out -join "`n") | Should Match 'Get-Process: \[获取本机正在运行的进程\]'
        }
        finally {
            $script:CliTree = $TestTree
        }
    }
}

Describe 'Group ordering' {
    It 'puts the DSU theme group last in the index' {
        $t = Import-CliIndex
        $out = (Format-CliIndex -Tree $t) -join "`n"
        $out | Should Match '└─ DSU 主题'
    }

    It 'lists the module groups alphabetically before it' {
        $t = Import-CliIndex
        $out = (Format-CliIndex -Tree $t) -join "`n"
        $m = [regex]::Match($out, '(?s)├─ Microsoft\.PowerShell\.Core.*?├─ Microsoft\.PowerShell\.Management.*?├─ Microsoft\.PowerShell\.Utility')
        $m.Success | Should Be $true
    }
}

# A/B/C mode switching (variants promoted from the prototype)
Describe '/showcli mode switching' {
    It 'switches to hyperlink mode with /showcli C' {
        $script:CliTree = $TestTree
        $out = /showcli C
        ($out -join "`n") | Should Match ([regex]::Escape([string][char]27 + ']8;;https://learn.microsoft.com/en-us/powershell/module/'))
    }

    It 'links theme commands to the GitHub repo instead of Learn' {
        $script:CliTree = $TestTree
        $out = /showcli C
        ($out -join "`n") | Should Match ([regex]::Escape('https://github.com/TianruiDai/powershell-theme'))
    }

    It 'remembers the last mode for a bare /showcli' {
        $script:CliTree = $TestTree
        $null = /showcli C
        $out = /showcli
        ($out -join "`n") | Should Match 'Ctrl\+点击'
        $null = /showcli B
        $out = /showcli
        ($out -join "`n") | Should Match '展开分类'
    }

    It '/showcli A falls back gracefully in a non-interactive host' {
        $script:CliTree = $TestTree
        $out = /showcli A
        ($out -join "`n") | Should Match '交互式向导'
    }
}
