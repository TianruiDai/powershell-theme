# DSU PowerShell theme - core module (night only)
# Dot-source from the PowerShell profile. Tests set $DSU_NOBOOT = $true before
# dot-sourcing so initialization side effects do not run.

$script:DsuScheme = @{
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

# PSReadLine token -> ConsoleColor name (night palette only).
$script:DsuReadLineColors = @{
    Command = 'DarkYellow'; Parameter = 'DarkGray'; String = 'DarkMagenta'
    Number = 'DarkBlue'; Variable = 'Blue'; Comment = 'Gray'; Keyword = 'Blue'
    Operator = 'DarkGray'; Member = 'DarkCyan'; Type = 'DarkCyan'
    DefaultToken = 'White'; Error = 'DarkRed'; Emphasis = 'Yellow'
    ContinuationPrompt = 'DarkGray'
}

$script:DsuThemeHooks = @()

function Get-DsuScheme {
    return $script:DsuScheme
}

function Format-DsuPath {
    param(
        [string]$Path,
        [string]$HomePath = $env:USERPROFILE,
        [int]$MaxWidth = 40
    )
    $p = [string]$Path
    if ($p -and $HomePath) {
        if ($p -ieq $HomePath) { return '~' }
        if ($p.StartsWith($HomePath + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
            $p = ('~/' + $p.Substring($HomePath.Length + 1)) -replace '\\', '/'
        }
    }
    if ($p.Length -le $MaxWidth) { return $p }
    $keep = $MaxWidth - 1
    $head = [int][Math]::Floor($keep * 0.6)
    $tail = $keep - $head
    return $p.Substring(0, $head) + '…' + $p.Substring($p.Length - $tail)
}

function Edit-DsuDefaultsScheme {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Text,
        [Parameter(Mandatory = $true)]
        [string]$SchemeName
    )
    $crlf = $Text.Contains("`r`n")
    $lines = $Text -split "`r?`n"
    $inDefaults = $false
    $depth = 0
    $found = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if (-not $inDefaults) {
            if ($line -match '^\s*"defaults"\s*:\s*\{') {
                $inDefaults = $true
                $depth = 1
            }
        }
        else {
            if ($depth -eq 1 -and $line -match '^\s*"colorScheme"\s*:\s*"[^"]*"') {
                $lines[$i] = $line -replace '^(\s*"colorScheme"\s*:\s*)"[^"]*"', ('$1"' + $SchemeName + '"')
                $found = $true
            }
            $open = ([regex]::Matches($line, '\{')).Count
            $close = ([regex]::Matches($line, '\}')).Count
            $depth += $open - $close
            if ($depth -le 0) { $inDefaults = $false; $depth = 0 }
        }
    }
    if (-not $found) {
        throw "No colorScheme line found inside the 'defaults' block."
    }
    $sep = if ($crlf) { "`r`n" } else { "`n" }
    return ($lines -join $sep)
}

$script:DsuReset = [string][char]27 + '[0m'

function Convert-DsuHexToAnsi {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Hex
    )
    $h = $Hex.TrimStart('#')
    if ($h.Length -ne 6) { throw "Hex color must be 6 digits, got '$Hex'." }
    $r = [Convert]::ToInt32($h.Substring(0, 2), 16)
    $g = [Convert]::ToInt32($h.Substring(2, 2), 16)
    $b = [Convert]::ToInt32($h.Substring(4, 2), 16)
    return [string][char]27 + "[38;2;$r;$g;${b}m"
}

function Format-DsuBanner {
    param(
        [datetime]$Now = (Get-Date)
    )
    $s = Get-DsuScheme
    $fg = Convert-DsuHexToAnsi $s.foreground
    $orange = Convert-DsuHexToAnsi $s.accent
    $muted = Convert-DsuHexToAnsi $s.muted
    $R = $script:DsuReset
    $status = $orange + '[ 01/01 ]' + $R + ' ' + $muted +
        'AUTHORIZATION · REV 0.1.0 · ' + $Now.ToString('yyyy-MM-dd') + ' ' +
        $orange + $Now.ToString('HH:mm') + $R
    $lines = @(
        ($fg + 'D E E P S E E K' + $R),
        ($fg + 'SYNTHESIZE INTELLIGENCE' + $R),
        ($fg + 'H A R N E S S   O S' + $R),
        '',
        $status
    )
    return ($lines -join "`n")
}

function Format-DsuPrompt {
    param(
        [string]$Path = (Get-Location).Path,
        [string]$HomePath = $env:USERPROFILE,
        [datetime]$Now = (Get-Date)
    )
    $s = Get-DsuScheme
    $fg = Convert-DsuHexToAnsi $s.foreground
    $orange = Convert-DsuHexToAnsi $s.accent
    $muted = Convert-DsuHexToAnsi $s.muted
    $R = $script:DsuReset
    $pathText = Format-DsuPath -Path $Path -HomePath $HomePath
    $line1 = $fg + 'DEEPSEEK HARNESS' + $R + ' · ' + $muted + $pathText + $R +
        ' · ' + $orange + $Now.ToString('HH:mm:ss') + $R
    $line2 = $orange + '❯ ' + $R
    return ($line1 + "`n" + $line2)
}

$script:DsuWtSettingsPath = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'

