# DEEPCODE - Claude Code style night interface for the DSU PowerShell theme.
# Type `deepcode` to enter. Until then the ordinary DSU PowerShell skin is untouched.
#
# Inside the interface:
#   /calm /wind /vortex /gravity /rain /burst   switch the background particle effect
#   /showcli [command]                          interactive CLI index
#   /ask <question>                             chat with deeplazy through the DeepSeek API
#   /model                                      pick model strength (arrow keys + Enter)
#   /help                                       English command reference
#   /exit                                       leave; restores the ordinary palette/prompt
#   Esc (empty input line)                      clear the screen and show the welcome page
#
# The welcome page shows the official DeepSeek whale (pixel mask in
# assets/deepcode/whale-pixel.txt) next to the DEEPSEEK banner lines.
# Modules this file relies on (dsu-theme, particles, showcli) are dot-sourced
# quietly if they are not loaded yet.

$script:DeepCodeHere = $PSScriptRoot
if (-not (Get-Command Format-DsuBanner -ErrorAction SilentlyContinue)) {
    $DSU_NOBOOT = $true
    . (Join-Path $PSScriptRoot 'dsu-theme.ps1')
}
if (-not (Get-Command Set-ParticleEffect -ErrorAction SilentlyContinue)) {
    $PARTICLES_NOBOOT = $true
    . (Join-Path $PSScriptRoot 'particles.ps1')
}
if (-not (Get-Command Import-CliIndex -ErrorAction SilentlyContinue)) {
    $SHOWCLI_NOBOOT = $true
    . (Join-Path $PSScriptRoot 'showcli.ps1')
}

$script:DeepCodeEsc = [string][char]27
$script:DeepCodeReset = $script:DeepCodeEsc + '[0m'
$script:DeepCodeWhalePath = Join-Path $PSScriptRoot '..\assets\deepcode\whale-pixel.txt'

function ConvertTo-DeepCodeAnsi {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Hex
    )
    $h = $Hex.TrimStart('#')
    $r = [Convert]::ToInt32($h.Substring(0, 2), 16)
    $g = [Convert]::ToInt32($h.Substring(2, 2), 16)
    $b = [Convert]::ToInt32($h.Substring(4, 2), 16)
    return $script:DeepCodeEsc + "[38;2;$r;$g;${b}m"
}

$script:DeepCodeInk = ConvertTo-DeepCodeAnsi -Hex '#F0EEE6'
$script:DeepCodeAccent = ConvertTo-DeepCodeAnsi -Hex '#D97757'
$script:DeepCodeMuted = ConvertTo-DeepCodeAnsi -Hex '#8A8580'

# Claude Code warm palette; the whale keeps the official DeepSeek blue.
$script:DeepCodePalette = @{
    background = '#262624'; foreground = '#F0EEE6'
    black = '#262624'; red = '#E5484D'; green = '#5EA73C'; yellow = '#D97757'
    blue = '#4D6BFE'; purple = '#8D6FC4'; cyan = '#4EA6A0'; white = '#8A8580'
    brightBlack = '#8A8580'; brightRed = '#E5484D'; brightGreen = '#7CC05A'
    brightYellow = '#D97757'; brightBlue = '#7C9BFF'; brightPurple = '#A58AD6'
    brightCyan = '#6FBFB8'; brightWhite = '#FFFFFF'
}

