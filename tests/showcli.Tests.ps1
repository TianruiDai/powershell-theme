# SHOWCLI tests - seams: index load, lookup, wizard render, detail render, dispatch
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
    It 'contains 53 entries across 5 groups with no duplicates' {
        $t = Import-CliIndex
        $all = @()
        foreach ($g in @($t.Keys)) {
            foreach ($e in @($t[$g])) { $all += $e.Cmd }
        }
        $t.Keys.Count | Should Be 5
        $all.Count | Should Be 53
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

    It 'includes the DSU theme commands under the English group name' {
        $t = Import-CliIndex
        $cmds = @($t['DSU Theme'] | ForEach-Object { $_.Cmd })
        ($cmds -join ',') | Should Be '/day,/night,/showcli'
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

Describe 'Show-CliWizard' {
    It 'lists numbered groups in English UI' {
        $out = (Show-CliWizard -Tree $TestTree) -join "`n"
        $out | Should Match 'CLI INDEX'
        $out | Should Match '1\. Core 测试  \(1\)'
        $out | Should Match '2\. Utility 测试  \(2\)'
        $out | Should Match '3\. DSU Theme  \(1\)'
    }

    It 'falls back gracefully in a non-interactive host' {
        $out = (Show-CliWizard -Tree $TestTree) -join "`n"
        $out | Should Match 'Mode A is interactive'
    }
}

Describe 'Format-CliDetail' {
    It 'keeps the Chinese description and uses English fields around it' {
        $entry = @{ Cmd = 'Get-Date'; Desc = '获取当前日期和时间' }
        $out = (Format-CliDetail -Entry $entry -Group 'Microsoft.PowerShell.Utility') -join "`n"
        $out | Should Match 'Get-Date: \[获取当前日期和时间\]'
        $out | Should Match 'Category: Microsoft.PowerShell.Utility'
        $out | Should Match 'Usage: type Get-Date at the prompt'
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
}

Describe '/showcli dispatch' {
    It 'runs the wizard with no argument' {
        $script:CliTree = $TestTree
        $out = /showcli
        ($out -join "`n") | Should Match 'CLI INDEX'
        ($out -join "`n") | Should Match 'Mode A is interactive'
    }

    It 'opens the detail when the argument matches a command' {
        $script:CliTree = $TestTree
        $out = /showcli 'set-thing'
        ($out -join "`n") | Should Match 'Set-Thing: \[设置事物\]'
    }

    It 'reports an unknown command in English' {
        $script:CliTree = $TestTree
        $out = /showcli 'nope'
        ($out -join "`n") | Should Match 'No command found: nope'
        ($out -join "`n") | Should Match 'Type /showcli for the full index'
    }

    It 'loads the shipped index lazily without leaking the tree object' {
        $script:CliTree = $null
        try {
            $out = /showcli 'git'
            ($out -join "`n") | Should Match 'Category: DEV TOOLS'
            ($out -join "`n") | Should Not Match 'System.Collections.Hashtable'
        }
        finally {
            $script:CliTree = $TestTree
        }
    }
}