function Test-DsuSchemeInstalled {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Text,
        [Parameter(Mandatory = $true)]
        [string]$SchemeName
    )
    $lines = $Text -split "`r?`n"
    $mode = 'outside'
    $depth = 0
    foreach ($line in $lines) {
        if ($mode -eq 'outside') {
            if ($line -match '^\s*"schemes"\s*:\s*') { $mode = 'pending' }
        }
        if ($mode -eq 'pending') {
            if ($line -match '\[') { $mode = 'inside'; $depth = 1 }
        }
        if ($mode -eq 'inside') {
            if ($line -match ('"name"\s*:\s*"' + [regex]::Escape($SchemeName) + '"')) { return $true }
            $depth += ([regex]::Matches($line, '[\{\[]')).Count - ([regex]::Matches($line, '[\}\]]')).Count
            if ($depth -le 0) { $mode = 'outside'; $depth = 0 }
        }
    }
    return $false
}

function Get-DsuOscPalette {
    param([hashtable]$Scheme = $script:DsuScheme)
    $s = $Scheme
    $esc = [string][char]27
    $seq = @(
        ($esc + ']10;#' + $s.foreground.TrimStart('#') + $esc + '\'),
        ($esc + ']11;#' + $s.background.TrimStart('#') + $esc + '\')
    )
    $map = [ordered]@{
        black = 0; red = 1; green = 2; yellow = 3; blue = 4
        purple = 5; cyan = 6; white = 7; brightBlack = 8; brightRed = 9
        brightGreen = 10; brightYellow = 11; brightBlue = 12; brightPurple = 13
        brightCyan = 14; brightWhite = 15
    }
    foreach ($k in $map.Keys) {
        $h = $s[$k].TrimStart('#')
        $rgb = 'rgb:' + $h.Substring(0, 2) + '/' + $h.Substring(2, 2) + '/' + $h.Substring(4, 2)
        $seq += ($esc + ']4;' + $map[$k] + ';' + $rgb + $esc + '\')
    }
    return $seq
}

function Edit-DsuDefaultsFields {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Text,
        [Parameter(Mandatory = $true)]
        [hashtable]$Fields
    )
    # Line-level upsert of fields inside the defaults block (JSONC-safe).
    # Values must already be JSON text (e.g. '0.5', '"none"', '"C:\\path"').
    $crlf = $Text.Contains("`r`n")
    $lines = $Text -split "`r?`n"
    $inDefaults = $false
    $depth = 0
    $insertAfter = -1
    $pending = @{}
    foreach ($k in $Fields.Keys) { $pending[$k] = $true }

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if (-not $inDefaults) {
            if ($line -match '^\s*"defaults"\s*:\s*\{') {
                $inDefaults = $true
                $depth = 1
                $insertAfter = $i
            }
            continue
        }
        foreach ($k in @($pending.Keys)) {
            if ($line -match ('^\s*"' + [regex]::Escape($k) + '"\s*:')) {
                $lines[$i] = $line -replace ('^(\s*"' + [regex]::Escape($k) + '"\s*:\s*).*$'), ('${1}' + $Fields[$k] + ',')
                $pending.Remove($k)
            }
        }
        $depth += ([regex]::Matches($line, '[\{\[]')).Count - ([regex]::Matches($line, '[\}\]]')).Count
        if ($depth -le 0) { break }
    }

    if ($pending.Count -gt 0 -and $insertAfter -ge 0) {
        $indent = '        '
        $newLines = @()
        foreach ($k in $pending.Keys) {
            $newLines += ($indent + '"' + $k + '": ' + $Fields[$k] + ',')
        }
        $lines = @($lines[0..$insertAfter]) + $newLines + @($lines[($insertAfter + 1)..($lines.Count - 1)])
    }

    $sep = if ($crlf) { "`r`n" } else { "`n" }
    return ($lines -join $sep)
}

function Set-DsuTheme {
    param(
        [string]$SettingsPath = $script:DsuWtSettingsPath,
        [switch]$Quiet
    )
    $scheme = Get-DsuScheme

    # Update Windows Terminal first; a missing scheme throws before any live repaint.
    if (Test-Path -LiteralPath $SettingsPath) {
        $text = [System.IO.File]::ReadAllText($SettingsPath)
        if (-not (Test-DsuSchemeInstalled -Text $text -SchemeName $scheme.name)) {
            throw "Scheme '$($scheme.name)' is not installed in Windows Terminal settings. Run install.ps1 first."
        }
        $updated = Edit-DsuDefaultsScheme -Text $text -SchemeName $scheme.name
        $tmp = $SettingsPath + '.tmp'
        [System.IO.File]::WriteAllText($tmp, $updated, (New-Object System.Text.UTF8Encoding($false)))
        Move-Item -LiteralPath $tmp -Destination $SettingsPath -Force
    }

    if (Get-Module PSReadLine) {
        Set-PSReadLineOption -Colors $script:DsuReadLineColors
    }
    $env:TERM_THEME = 'dark'

    # Repaint the live tab: WT hot-reload only affects new tabs, so push the
    # background, foreground and 16-color palette to the current terminal.
    try {
        Get-DsuOscPalette | ForEach-Object { [Console]::Out.Write($_) }
    }
    catch { }

    foreach ($hook in @($script:DsuThemeHooks)) {
        & $hook 'night'
    }

    if (-not $Quiet) {
        Write-Host ((Convert-DsuHexToAnsi $scheme.accent) + 'Theme -> ' + $scheme.name + $script:DsuReset)
    }
}

function Initialize-DsuTheme {
    Set-DsuTheme -Quiet
    Write-Host (Format-DsuBanner -Now (Get-Date))
    Write-Host ''
}

function prompt {
    return (Format-DsuPrompt -Path (Get-Location).Path -Now (Get-Date))
}

if (-not $DSU_NOBOOT) {
    Initialize-DsuTheme
}