function Get-DeepCodeOscPalette {
    $esc = $script:DeepCodeEsc
    $s = $script:DeepCodePalette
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

# Reads whale-pixel.txt (rows of '#'/'.', from the official DeepSeek icon) and
# renders it with half-block glyphs. Empty cells are plain spaces so the whale
# has no background rectangle and the particle background shows through.
function Get-DeepCodeWhaleLines {
    $path = $script:DeepCodeWhalePath
    if (-not (Test-Path -LiteralPath $path)) { return @() }
    $rows = [System.IO.File]::ReadAllLines($path)
    if ($rows.Count -eq 0) { return @() }

    $lastInk = -1
    foreach ($row in $rows) {
        $idx = $row.LastIndexOf('#')
        if ($idx -gt $lastInk) { $lastInk = $idx }
    }
    if ($lastInk -lt 0) { return @() }
    $width = $lastInk + 1
    $script:DeepCodeWhaleWidth = $width

    $esc = $script:DeepCodeEsc
    $reset = $script:DeepCodeReset
    $topGlyph = [string][char]0x2580   # ▀ upper half
    $botGlyph = [string][char]0x2584   # ▄ lower half
    $fullGlyph = [string][char]0x2588  # █ full block
    $inkFg = $esc + '[38;2;77;107;254m'  # #4D6BFE, official DeepSeek blue

    $lines = @()
    for ($y = 0; $y -lt $rows.Count; $y += 2) {
        $top = $rows[$y]
        $bot = if ($y + 1 -lt $rows.Count) { $rows[$y + 1] } else { '' }
        $sb = New-Object System.Text.StringBuilder
        $runChar = ''
        $runStart = 0

        for ($x = 0; $x -lt $width; $x++) {
            $t = ($x -lt $top.Length -and $top[$x] -eq '#')
            $b = ($x -lt $bot.Length -and $bot[$x] -eq '#')
            if ($t -and $b) { $ch = $fullGlyph }
            elseif ($t) { $ch = $topGlyph }
            elseif ($b) { $ch = $botGlyph }
            else { $ch = ' ' }

            if ($x -eq 0) { $runChar = $ch; $runStart = 0 }
            elseif ($ch -ne $runChar) {
                $runLen = $x - $runStart
                if ($runChar -eq ' ') { [void]$sb.Append(' ' * $runLen) }
                else { [void]$sb.Append($inkFg + ($runChar * $runLen) + $reset) }
                $runChar = $ch; $runStart = $x
            }
        }
        if ($width -gt 0) {
            $runLen = $width - $runStart
            if ($runChar -eq ' ') { [void]$sb.Append(' ' * $runLen) }
            else { [void]$sb.Append($inkFg + ($runChar * $runLen) + $reset) }
        }
        $lines += $sb.ToString()
    }
    return $lines
}

function Get-DeepCodeHeaderTextLines {
    $ink = $script:DeepCodeInk
    $accent = $script:DeepCodeAccent
    $muted = $script:DeepCodeMuted
    $R = $script:DeepCodeReset
    return @(
        ($ink + 'D E E P S E E K' + $R),
        ($ink + 'SYNTHESIZE INTELLIGENCE' + $R),
        ($ink + 'H A R N E S S   O S' + $R),
        ($muted + 'AUTHORIZATION · REV 0.1.0' + $R),
        '',
        ($accent + '/help' + $R + $muted + '  need help?' + $R),
        ($accent + '/calm' + $R + $muted + '  particle background mode    ' + $R +
            $accent + '/showcli' + $R + $muted + '  cli index' + $R),
        ($accent + '/ask' + $R + $muted + '  ask deepseek    ' + $R +
            $accent + '/exit' + $R + $muted + '  leave' + $R),
        ($accent + 'Esc' + $R + $muted + '  clear screen and show welcome page' + $R)
    )
}

function Show-DeepCodeHeader {
    $whale = @(Get-DeepCodeWhaleLines)
    $whaleWidth = 32
    if ($whale.Count -gt 0 -and $script:DeepCodeWhaleWidth) {
        $whaleWidth = $script:DeepCodeWhaleWidth
    }
    $text = @(Get-DeepCodeHeaderTextLines)
    $rows = [Math]::Max($whale.Count, $text.Count)
    $offset = 0
    if ($whale.Count -gt $text.Count) {
        $offset = [int][Math]::Floor(($whale.Count - $text.Count) / 2)
    }
    $pad = ' ' * $whaleWidth
    for ($i = 0; $i -lt $rows; $i++) {
        $left = if ($i -lt $whale.Count) { $whale[$i] } else { $pad }
        $ti = $i - $offset
        $right = if ($ti -ge 0 -and $ti -lt $text.Count) { $text[$ti] } else { '' }
        Write-Host ('  ' + $left + '   ' + $right)
    }
    Write-Host ''
}

function Get-DeepCodeHelpLines {
    $accent = $script:DeepCodeAccent
    $muted = $script:DeepCodeMuted
    $R = $script:DeepCodeReset
    return @(
        '',
        ('  ' + $accent + 'deepcode' + $R + $muted + ' — Claude Code style skin interface for the DSU PowerShell theme' + $R),
        ('  ' + $muted + 'enter with `deepcode`; the PowerShell prompt stays usable; /exit leaves the interface' + $R),
        '',
        ('  ' + $accent + '/calm' + $R + $muted + ' — switch the particle background: /calm /wind /vortex /gravity /rain /burst (full-screen GIF)' + $R),
        ('  ' + $accent + '/showcli' + $R + $muted + ' [command] — interactive CLI index (includes the DEEPCODE command group); /showcli /show<cmd> opens subtrees' + $R),
        ('  ' + $accent + '/ask' + $R + $muted + ' <question> — ask deeplazy through the DeepSeek API; set $env:DEEPSEEK_API_KEY first; /ask /new clears history' + $R),
        ('  ' + $accent + '/model' + $R + $muted + ' — pick model strength: DeepSeek-V4.1-Flash-1214 / DeepSeek-V4-Pro-0813 x low/medium/high/max (arrow keys + Enter; default deepseek-flash · medium)' + $R),
        ('  ' + $accent + '/help' + $R + $muted + ' — show this help' + $R),
        ('  ' + $accent + '/exit' + $R + $muted + ' — leave deepcode and restore the ordinary DSU PowerShell prompt' + $R),
        ('  ' + $accent + 'Esc' + $R + $muted + ' — clear the screen and show the welcome page (when the input line is empty)' + $R),
        ''
    )
}

function Show-DeepCodeHelp {
    foreach ($line in (Get-DeepCodeHelpLines)) { Write-Host $line }
}

function Format-DeepCodePrompt {
    return ($script:DeepCodeAccent + 'deepcode ' + $script:DeepCodeReset +
        $script:DeepCodeAccent + '> ' + $script:DeepCodeReset)
}

$script:DeepCodeActive = $false
$script:DeepCodeOldPrompt = $null
$script:DeepCodeHadPrompt = $false
$script:DeepCodeOldTermTheme = $null
$script:DeepCodeEscapeBound = $false
$script:DeepCodeOldEscapeFunction = $null

# Esc on an empty prompt clears the screen and redraws the welcome page
# (handy after `clear`). Esc while typing keeps the default RevertLine.
$script:DeepCodeEscapeHandler = {
    param($Key, $Arg)
    $line = $null
    $cursor = 0
    try {
        [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    }
    catch { return }
    if ($line -and $line.Length -gt 0) {
        [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
        return
    }
    Show-DeepCodeWelcome
}

function Show-DeepCodeWelcome {
    if (-not $script:DeepCodeActive) { return }
    try { [Console]::Clear() }
    catch {
        try { Clear-Host } catch { }
    }
    Show-DeepCodeHeader
    try {
        $y = [Console]::CursorTop
        [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt($null, $y)
    }
    catch { }
}

function Register-DeepCodeEscapeKey {
    if ($script:DeepCodeEscapeBound) { return }
    if (-not (Get-Module PSReadLine)) {
        try { Import-Module PSReadLine -ErrorAction SilentlyContinue } catch { }
    }
    if (-not (Get-Module PSReadLine)) { return }
    try {
        $orig = Get-PSReadLineKeyHandler | Where-Object { $_.Key -eq 'Escape' } | Select-Object -First 1
        if ($orig -and $orig.Function) { $script:DeepCodeOldEscapeFunction = [string]$orig.Function }
        Set-PSReadLineKeyHandler -Chord Escape -ScriptBlock $script:DeepCodeEscapeHandler `
            -BriefDescription 'DeepCodeWelcome' `
            -Description 'Show the deepcode welcome page when the input line is empty'
        $script:DeepCodeEscapeBound = $true
    }
    catch { }
}

function Unregister-DeepCodeEscapeKey {
    if (-not $script:DeepCodeEscapeBound) { return }
    try {
        $restore = $script:DeepCodeOldEscapeFunction
        if (-not $restore) { $restore = 'RevertLine' }
        Set-PSReadLineKeyHandler -Chord Escape -Function $restore
    }
    catch { }
    $script:DeepCodeEscapeBound = $false
}

function /help { Show-DeepCodeHelp }

# ---- /ask: DeepSeek API chat ("deeplazy") ---------------------------------
# Users set $env:DEEPSEEK_API_KEY first. Defaults from the DeepSeek API platform:
#   model  deepseek-flash (DeepSeek-V4.1-Flash-1214)
#   effort medium (thinking enabled; see api-docs.deepseek.com/guides/thinking_mode)
$script:DeepCodeAskModel = 'deepseek-flash'
$script:DeepCodeAskEffort = 'medium'
$script:DeepCodeAskHistory = @()
$script:DeepCodeAskModels = @(
    @{ id = 'deepseek-flash'; label = 'flash-1214'; name = 'DeepSeek-V4.1-Flash-1214' },
    @{ id = 'deepseek-v4-pro'; label = 'v4-pro-0813'; name = 'DeepSeek-V4-Pro-0813' }
)
$script:DeepCodeAskEfforts = @('low', 'medium', 'high', 'max')

function Get-DeepCodeApiKey {
    $apiKey = [string]$env:DEEPSEEK_API_KEY
    $apiKey = $apiKey.Trim()
    if ($apiKey.Length -ge 2) {
        $firstChar = $apiKey.Substring(0, 1)
        $lastChar = $apiKey.Substring($apiKey.Length - 1, 1)
        if (($firstChar -eq '"' -and $lastChar -eq '"') -or
            ($firstChar -eq "'" -and $lastChar -eq "'")) {
            $apiKey = $apiKey.Substring(1, $apiKey.Length - 2).Trim()
        }
    }
    return $apiKey
}

function Get-DeepCodeAskModelLabel {
    param([string]$Model = $script:DeepCodeAskModel)
    foreach ($m in $script:DeepCodeAskModels) {
        if ($m.id -eq $Model) { return $m.label }
    }
    return $Model
}

function Get-DeepCodeAskChoices {
    $choices = @()
    foreach ($m in $script:DeepCodeAskModels) {
        foreach ($e in $script:DeepCodeAskEfforts) {
            $choices += @{ model = $m.id; label = $m.label; name = $m.name; effort = $e }
        }
    }
    return $choices
}

function Set-DeepCodeAskChoice {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Model,
        [Parameter(Mandatory = $true)]
        [string]$Effort
    )
    $script:DeepCodeAskModel = $Model
    $script:DeepCodeAskEffort = $Effort
    Write-Host ('  ' + $script:DeepCodeAccent + 'model' + $script:DeepCodeReset +
        $script:DeepCodeMuted + ' -> ' + (Get-DeepCodeAskModelLabel -Model $Model) +
        ' · effort ' + $Effort + $script:DeepCodeReset)
}

function Show-DeepCodeModelMenu {
    param(
        [Parameter(Mandatory = $true)]
        [int]$Selected,
        [switch]$Redraw
    )
    $choices = @(Get-DeepCodeAskChoices)
    $esc = $script:DeepCodeEsc
    $reset = $script:DeepCodeReset
    $sb = New-Object System.Text.StringBuilder
    if ($Redraw) {
        [void]$sb.Append($esc + '[' + ($choices.Count + 1) + 'A')
    }
    $i = 0
    foreach ($c in $choices) {
        if ($i -eq $Selected) {
            $line = $script:DeepCodeAccent + '  > ' + ($i + 1) + '. ' + $c.name + ' · ' + $c.effort + $reset
        }
        else {
            $mark = ''
            if ($c.model -eq $script:DeepCodeAskModel -and $c.effort -eq $script:DeepCodeAskEffort) {
                $mark = '  (current)'
            }
            $line = $script:DeepCodeMuted + '    ' + ($i + 1) + '. ' + $c.name + ' · ' + $c.effort + $mark + $reset
        }
        [void]$sb.Append($esc + '[K' + $line + "`r`n")
        $i++
    }
    [void]$sb.Append($esc + '[K' + $script:DeepCodeMuted + '  ↑/↓ move · Enter select · Esc cancel' + $reset + "`r`n")
    [Console]::Out.Write($sb.ToString())
    [Console]::Out.Flush()
}

function Read-DeepCodeModelPick {
    param(
        [Parameter(Mandatory = $true)]
        [int]$Initial
    )
    $choices = @(Get-DeepCodeAskChoices)
    $selected = $Initial
    Show-DeepCodeModelMenu -Selected $selected
    while ($true) {
        $key = $null
        try { $key = [Console]::ReadKey($true) } catch { return $null }
        if ($key.Key -eq [System.ConsoleKey]::UpArrow) {
            $selected = ($selected - 1 + $choices.Count) % $choices.Count
            Show-DeepCodeModelMenu -Selected $selected -Redraw
        }
        elseif ($key.Key -eq [System.ConsoleKey]::DownArrow) {
            $selected = ($selected + 1) % $choices.Count
            Show-DeepCodeModelMenu -Selected $selected -Redraw
        }
        elseif ($key.Key -eq [System.ConsoleKey]::Enter -or $key.Key -eq [System.ConsoleKey]::Escape) {
            try {
                [Console]::Out.Write($script:DeepCodeEsc + '[1A' + $script:DeepCodeEsc + '[K')
                [Console]::Out.Flush()
            }
            catch { }
            if ($key.Key -eq [System.ConsoleKey]::Escape) { return -1 }
            return $selected
        }
    }
}

function /model {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Words
    )
    $choices = @(Get-DeepCodeAskChoices)
    if ($Words.Count -gt 0) {
        $query = ($Words -join ' ').Trim()
        if ($query -match '^\d+$') {
            $n = [int]$query
            if ($n -ge 1 -and $n -le $choices.Count) {
                $c = $choices[$n - 1]
                Set-DeepCodeAskChoice -Model $c.model -Effort $c.effort
                return
            }
            Write-Host ('  ' + $script:DeepCodeMuted + 'invalid selection: ' + $query + $script:DeepCodeReset)
            return
        }
        $parts = $query -split '\s+'
        $modelKey = $parts[0].ToLowerInvariant()
        $effortKey = $script:DeepCodeAskEffort
        if ($parts.Count -gt 1) { $effortKey = $parts[1].ToLowerInvariant() }
        if ($modelKey -match '^(flash|flash-1214|deepseek-flash)$') { $modelKey = 'deepseek-flash' }
        elseif ($modelKey -match '^(pro|v4-pro|v4-pro-0813|deepseek-v4-pro)$') { $modelKey = 'deepseek-v4-pro' }
        $hit = $choices | Where-Object { $_.model -eq $modelKey -and $_.effort -eq $effortKey } | Select-Object -First 1
        if ($hit) { Set-DeepCodeAskChoice -Model $hit.model -Effort $hit.effort; return }
        Write-Host ('  ' + $script:DeepCodeMuted + 'usage: /model [1-8] | /model <flash|pro> [low|medium|high|max]' + $script:DeepCodeReset)
        return
    }

    Write-Host ''
    Write-Host ('  ' + $script:DeepCodeAccent + 'MODEL' + $script:DeepCodeReset +
        $script:DeepCodeMuted + '  current: ' + (Get-DeepCodeAskModelLabel) + ' · ' + $script:DeepCodeAskEffort + $script:DeepCodeReset)

    $current = 0
    for ($i = 0; $i -lt $choices.Count; $i++) {
        $c = $choices[$i]
        if ($c.model -eq $script:DeepCodeAskModel -and $c.effort -eq $script:DeepCodeAskEffort) {
            $current = $i
            break
        }
    }

    $interactive = $true
    try {
        if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected) { $interactive = $false }
    }
    catch { $interactive = $false }

    if ($interactive) {
        try {
            $picked = Read-DeepCodeModelPick -Initial $current
            if ($picked -eq -1) {
                Write-Host ('  ' + $script:DeepCodeMuted + 'cancelled' + $script:DeepCodeReset)
                return
            }
            if ($null -ne $picked) {
                $c = $choices[$picked]
                Set-DeepCodeAskChoice -Model $c.model -Effort $c.effort
                return
            }
        }
        catch {
            # fall through to the numbered prompt
        }
    }

    # Fallback for redirected/non-console hosts: numbered prompt.
    for ($i = 0; $i -lt $choices.Count; $i++) {
        $c = $choices[$i]
        $mark = if ($i -eq $current) { '  (current)' } else { '' }
        Write-Host ('   {0}. {1} · {2}{3}' -f ($i + 1), $c.name, $c.effort, $mark)
    }
    $pick = $null
    try { $pick = Read-Host ('  Select [1-8], Enter = keep') } catch { return }
    if ($null -eq $pick) { return }
    $pick = $pick.Trim()
    if ($pick -eq '') { return }
    if ($pick -match '^\d+$' -and [int]$pick -ge 1 -and [int]$pick -le $choices.Count) {
        $c = $choices[[int]$pick - 1]
        Set-DeepCodeAskChoice -Model $c.model -Effort $c.effort
        return
    }
    Write-Host ('  ' + $script:DeepCodeMuted + 'invalid selection' + $script:DeepCodeReset)
}

function /ask {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Words
    )
    $question = ($Words -join ' ').Trim()
    if (-not $question) {
        Write-Host ('  ' + $script:DeepCodeMuted + 'usage: /ask <question>   (/ask /new clears the conversation)' + $script:DeepCodeReset)
        return
    }
    if ($question -eq '/new') {
        $script:DeepCodeAskHistory = @()
        Write-Host ('  ' + $script:DeepCodeMuted + 'deeplazy conversation cleared' + $script:DeepCodeReset)
        return
    }
    $apiKey = Get-DeepCodeApiKey
    if (-not $apiKey) {
        Write-Host ('  ' + $script:DeepCodeAccent + 'DEEPSEEK_API_KEY is not set' + $script:DeepCodeReset +
            $script:DeepCodeMuted + ' — set it first: $env:DEEPSEEK_API_KEY = ''sk-...''' + $script:DeepCodeReset)
        return
    }

    $base = 'https://api.deepseek.com'
    if ($env:DEEPSEEK_BASE_URL) { $base = $env:DEEPSEEK_BASE_URL.TrimEnd('/') }
    $messages = @(
        @{ role = 'system'; content = 'You are deeplazy, a helpful assistant.' }
    )
    foreach ($m in $script:DeepCodeAskHistory) { $messages += $m }
    $messages += @{ role = 'user'; content = $question }

    $body = @{
        model = $script:DeepCodeAskModel
        messages = $messages
        reasoning_effort = $script:DeepCodeAskEffort
        thinking = @{ type = 'enabled' }
        stream = $false
    } | ConvertTo-Json -Depth 12 -Compress

    Write-Host ('  ' + $script:DeepCodeAccent + 'deeplazy' + $script:DeepCodeReset +
        $script:DeepCodeMuted + ' · ' + (Get-DeepCodeAskModelLabel) + ' · ' + $script:DeepCodeAskEffort + $script:DeepCodeReset)

    # PS 5.1's Invoke-WebRequest can throw IndexOutOfRange on some responses
    # (chunked/large bodies) and Invoke-RestMethod decodes charset-less JSON as
    # Latin-1. Use HttpClient and decode the bytes as UTF-8 ourselves.
    $jsonText = ''
    $status = 0
    try {
        Add-Type -AssemblyName System.Net.Http -ErrorAction SilentlyContinue
        try {
            [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12
        }
        catch { }
        $client = [System.Net.Http.HttpClient]::new()
        $client.Timeout = [TimeSpan]::FromSeconds(180)
        try {
            $req = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Post, [Uri]($base + '/chat/completions'))
            [void]$req.Headers.TryAddWithoutValidation('Authorization', 'Bearer ' + $apiKey)
            $req.Content = [System.Net.Http.StringContent]::new($body, [System.Text.Encoding]::UTF8, 'application/json')
            $respMsg = $client.SendAsync($req).GetAwaiter().GetResult()
            try {
                $bytes = $respMsg.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
                $jsonText = [System.Text.Encoding]::UTF8.GetString($bytes)
                $status = [int]$respMsg.StatusCode
            }
            finally {
                $respMsg.Dispose()
                $req.Dispose()
            }
        }
        finally { $client.Dispose() }
    }
    catch {
        Write-Host ('  ' + $script:DeepCodeAccent + 'request failed: ' + $_.Exception.Message + $script:DeepCodeReset)
        return
    }

    if ($status -ge 400) {
        Write-Host ('  ' + $script:DeepCodeAccent + 'request failed: HTTP ' + $status + $script:DeepCodeReset)
        if ($jsonText) { Write-Host ('  ' + $script:DeepCodeMuted + $jsonText + $script:DeepCodeReset) }
        if ($jsonText -match 'authentication|unauthorized|invalid') {
            $masked = '****'
            if ($apiKey.Length -ge 8) {
                $masked = $apiKey.Substring(0, 3) + '...' + $apiKey.Substring($apiKey.Length - 4)
            }
            Write-Host ('  ' + $script:DeepCodeMuted + 'key sent: ' + $masked + ' (length ' + $apiKey.Length +
                ', base ' + $base + ')' + $script:DeepCodeReset)
            Write-Host ('  ' + $script:DeepCodeMuted +
                'check $env:DEEPSEEK_API_KEY: a DeepSeek open-platform API key, set in this same PowerShell window, no spaces/quotes; regenerate at platform.deepseek.com if revoked' + $script:DeepCodeReset)
        }
        return
    }

    try { $resp = $jsonText | ConvertFrom-Json }
    catch {
        Write-Host ('  ' + $script:DeepCodeAccent + 'request failed: invalid JSON response' + $script:DeepCodeReset)
        return
    }

    $answer = ''
    if ($null -ne $resp.choices -and @($resp.choices).Count -gt 0) {
        $answer = [string]$resp.choices[0].message.content
    }
    if (-not $answer) {
        Write-Host ('  ' + $script:DeepCodeMuted + '(empty response)' + $script:DeepCodeReset)
        return
    }
    Write-Host ''
    foreach ($line in ($answer -split "`r?`n")) {
        Write-Host ('  ' + $script:DeepCodeInk + $line + $script:DeepCodeReset)
    }
    Write-Host ''
    $script:DeepCodeAskHistory += @{ role = 'user'; content = $question }
    $script:DeepCodeAskHistory += @{ role = 'assistant'; content = $answer }
}

