# DEEPCODE installer: wires the `deepcode` command into the PowerShell profile and
# uninstalls the old DSU skin from Windows Terminal settings and the profile.
# Idempotent: safe to run again. Backs up settings.json and the profile first.
param(
    [switch]$SkipProfile
)

$ErrorActionPreference = 'Stop'

$repoRoot = $PSScriptRoot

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

# --- uninstall the old DSU skin from Windows Terminal settings ---
$wt = [System.IO.File]::ReadAllText($settingsPath) | ConvertFrom-Json
if ($null -ne $wt.schemes) {
    $wt.schemes = @($wt.schemes | Where-Object { $_.name -notin @('DSU Day', 'DSU Night') })
}
$defaults = $wt.profiles.defaults
$defaultsProps = @($defaults.PSObject.Properties.Name)
if (($defaultsProps -contains 'colorScheme') -and ($defaults.colorScheme -in @('DSU Day', 'DSU Night'))) {
    $defaults.PSObject.Properties.Remove('colorScheme')
}
$backgroundImage = ''
if ($defaultsProps -contains 'backgroundImage') { $backgroundImage = [string]$defaults.backgroundImage }
if ($backgroundImage -and ($backgroundImage -match 'powershell-theme\\assets\\particles\\')) {
    foreach ($k in @('backgroundImage', 'backgroundImageOpacity', 'backgroundImageStretchMode')) {
        if (@($defaults.PSObject.Properties.Name) -contains $k) {
            $defaults.PSObject.Properties.Remove($k)
        }
    }
}
$json = $wt | ConvertTo-Json -Depth 10
[System.IO.File]::WriteAllText($settingsPath, $json + "`n", (New-Object System.Text.UTF8Encoding($true)))
Write-Host 'Old DSU skin removed from Windows Terminal settings (DSU schemes + particle background).'

# --- remove the obsolete theme state file ---
$legacyState = Join-Path $env:USERPROFILE '.ps-theme.json'
if (Test-Path -LiteralPath $legacyState) {
    Remove-Item -LiteralPath $legacyState -Force
    Write-Host "Removed obsolete state: $legacyState"
}

# --- wire the profile: keep only the deepcode entry point ---
if (-not $SkipProfile) {
    $profilePath = Join-Path $env:USERPROFILE 'Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1'
    $dotSourceDeepcode = '. "' + (Join-Path $repoRoot 'src\deepcode.ps1') + '"'
    $bypassLine = 'try { Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction Stop } catch {}'
    $existing = if (Test-Path -LiteralPath $profilePath) { [System.IO.File]::ReadAllText($profilePath) } else { '' }
    $sep = if ($existing -match "`r`n") { "`r`n" } else { "`n" }
    $lines = @($existing -split "`r?`n")

    # drop the old DSU bootstrap lines and any previous module dot-sources
    $kept = New-Object System.Collections.Generic.List[string]
    foreach ($line in $lines) {
        if ($line -match '^\s*\.\s+"[^"]*\\src\\(dsu-theme|showcli|particles|deepcode)\.ps1"\s*$') { continue }
        if ($line -match '^# DSU PowerShell theme - ') { continue }
        if ($line -match '^# Theme repo: ') { continue }
        if ($line -match '^# Restricted hosts') { continue }
        if ($line -match '^# unsigned module below') { continue }
        if ($line -match '^# a process-scoped Bypass') { continue }
        $kept.Add($line)
    }
    while ($kept.Count -gt 0 -and $kept[$kept.Count - 1].Trim() -eq '') {
        $kept.RemoveAt($kept.Count - 1)
    }

    $hasBypass = $false
    $hasDeepcode = $false
    foreach ($line in $kept) {
        if ($line.Contains($bypassLine)) { $hasBypass = $true }
        if ($line.Contains($dotSourceDeepcode)) { $hasDeepcode = $true }
    }
    if (-not $hasBypass) { $kept.Insert(0, $bypassLine) }
    if (-not $hasDeepcode) { $kept.Add($dotSourceDeepcode) }

    if (Test-Path -LiteralPath $profilePath) {
        Copy-Item -LiteralPath $profilePath -Destination "$profilePath.bak-$stamp" -ErrorAction SilentlyContinue
    }
    [System.IO.File]::WriteAllText($profilePath, (($kept -join $sep) + $sep), (New-Object System.Text.UTF8Encoding($true)))
    Write-Host "Profile wired: deepcode entry point only ($profilePath)"
}

# --- activate the versioned pre-commit hook ---
if (Test-Path -LiteralPath (Join-Path $repoRoot '.git')) {
    git -C $repoRoot config core.hooksPath hooks
    Write-Host 'Pre-commit hook activated (core.hooksPath = hooks).'
}

# --- verify ---
$check = [System.IO.File]::ReadAllText($settingsPath) | ConvertFrom-Json
$schemeNames = @($check.schemes | ForEach-Object { $_.name })
Write-Host ("Schemes now: " + ($schemeNames -join ', '))
Write-Host "defaults.colorScheme: $($check.profiles.defaults.colorScheme)"
Write-Host 'Install complete.'
