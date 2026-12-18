# DEEPCODE installer: wires the `deepcode` command into the PowerShell profile and
# uninstalls the old DSU skin from Windows Terminal settings and the profile.
# Idempotent: safe to run again. Backs up settings.json and the profile first.
param(
    [switch]$SkipProfile
)

$ErrorActionPreference = 'Stop'

$repoRoot = $PSScriptRoot
. (Join-Path $repoRoot 'tools\install-helpers.ps1')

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
$wtText = [System.IO.File]::ReadAllText($settingsPath)
$updatedWt = Update-DeepCodeWtSettings -Text $wtText
[System.IO.File]::WriteAllText($settingsPath, $updatedWt + "`n", (New-Object System.Text.UTF8Encoding($true)))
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
    $existing = if (Test-Path -LiteralPath $profilePath) { [System.IO.File]::ReadAllText($profilePath) } else { '' }
    $updatedProfile = Update-DeepCodeProfile -Text $existing -RepoRoot $repoRoot
    if (Test-Path -LiteralPath $profilePath) {
        Copy-Item -LiteralPath $profilePath -Destination "$profilePath.bak-$stamp" -ErrorAction SilentlyContinue
    }
    [System.IO.File]::WriteAllText($profilePath, $updatedProfile, (New-Object System.Text.UTF8Encoding($true)))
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
