# DSU PowerShell theme - core module
# Dot-source from the PowerShell profile. Tests set $DSU_NOBOOT = $true before
# dot-sourcing so initialization side effects do not run.

$script:DsuStatePath = Join-Path $env:USERPROFILE '.ps-theme.json'
$script:DsuThemeHooks = @()

$script:DsuSchemes = @{
    day = @{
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
    night = @{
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
}

# PSReadLine token -> ConsoleColor name. Day and Night differ only in DefaultToken
# (Day text is ink on paper, Night text is white on dark).
$script:DsuReadLineColors = @{
    day = @{
        Command = 'DarkYellow'; Parameter = 'DarkGray'; String = 'DarkMagenta'
        Number = 'DarkBlue'; Variable = 'Blue'; Comment = 'Gray'; Keyword = 'Blue'
        Operator = 'DarkGray'; Member = 'DarkCyan'; Type = 'DarkCyan'
        DefaultToken = 'Black'; Error = 'DarkRed'; Emphasis = 'Yellow'
        ContinuationPrompt = 'DarkGray'
    }
    night = @{
        Command = 'DarkYellow'; Parameter = 'DarkGray'; String = 'DarkMagenta'
        Number = 'DarkBlue'; Variable = 'Blue'; Comment = 'Gray'; Keyword = 'Blue'
        Operator = 'DarkGray'; Member = 'DarkCyan'; Type = 'DarkCyan'
        DefaultToken = 'White'; Error = 'DarkRed'; Emphasis = 'Yellow'
        ContinuationPrompt = 'DarkGray'
    }
}

function Get-DsuScheme {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('day', 'night')]
        [string]$Name
    )
    if (-not $script:DsuSchemes.ContainsKey($Name)) {
        throw "Unknown DSU scheme '$Name'. Valid values: day, night."
    }
    return $script:DsuSchemes[$Name]
}

function Read-DsuState {
    param(
        [string]$Path = $script:DsuStatePath
    )
    $default = @{ theme = 'day' }
    if (-not (Test-Path -LiteralPath $Path)) { return $default }
    try {
        $state = Get-Content -LiteralPath $Path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    }
    catch {
        return $default
    }
    if ($null -eq $state -or $state.theme -notin @('day', 'night')) { return $default }
    return @{ theme = [string]$state.theme }
}

function Write-DsuState {
    param(
        [string]$Path = $script:DsuStatePath,
        [Parameter(Mandatory = $true)]
        [ValidateSet('day', 'night')]
        [string]$Theme
    )
    $json = @{ theme = $Theme } | ConvertTo-Json -Compress
    Set-Content -LiteralPath $Path -Value $json -Encoding UTF8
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
        [ValidateSet('day', 'night')]
        [string]$Theme = 'day',
        [datetime]$Now = (Get-Date)
    )
    $s = Get-DsuScheme -Name $Theme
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
        [ValidateSet('day', 'night')]
        [string]$Theme = 'day',
        [string]$Path = (Get-Location).Path,
        [string]$HomePath = $env:USERPROFILE,
        [datetime]$Now = (Get-Date)
    )
    $s = Get-DsuScheme -Name $Theme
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
$script:DsuCurrentTheme = 'day'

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
    param(
        [ValidateSet('day', 'night')]
        [string]$Name
    )
    $s = Get-DsuScheme -Name $Name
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
        [Parameter(Mandatory = $true)]
        [ValidateSet('day', 'night')]
        [string]$Name,
        [string]$SettingsPath = $script:DsuWtSettingsPath,
        [string]$StatePath = $script:DsuStatePath,
        [switch]$Quiet
    )
    $scheme = Get-DsuScheme -Name $Name

    # Update Windows Terminal first; only persist state once the switch succeeded.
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

    Write-DsuState -Path $StatePath -Theme $Name
    $script:DsuCurrentTheme = $Name

    if (Get-Module PSReadLine) {
        Set-PSReadLineOption -Colors $script:DsuReadLineColors[$Name]
    }
    $env:TERM_THEME = if ($Name -eq 'day') { 'light' } else { 'dark' }

    # Repaint the live tab: WT hot-reload only affects new tabs, so push the
    # background, foreground and 16-color palette to the current terminal.
    try {
        Get-DsuOscPalette -Name $Name | ForEach-Object { [Console]::Out.Write($_) }
    }
    catch { }

    foreach ($hook in @($script:DsuThemeHooks)) {
        & $hook $Name
    }

    if (-not $Quiet) {
        Write-Host ((Convert-DsuHexToAnsi $scheme.accent) + 'Theme -> ' + $scheme.name + $script:DsuReset)
    }
}

function Initialize-DsuTheme {
    $state = Read-DsuState
    Set-DsuTheme -Name $state.theme -Quiet
    Write-Host (Format-DsuBanner -Theme $script:DsuCurrentTheme -Now (Get-Date))
    Write-Host ''
}

function /day { Set-DsuTheme -Name 'day' }
function /night { Set-DsuTheme -Name 'night' }

function prompt {
    return (Format-DsuPrompt -Theme $script:DsuCurrentTheme -Path (Get-Location).Path -Now (Get-Date))
}

if (-not $DSU_NOBOOT) {
    Initialize-DsuTheme
}
