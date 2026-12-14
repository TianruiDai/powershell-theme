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

# --- install the two schemes and point defaults at the remembered theme ---
$wt = [System.IO.File]::ReadAllText($settingsPath) | ConvertFrom-Json
if ($null -eq $wt.schemes) { $wt.schemes = @() }
$wt.schemes = @($wt.schemes | Where-Object { $_.name -notin @('DSU Day', 'DSU Night') })

$wtSchemeKeys = @(
    'name', 'background', 'foreground', 'cursorColor', 'selectionBackground',
    'black', 'red', 'green', 'yellow', 'blue', 'purple', 'cyan', 'white',
    'brightBlack', 'brightRed', 'brightGreen', 'brightYellow',
    'brightBlue', 'brightPurple', 'brightCyan', 'brightWhite'
)
foreach ($themeName in @('day', 'night')) {
    $scheme = Get-DsuScheme -Name $themeName
    $obj = New-Object PSObject
    foreach ($k in $wtSchemeKeys) { Add-Member -InputObject $obj -NotePropertyName $k -NotePropertyValue $scheme[$k] }
    $wt.schemes += $obj
}

$state = Read-DsuState
$wt.profiles.defaults.colorScheme = (Get-DsuScheme -Name $state.theme).name

$json = $wt | ConvertTo-Json -Depth 10
[System.IO.File]::WriteAllText($settingsPath, $json + "`n", (New-Object System.Text.UTF8Encoding($true)))

# --- wire the profile ---
if (-not $SkipProfile) {
    $profilePath = Join-Path $env:USERPROFILE 'Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1'
    $dotSourceLine = '. "' + (Join-Path $repoRoot 'src\dsu-theme.ps1') + '"'
    $dotSourceShowcli = '. "' + (Join-Path $repoRoot 'src\showcli.ps1') + '"'
    if (-not (Test-Path -LiteralPath $profilePath)) {
        $existing = ''
    }
    else {
        $existing = [System.IO.File]::ReadAllText($profilePath)
    }
    $hasWire = ($existing -match [regex]::Escape($dotSourceLine)) -and
        ($existing -match [regex]::Escape($dotSourceShowcli)) -and
        ($existing -match 'Set-ExecutionPolicy -Scope Process Bypass')
    if (-not $hasWire) {
        if (Test-Path -LiteralPath $profilePath) {
            Copy-Item -LiteralPath $profilePath -Destination "$profilePath.bak-$stamp"
        }
        $newProfile = "# DSU PowerShell theme - dot-source the theme module.`r`n# Theme repo: $repoRoot`r`n" +
            "# Restricted hosts (e.g. DSH terminal running with AllSigned) would block the unsigned module;`r`n" +
            "# a process-scoped Bypass unblocks it for this session only.`r`n" +
            "try { Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction Stop } catch {}`r`n" +
            "$dotSourceLine`r`n" +
            "$dotSourceShowcli`r`n"
        [System.IO.File]::WriteAllText($profilePath, $newProfile, (New-Object System.Text.UTF8Encoding($true)))
        Write-Host "Profile wired: $profilePath"
    }
    else {
        Write-Host 'Profile already wired, skipping.'
    }
}

# --- verify ---
$check = [System.IO.File]::ReadAllText($settingsPath) | ConvertFrom-Json
Write-Host ("Schemes now: " + (@($check.schemes | ForEach-Object { $_.name }) -join ', '))
Write-Host "defaults.colorScheme: $($check.profiles.defaults.colorScheme)"
Write-Host 'Install complete.'