# Enter the interface. Returns to the PowerShell prompt so normal PowerShell
# commands keep working; /exit restores the ordinary skin.
function deepcode {
    if (-not $script:DeepCodeActive) {
        $existingPrompt = Get-Command -Name prompt -CommandType Function -ErrorAction SilentlyContinue
        $script:DeepCodeHadPrompt = $null -ne $existingPrompt
        $script:DeepCodeOldPrompt = if ($existingPrompt) { $existingPrompt.ScriptBlock } else { $null }
        $script:DeepCodeOldTermTheme = $env:TERM_THEME
        $script:DeepCodeActive = $true
    }

    try {
        Get-DeepCodeOscPalette | ForEach-Object { [Console]::Out.Write($_) }
        [Console]::Out.Flush()
    }
    catch { }
    $env:TERM_THEME = 'dark'
    try { Clear-Host } catch { }
    Show-DeepCodeHeader
    Set-Item -Path function:global:prompt -Value ([scriptblock]::Create('Format-DeepCodePrompt'))
    Register-DeepCodeEscapeKey
}

function /exit {
    if (-not $script:DeepCodeActive) {
        Write-Host ('  ' + $script:DeepCodeMuted + 'not in deepcode mode' + $script:DeepCodeReset)
        return
    }
    $script:DeepCodeActive = $false
    Unregister-DeepCodeEscapeKey
    if ($script:DeepCodeHadPrompt -and $script:DeepCodeOldPrompt) {
        Set-Item -Path function:global:prompt -Value $script:DeepCodeOldPrompt
    }
    else {
        Remove-Item -Path function:global:prompt -Force -ErrorAction SilentlyContinue
    }
    if (Get-Command Get-DsuOscPalette -ErrorAction SilentlyContinue) {
        try {
            Get-DsuOscPalette | ForEach-Object { [Console]::Out.Write($_) }
            [Console]::Out.Flush()
        }
        catch { }
    }
    if ($null -ne $script:DeepCodeOldTermTheme) { $env:TERM_THEME = $script:DeepCodeOldTermTheme }
    else { Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue }
    Write-Host ''
    Write-Host ('  ' + $script:DeepCodeMuted + 'left deepcode — ordinary PowerShell skin' + $script:DeepCodeReset)
}
