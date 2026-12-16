# DSU theme tests - Seam A: state file read/write
$DSU_NOBOOT = $true
. "$PSScriptRoot\..\src\dsu-theme.ps1"

Describe 'Read-DsuState' {
    It 'defaults to day when state file is missing' {
        $p = Join-Path $env:TEMP ('dsu-missing-' + [guid]::NewGuid() + '.json')
        (Read-DsuState -Path $p).theme | Should Be 'day'
    }

    It 'falls back to day on malformed json' {
        $p = Join-Path $env:TEMP ('dsu-bad-' + [guid]::NewGuid() + '.json')
        Set-Content -LiteralPath $p -Value '{oops' -Encoding UTF8
        try { (Read-DsuState -Path $p).theme | Should Be 'day' }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }

    It 'falls back to day on invalid theme value' {
        $p = Join-Path $env:TEMP ('dsu-invalid-' + [guid]::NewGuid() + '.json')
        Set-Content -LiteralPath $p -Value '{"theme":"dusk"}' -Encoding UTF8
        try { (Read-DsuState -Path $p).theme | Should Be 'day' }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }

    It 'reads a stored night theme' {
        $p = Join-Path $env:TEMP ('dsu-night-' + [guid]::NewGuid() + '.json')
        Set-Content -LiteralPath $p -Value '{"theme":"night"}' -Encoding UTF8
        try { (Read-DsuState -Path $p).theme | Should Be 'night' }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }
}

Describe 'Write-DsuState' {
    It 'writes the theme name as json readable by Read-DsuState' {
        $p = Join-Path $env:TEMP ('dsu-write-' + [guid]::NewGuid() + '.json')
        try {
            Write-DsuState -Path $p -Theme 'night'
            (Read-DsuState -Path $p).theme | Should Be 'night'
            (Get-Content -LiteralPath $p -Raw) | Should Match '"theme"\s*:\s*"night"'
        }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }
}

# Seam D: palette data. Expected values copied from the confirmed design table.
$DayExpected = @{
    name = 'DSU Day'
    background = '#e5e3df'; foreground = '#0a0a0a'
    cursorColor = '#ff7500'; selectionBackground = '#c9c6bf'
    black = '#0a0a0a'; red = '#ff3b30'; green = '#5f7a55'; yellow = '#ff7500'
    blue = '#2971b8'; purple = '#6b5b95'; cyan = '#4f8a8b'; white = '#c9c6bf'
    brightBlack = '#3a3936'; brightRed = '#ff3b30'; brightGreen = '#8aa77e'
    brightYellow = '#ff7500'; brightBlue = '#3d8cd4'; brightPurple = '#8a79c0'
    brightCyan = '#6ba7a8'; brightWhite = '#f7f4ec'
    accent = '#ff7500'; muted = '#7a7873'
}
$NightExpected = @{
    name = 'DSU Night'
    background = '#0b0b0c'; foreground = '#f2f1ee'
    cursorColor = '#ff7500'; selectionBackground = '#6f6e6a'
    black = '#0b0b0c'; red = '#ff3b30'; green = '#4a6147'; yellow = '#ff7500'
    blue = '#2971b8'; purple = '#7a6bb5'; cyan = '#5f9a9b'; white = '#6f6e6a'
    brightBlack = '#85847f'; brightRed = '#ff3b30'; brightGreen = '#6f8f68'
    brightYellow = '#ff7500'; brightBlue = '#4a9be0'; brightPurple = '#9d8ad6'
    brightCyan = '#7fb4b5'; brightWhite = '#ffffff'
    accent = '#ff7500'; muted = '#85847f'
}

Describe 'Get-DsuScheme' {
    It 'returns every confirmed value of the DSU Day palette' {
        $s = Get-DsuScheme -Name day
        foreach ($k in $DayExpected.Keys) {
            $s[$k] | Should Be $DayExpected[$k]
        }
    }

    It 'returns every confirmed value of the DSU Night palette' {
        $s = Get-DsuScheme -Name night
        foreach ($k in $NightExpected.Keys) {
            $s[$k] | Should Be $NightExpected[$k]
        }
    }

    It 'throws on an unknown scheme name' {
        { Get-DsuScheme -Name dusk } | Should Throw
    }
}

