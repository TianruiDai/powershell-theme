# DSU PowerShell theme - installer
# Idempotent: safe to run again. Backs up settings.json and the profile before touching them.
param(
    [switch]$SkipProfile
)

$ErrorActionPreference = 'Stop'

$repoRoot = $PSScriptRoot
$DSU_NOBOOT = $true
. (Join-Path $repoRoot 'src\dsu-theme.ps1')

# --- locate Windows Terminal settings.json ---
$pkgRoot = Join-Path $env:LOCALAPPDATA 'Packages'
$wtCandidates = Get-ChildItem -LiteralPath $pkgRoot -Directory -Filter 'Microsoft.WindowsTerminal*' -ErrorAction SilentlyContinue |
    ForEach-Object { Join-Path $_.FullName 'LocalState\settings.json' } |
    Where-Object { Test-Path -LiteralPath $_ }
$settingsPath = $wtCandidates | Select-Object -First 1
if (-not $settingsPath) {
    throw 'Windows Terminal settings.json not found. Is Windows Terminal installed?'
}
Write-Host "Settings file: $settingsPath"

# --- backup ---
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
Copy-Item -LiteralPath $settingsPath -Destination "$settingsPath.bak-$stamp"
Write-Host "Backup: $settingsPath.bak-$stamp"

# --- install the night scheme and point defaults at it ---
$wt = [System.IO.File]::ReadAllText($settingsPath) | ConvertFrom-Json
if ($null -eq $wt.schemes) { $wt.schemes = @() }
$wt.schemes = @($wt.schemes | Where-Object { $_.name -notin @('DSU Day', 'DSU Night') })

$wtSchemeKeys = @(
    'name', 'background', 'foreground', 'cursorColor', 'selectionBackground',
    'black', 'red', 'green', 'yellow', 'blue', 'purple', 'cyan', 'white',
    'brightBlack', 'brightRed', 'brightGreen', 'brightYellow',
    'brightBlue', 'brightPurple', 'brightCyan', 'brightWhite'
)
$scheme = Get-DsuScheme
$obj = New-Object PSObject
foreach ($k in $wtSchemeKeys) { Add-Member -InputObject $obj -NotePropertyName $k -NotePropertyValue $scheme[$k] }
$wt.schemes += $obj

$wt.profiles.defaults.colorScheme = $scheme.name

$json = $wt | ConvertTo-Json -Depth 10
[System.IO.File]::WriteAllText($settingsPath, $json + "`n", (New-Object System.Text.UTF8Encoding($true)))

# --- wire the profile (append missing lines only; never rewrite) ---
if (-not $SkipProfile) {
    $profilePath = Join-Path $env:USERPROFILE 'Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1'
    $dotSourceLine = '. "' + (Join-Path $repoRoot 'src\dsu-theme.ps1') + '"'
    $dotSourceShowcli = '. "' + (Join-Path $repoRoot 'src\showcli.ps1') + '"'
    $dotSourceParticles = '. "' + (Join-Path $repoRoot 'src\particles.ps1') + '"'
    $dotSourceDeepcode = '. "' + (Join-Path $repoRoot 'src\deepcode.ps1') + '"'
    $bypassLine = 'try { Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction Stop } catch {}'
    $existing = if (Test-Path -LiteralPath $profilePath) { [System.IO.File]::ReadAllText($profilePath) } else { '' }

    $missing = @()
    if ($existing -notmatch [regex]::Escape($bypassLine)) { $missing += 'bypass' }
    if ($existing -notmatch [regex]::Escape($dotSourceLine)) { $missing += 'theme' }
    if ($existing -notmatch [regex]::Escape($dotSourceShowcli)) { $missing += 'showcli' }
    if ($existing -notmatch [regex]::Escape($dotSourceParticles)) { $missing += 'particles' }
    if ($existing -notmatch [regex]::Escape($dotSourceDeepcode)) { $missing += 'deepcode' }

    if ($missing.Count -eq 0) {
        Write-Host 'Profile already wired, skipping.'
    }
    else {
        Copy-Item -LiteralPath $profilePath -Destination "$profilePath.bak-$stamp" -ErrorAction SilentlyContinue
        $out = New-Object System.Collections.Generic.List[string]
        if ($existing) {
            $existing -split "`r?`n" | ForEach-Object { $out.Add($_) }
        }
        if ('bypass' -in $missing) {
            $out.Insert(0, '# Restricted hosts (e.g. DSH terminal running with AllSigned) would block unsigned modules;')
            $out.Insert(0, '# a process-scoped Bypass unblocks them for this session only.')
            $out.Insert(0, $bypassLine)
        }
        if ('theme' -in $missing) { $out.Add($dotSourceLine) }
        if ('showcli' -in $missing) { $out.Add($dotSourceShowcli) }
        if ('particles' -in $missing) { $out.Add($dotSourceParticles) }
        if ('deepcode' -in $missing) { $out.Add($dotSourceDeepcode) }
        $sep = if ($existing -match "`r`n") { "`r`n" } else { "`n" }
        [System.IO.File]::WriteAllText($profilePath, (($out -join $sep) + $sep), (New-Object System.Text.UTF8Encoding($true)))
        Write-Host ("Profile wired (added: " + ($missing -join ', ') + "): $profilePath")
    }
}

# --- activate the versioned pre-commit hook ---
if (Test-Path -LiteralPath (Join-Path $repoRoot '.git')) {
    git -C $repoRoot config core.hooksPath hooks
    Write-Host 'Pre-commit hook activated (core.hooksPath = hooks).'
}

# --- verify ---
$check = [System.IO.File]::ReadAllText($settingsPath) | ConvertFrom-Json
Write-Host ("Schemes now: " + (@($check.schemes | ForEach-Object { $_.name }) -join ', '))
Write-Host "defaults.colorScheme: $($check.profiles.defaults.colorScheme)"
Write-Host 'Install complete.'
