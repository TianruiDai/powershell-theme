# tools/install-helpers.ps1 - deterministic transforms used by install.ps1.
# Kept separate so tests/install-helpers.Tests.ps1 can cover the settings and
# profile surgery against fixtures instead of the real machine.

function Update-DeepCodeWtSettings {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Text
    )
    $wt = $Text | ConvertFrom-Json
    if ($null -ne $wt.schemes) {
        $wt.schemes = @($wt.schemes | Where-Object { $_.name -notin @('DSU Day', 'DSU Night') })
    }
    if ($null -ne $wt.profiles -and $null -ne $wt.profiles.defaults) {
        $defaults = $wt.profiles.defaults
        $props = @($defaults.PSObject.Properties.Name)
        if (($props -contains 'colorScheme') -and ($defaults.colorScheme -in @('DSU Day', 'DSU Night'))) {
            $defaults.PSObject.Properties.Remove('colorScheme')
        }
        $backgroundImage = ''
        if ($props -contains 'backgroundImage') { $backgroundImage = [string]$defaults.backgroundImage }
        if ($backgroundImage -and ($backgroundImage -match '\\assets\\particles\\')) {
            foreach ($k in @('backgroundImage', 'backgroundImageOpacity', 'backgroundImageStretchMode')) {
                if (@($defaults.PSObject.Properties.Name) -contains $k) {
                    $defaults.PSObject.Properties.Remove($k)
                }
            }
        }
    }
    return ($wt | ConvertTo-Json -Depth 10)
}

function Update-DeepCodeProfile {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string]$Text,
        [Parameter(Mandatory = $true)]
        [string]$RepoRoot
    )
    $dotSourceDeepcode = '. "' + (Join-Path $RepoRoot 'src\deepcode.ps1') + '"'
    $bypassLine = 'try { Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction Stop } catch {}'
    $sep = if ($Text -match "`r`n") { "`r`n" } else { "`n" }
    $lines = @($Text -split "`r?`n")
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
    return (($kept -join $sep) + $sep)
}