# OSC palette sequences pushed to the live terminal on switch
Describe 'Get-DsuOscPalette' {
    It 'emits 18 sequences: background, foreground and all 16 colors' {
        (Get-DsuOscPalette -Name day).Count | Should Be 18
    }

    It 'sets the day background and foreground' {
        $seq = (Get-DsuOscPalette -Name day) -join "`n"
        $seq | Should Match ([regex]::Escape([string][char]27 + ']11;#e5e3df' + [string][char]27 + '\'))
        $seq | Should Match ([regex]::Escape([string][char]27 + ']10;#0a0a0a' + [string][char]27 + '\'))
    }

    It 'sets the night background and foreground' {
        $seq = (Get-DsuOscPalette -Name night) -join "`n"
        $seq | Should Match ([regex]::Escape([string][char]27 + ']11;#0b0b0c' + [string][char]27 + '\'))
        $seq | Should Match ([regex]::Escape([string][char]27 + ']10;#f2f1ee' + [string][char]27 + '\'))
    }

    It 'maps the accent orange onto color index 3 (DarkYellow)' {
        $seq = (Get-DsuOscPalette -Name day) -join "`n"
        $seq | Should Match ([regex]::Escape([string][char]27 + ']4;3;rgb:ff/75/00' + [string][char]27 + '\'))
    }
}

# Seam B: path formatting
Describe 'Format-DsuPath' {
    $testHome = 'C:\Users\Matri'

    It 'abbreviates the home prefix to a tilde' {
        Format-DsuPath -Path 'C:\Users\Matri\Desktop\powershell-theme' -HomePath $testHome |
            Should Be '~/Desktop/powershell-theme'
    }

    It 'abbreviates case-insensitively' {
        Format-DsuPath -Path 'c:\users\matri\scripts' -HomePath $testHome | Should Be '~/scripts'
    }

    It 'shows a bare tilde when the path is the home directory itself' {
        Format-DsuPath -Path $testHome -HomePath $testHome | Should Be '~'
    }

    It 'leaves paths outside home untouched' {
        Format-DsuPath -Path 'C:\Windows\System32' -HomePath $testHome | Should Be 'C:\Windows\System32'
    }

    It 'keeps short paths verbatim' {
        Format-DsuPath -Path 'C:\src\x' -HomePath $testHome | Should Be 'C:\src\x'
    }

    It 'truncates long paths keeping head and tail with an ellipsis' {
        $long = 'C:\Users\Matri\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState'
        $out = Format-DsuPath -Path $long -HomePath 'C:\Nobody' -MaxWidth 40
        $out.Length | Should BeLessThan 41
        $out | Should Match '…'
        $out | Should Match 'LocalState$'
        $out | Should Match '^C:\\Users\\Matri\\AppData'
    }

    It 'applies the default max width of 40' {
        $long = ('C:\' + ('a' * 90))
        $out = Format-DsuPath -Path $long -HomePath 'C:\Nobody'
        $out.Length | Should BeLessThan 41
    }
}

# Seam C: Windows Terminal settings.json text transform
Describe 'Edit-DsuDefaultsScheme' {
    $sample = @"
// Windows Terminal settings
{
    "defaults": {
        "colorScheme": "Tianrui's theme"
    },
    "profiles": {
        "list": []
    }
}
"@

    It 'replaces the defaults colorScheme with the requested scheme' {
        $out = Edit-DsuDefaultsScheme -Text $sample -SchemeName 'DSU Night'
        $out | Should Match '"colorScheme"\s*:\s*"DSU Night"'
    }

    It 'removes the previous scheme name' {
        $out = Edit-DsuDefaultsScheme -Text $sample -SchemeName 'DSU Night'
        $out | Should Not Match 'Tianrui'
    }

    It 'preserves comments and untouched structure verbatim' {
        $out = Edit-DsuDefaultsScheme -Text $sample -SchemeName 'DSU Day'
        $out | Should Match '// Windows Terminal settings'
        $out | Should Match '"profiles"\s*:\s*\{'
        $out | Should Match '"list"\s*:\s*\[\]'
    }

    It 'preserves CRLF line endings when the input uses them' {
        $crlf = ($sample -replace "`n", "`r`n")
        $out = Edit-DsuDefaultsScheme -Text $crlf -SchemeName 'DSU Day'
        $out.Contains("`r`n") | Should Be $true
    }

    It 'keeps the leading indentation of the colorScheme line' {
        $out = Edit-DsuDefaultsScheme -Text $sample -SchemeName 'DSU Day'
        ($out -split "`n")[3] | Should Match '^        "colorScheme": "DSU Day"'
    }

    It 'does not touch colorScheme lines outside the defaults block' {
        $withProfileLevel = @"
{
    "defaults": {
        "colorScheme": "Tianrui's theme",
        "font": { "face": "Consolas" }
    },
    "profiles": {
        "list": [
            { "name": "x", "colorScheme": "keep me" }
        ]
    }
}
"@
        $out = Edit-DsuDefaultsScheme -Text $withProfileLevel -SchemeName 'DSU Night'
        $out | Should Match '"colorScheme"\s*:\s*"DSU Night"'
        $out | Should Match 'keep me'
        $out | Should Not Match 'Tianrui'
    }

    It 'throws when the defaults block has no colorScheme line' {
        $none = '{ "defaults": { "font": "x" }, "profiles": { "list": [] } }'
        { Edit-DsuDefaultsScheme -Text $none -SchemeName 'DSU Day' } | Should Throw
    }
}

# Line-level field upsert inside defaults (JSONC-safe fallback path)
Describe 'Edit-DsuDefaultsFields' {
    It 'replaces an existing field and inserts a missing one' {
        $t = @"
// keep this comment
{
    "defaults": {
        "backgroundImage": "C:\\old\\x.gif",
        "backgroundImageOpacity": 0.35
    },
    "profiles": { "list": [] }
}
"@
        $out = Edit-DsuDefaultsFields -Text $t -Fields @{ backgroundImage = '"C:\\new\\y.gif"'; backgroundImageOpacity = '0.5'; backgroundImageStretchMode = '"none"' }
        $out | Should Match '// keep this comment'
        $out | Should Match '"backgroundImage"\s*:\s*"C:\\\\new\\\\y\.gif",'
        $out | Should Match '"backgroundImageOpacity"\s*:\s*0\.5,'
        $out | Should Match '"backgroundImageStretchMode"\s*:\s*"none",'
        $out | Should Not Match 'old'
    }

    It 'inserts all fields when the defaults block is empty' {
        $t = @"
{
    "defaults": {
    }
}
"@
        $out = Edit-DsuDefaultsFields -Text $t -Fields @{ backgroundImageOpacity = '0.5' }
        $out | Should Match '"backgroundImageOpacity"\s*:\s*0\.5,'
    }
}

# Seam E: banner text
Describe 'Convert-DsuHexToAnsi' {
    It 'converts the accent orange to a 24-bit foreground sequence' {
        Convert-DsuHexToAnsi '#ff7500' | Should Be ([string][char]27 + '[38;2;255;117;0m')
    }

    It 'accepts a hex without the leading hash' {
        Convert-DsuHexToAnsi '0a0a0a' | Should Be ([string][char]27 + '[38;2;10;10;10m')
    }
}

Describe 'Format-DsuBanner' {
    $now = [datetime]'2026-12-14 10:08:16'

    It 'renders the three brand lines' {
        $b = Format-DsuBanner -Theme day -Now $now
        $b | Should Match 'D E E P S E E K'
        $b | Should Match 'SYNTHESIZE INTELLIGENCE'
        $b | Should Match 'H A R N E S S   O S'
    }

    It 'renders the status line with the injected clock' {
        $b = Format-DsuBanner -Theme day -Now $now
        $b | Should Match '\[ 01/01 \]'
        $b | Should Match 'AUTHORIZATION'
        $b | Should Match 'REV 0\.1\.0'
        $b | Should Match '2026-12-14'
        $b | Should Match '10:08'
    }

    It 'uses the accent orange for the day theme' {
        $b = Format-DsuBanner -Theme day -Now $now
        $b | Should Match ([regex]::Escape([string][char]27 + '[38;2;255;117;0m'))
    }

    It 'uses ink as body color for the day theme' {
        $b = Format-DsuBanner -Theme day -Now $now
        $b | Should Match ([regex]::Escape([string][char]27 + '[38;2;10;10;10m'))
    }

    It 'uses the night foreground for the night theme' {
        $b = Format-DsuBanner -Theme night -Now $now
        $b | Should Match ([regex]::Escape([string][char]27 + '[38;2;242;241;238m'))
        $b | Should Not Match ([regex]::Escape([string][char]27 + '[38;2;10;10;10m'))
    }

    It 'resets colors before each line break' {
        $b = Format-DsuBanner -Theme day -Now $now
        $reset = [regex]::Escape([string][char]27 + '[0m')
        ([regex]::Matches($b, $reset)).Count | Should BeGreaterThan 3
    }
}

# Seam F: prompt text
Describe 'Format-DsuPrompt' {
    $now = [datetime]'2026-12-14 10:08:16'
    $testHome = 'C:\Users\Matri'

    It 'renders two lines' {
        $p = Format-DsuPrompt -Theme day -Path 'C:\Users\Matri\Desktop\powershell-theme' -HomePath $testHome -Now $now
        ($p -split "`n").Count | Should Be 2
    }

    It 'puts the brand, formatted path and clock on the first line' {
        $p = Format-DsuPrompt -Theme day -Path 'C:\Users\Matri\Desktop\powershell-theme' -HomePath $testHome -Now $now
        $line1 = ($p -split "`n")[0]
        $line1 | Should Match 'DEEPSEEK HARNESS'
        $line1 | Should Match '~/Desktop/powershell-theme'
        $line1 | Should Match '10:08:16'
    }

    It 'puts the prompt arrow on the second line' {
        $p = Format-DsuPrompt -Theme day -Path 'C:\x' -HomePath $testHome -Now $now
        $line2 = ($p -split "`n")[1]
        $line2 | Should Match '❯'
    }

    It 'uses the accent orange for clock and arrow' {
        $p = Format-DsuPrompt -Theme day -Path 'C:\x' -HomePath $testHome -Now $now
        $orange = [regex]::Escape([string][char]27 + '[38;2;255;117;0m')
        ([regex]::Matches($p, $orange)).Count | Should BeGreaterThan 1
    }

    It 'switches body color between day and night' {
        $day = Format-DsuPrompt -Theme day -Path 'C:\x' -HomePath $testHome -Now $now
        $night = Format-DsuPrompt -Theme night -Path 'C:\x' -HomePath $testHome -Now $now
        $day | Should Match ([regex]::Escape([string][char]27 + '[38;2;10;10;10m'))
        $night | Should Match ([regex]::Escape([string][char]27 + '[38;2;242;241;238m'))
    }
}

# Orchestration: Set-DsuTheme writes state, flips TERM_THEME, updates WT settings
Describe 'Set-DsuTheme orchestration' {
    $settingsTemplate = @"
{
    "defaults": {
        "colorScheme": "__INITIAL__"
    },
    "schemes": [
        { "name": "DSU Day" },
        { "name": "DSU Night" }
    ]
}
"@
    $settingsBare = @"
{
    "defaults": {
        "colorScheme": "DSU Day"
    }
}
"@

    It 'writes state, flips TERM_THEME and updates a temp settings file' {
        $tmpSettings = Join-Path $env:TEMP ('wt-settings-' + [guid]::NewGuid() + '.json')
        $statePath = Join-Path $env:TEMP ('dsu-state-' + [guid]::NewGuid() + '.json')
        $sample = $settingsTemplate -replace '__INITIAL__', 'DSU Day'
        [System.IO.File]::WriteAllText($tmpSettings, $sample, (New-Object System.Text.UTF8Encoding($false)))
        try {
            Set-DsuTheme -Name night -SettingsPath $tmpSettings -StatePath $statePath -Quiet
            (Read-DsuState -Path $statePath).theme | Should Be 'night'
            $env:TERM_THEME | Should Be 'dark'
            $after = [System.IO.File]::ReadAllText($tmpSettings)
            $after | Should Match '"colorScheme"\s*:\s*"DSU Night"'
        }
        finally {
            Remove-Item -LiteralPath $tmpSettings, $statePath -Force -ErrorAction SilentlyContinue
            Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue
        }
    }

    It 'flips TERM_THEME to light on day' {
        $tmpSettings = Join-Path $env:TEMP ('wt-settings-' + [guid]::NewGuid() + '.json')
        $statePath = Join-Path $env:TEMP ('dsu-state-' + [guid]::NewGuid() + '.json')
        $sample = $settingsTemplate -replace '__INITIAL__', 'DSU Night'
        [System.IO.File]::WriteAllText($tmpSettings, $sample, (New-Object System.Text.UTF8Encoding($false)))
        try {
            Set-DsuTheme -Name day -SettingsPath $tmpSettings -StatePath $statePath -Quiet
            $env:TERM_THEME | Should Be 'light'
        }
        finally {
            Remove-Item -LiteralPath $tmpSettings, $statePath -Force -ErrorAction SilentlyContinue
            Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue
        }
    }

    It 'throws without writing the state file when the target scheme is missing' {
        $tmpSettings = Join-Path $env:TEMP ('wt-settings-' + [guid]::NewGuid() + '.json')
        $statePath = Join-Path $env:TEMP ('dsu-state-' + [guid]::NewGuid() + '.json')
        [System.IO.File]::WriteAllText($tmpSettings, $settingsBare, (New-Object System.Text.UTF8Encoding($false)))
        try {
            { Set-DsuTheme -Name night -SettingsPath $tmpSettings -StatePath $statePath -Quiet } | Should Throw
            (Test-Path -LiteralPath $statePath) | Should Be $false
        }
        finally {
            Remove-Item -LiteralPath $tmpSettings, $statePath -Force -ErrorAction SilentlyContinue
            Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue
        }
    }

    It 'ignores a profile that happens to share the scheme name' {
        $tmpSettings = Join-Path $env:TEMP ('wt-settings-' + [guid]::NewGuid() + '.json')
        $statePath = Join-Path $env:TEMP ('dsu-state-' + [guid]::NewGuid() + '.json')
        $sample = @"
{
    "defaults": {
        "colorScheme": "DSU Day"
    },
    "profiles": {
        "list": [
            { "name": "DSU Night" }
        ]
    },
    "schemes": [
        { "name": "DSU Day" }
    ]
}
"@
        [System.IO.File]::WriteAllText($tmpSettings, $sample, (New-Object System.Text.UTF8Encoding($false)))
        try {
            { Set-DsuTheme -Name night -SettingsPath $tmpSettings -StatePath $statePath -Quiet } | Should Throw
        }
        finally {
            Remove-Item -LiteralPath $tmpSettings, $statePath -Force -ErrorAction SilentlyContinue
            Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue
        }
    }

    It 'runs registered theme hooks after switching' {
        $tmpSettings = Join-Path $env:TEMP ('wt-settings-' + [guid]::NewGuid() + '.json')
        $statePath = Join-Path $env:TEMP ('dsu-state-' + [guid]::NewGuid() + '.json')
        $sample = @"
{
    "defaults": {
        "colorScheme": "DSU Night"
    },
    "schemes": [
        { "name": "DSU Day" },
        { "name": "DSU Night" }
    ]
}
"@
        [System.IO.File]::WriteAllText($tmpSettings, $sample, (New-Object System.Text.UTF8Encoding($false)))
        $script:Called = $null
        $hooksBefore = @($script:DsuThemeHooks)
        $script:DsuThemeHooks = @({ param($n) $script:Called = $n })
        try {
            Set-DsuTheme -Name day -SettingsPath $tmpSettings -StatePath $statePath -Quiet
            $script:Called | Should Be 'day'
        }
        finally {
            $script:DsuThemeHooks = $hooksBefore
            Remove-Item -LiteralPath $tmpSettings, $statePath -Force -ErrorAction SilentlyContinue
            Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue
        }
    }
}

# Scheme presence check is scoped to the schemes array
Describe 'Test-DsuSchemeInstalled' {
    It 'finds a scheme inside the schemes array' {
        $t = @"
{
    "schemes": [
        { "name": "DSU Day" },
        { "name": "DSU Night" }
    ]
}
"@
        Test-DsuSchemeInstalled -Text $t -SchemeName 'DSU Night' | Should Be $true
    }

    It 'does not match a profile with the same name' {
        $t = @"
{
    "profiles": {
        "list": [
            { "name": "DSU Night" }
        ]
    },
    "schemes": [
        { "name": "DSU Day" }
    ]
}
"@
        Test-DsuSchemeInstalled -Text $t -SchemeName 'DSU Night' | Should Be $false
    }

    It 'returns false when there is no schemes array' {
        $t = @"
{
    "defaults": {
        "colorScheme": "DSU Day"
    }
}
"@
        Test-DsuSchemeInstalled -Text $t -SchemeName 'DSU Day' | Should Be $false
    }
}

# The slash-named switch commands forward to Set-DsuTheme
Describe 'Theme switch commands' {
    It 'defines /day and /night as callable commands' {
        { Get-Command -Name '/day' -ErrorAction Stop } | Should Not Throw
        { Get-Command -Name '/night' -ErrorAction Stop } | Should Not Throw
    }

    It '/day and /night switch to their theme' {
        Mock Set-DsuTheme {}
        try {
            /day
            Assert-MockCalled Set-DsuTheme -Times 1 -ParameterFilter { $Name -eq 'day' }
            /night
            Assert-MockCalled Set-DsuTheme -Times 1 -ParameterFilter { $Name -eq 'night' }
        }
        finally {
            # Pester 3 has no explicit unmock; re-dot-source restores the real function.
            . "$PSScriptRoot\..\src\dsu-theme.ps1"
        }
    }
}

# Startup initialisation applies the remembered theme
Describe 'Initialize-DsuTheme' {
    It 'applies the remembered theme' {
        Mock Set-DsuTheme {}
        Mock Write-Host {}
        try {
            Initialize-DsuTheme
            Assert-MockCalled Set-DsuTheme -Times 1
        }
        finally {
            . "$PSScriptRoot\..\src\dsu-theme.ps1"
        }
    }
}
