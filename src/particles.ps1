# PARTICLES - physics-preset particle backgrounds for the DSU terminal theme.
# Slash commands switch Windows Terminal backgroundImage presets; parameters
# per preset live in tools/make-particles.py (single source of truth).
#   /calm /wind /vortex /gravity /rain /burst
# The active GIF follows the theme: switching theme re-mounts the current
# preset through the theme-switch hook.

$script:ParticleStatePath = Join-Path $env:USERPROFILE '.ps-particles.json'
if (-not $script:DsuWtSettingsPath) {
    $script:DsuWtSettingsPath = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'
}
$script:WtFile = $script:DsuWtSettingsPath
$script:ParticleCurrent = 'calm'
$script:ParticleHookRegistered = $false

$script:ParticlePresets = @('calm', 'wind', 'vortex', 'gravity', 'rain', 'burst')

$script:PtReset = [string][char]27 + '[0m'
$script:PtOrange = [string][char]27 + '[38;2;255;117;0m'

function Read-ParticleState {
    param(
        [string]$Path = $script:ParticleStatePath
    )
    $default = @{ preset = 'calm' }
    if (-not (Test-Path -LiteralPath $Path)) { return $default }
    try {
        $state = [System.IO.File]::ReadAllText($Path) | ConvertFrom-Json -ErrorAction Stop
    }
    catch {
        return $default
    }
    if ($null -eq $state -or $state.preset -notin $script:ParticlePresets) { return $default }
    return @{ preset = [string]$state.preset }
}

function Write-ParticleState {
    param(
        [string]$Path = $script:ParticleStatePath,
        [Parameter(Mandatory = $true)]
        [ValidateSet('calm', 'wind', 'vortex', 'gravity', 'rain', 'burst')]
        [string]$Preset
    )
    $json = @{ preset = $Preset } | ConvertTo-Json -Compress
    Set-Content -LiteralPath $Path -Value $json -Encoding UTF8
}

function Get-ParticleGifPath {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('calm', 'wind', 'vortex', 'gravity', 'rain', 'burst')]
        [string]$Preset,
        [ValidateSet('day', 'night')]
        [string]$Theme = 'night'
    )
    $gif = Join-Path $PSScriptRoot "..\assets\particles\particles-$Theme-$Preset.gif"
    return [System.IO.Path]::GetFullPath($gif)
}

function Get-ParticleTheme {
    if ($env:TERM_THEME -eq 'light') { return 'day' }
    return 'night'
}

function Set-ParticleEffect {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('calm', 'wind', 'vortex', 'gravity', 'rain', 'burst')]
        [string]$Name,
        [string]$SettingsPath = $script:WtFile,
        [string]$StatePath = $script:ParticleStatePath,
        [switch]$Quiet
    )
    $gif = Get-ParticleGifPath -Preset $Name -Theme (Get-ParticleTheme)
    if (-not (Test-Path -LiteralPath $gif)) {
        Write-Warning "Particle GIF missing: $gif (run tools/make-particles.py)"
        return
    }

    Write-ParticleState -Path $StatePath -Preset $Name
    $script:ParticleCurrent = $Name

    if (Test-Path -LiteralPath $SettingsPath) {
        $text = [System.IO.File]::ReadAllText($SettingsPath)
        $gifJson = '"' + ($gif -replace '\\', '\\') + '"'
        $fields = @{
            backgroundImage = $gifJson
            backgroundImageOpacity = '0.5'
            backgroundImageStretchMode = '"none"'
        }
        try {
            $wt = $text | ConvertFrom-Json
            $d = $wt.profiles.defaults
            $already = ($d.backgroundImage -eq $gif) -and
                ($d.backgroundImageOpacity -eq 0.5) -and
                ($d.backgroundImageStretchMode -eq 'none')
            if (-not $already) {
                Add-Member -InputObject $d -NotePropertyName backgroundImage -NotePropertyValue $gif -Force
                Add-Member -InputObject $d -NotePropertyName backgroundImageOpacity -NotePropertyValue 0.5 -Force
                Add-Member -InputObject $d -NotePropertyName backgroundImageStretchMode -NotePropertyValue 'none' -Force
                $json = $wt | ConvertTo-Json -Depth 10
                [System.IO.File]::WriteAllText($SettingsPath, $json + "`n", (New-Object System.Text.UTF8Encoding($true)))
            }
        }
        catch {
            # JSONC or unusual structure: line-level upsert keeps comments intact
            $updated = Edit-DsuDefaultsFields -Text $text -Fields $fields
            if ($updated -ne $text) {
                [System.IO.File]::WriteAllText($SettingsPath, $updated, (New-Object System.Text.UTF8Encoding($true)))
            }
        }
    }

    if (-not $Quiet) {
        Write-Host (($script:PtOrange) + "Particles -> $Name (" + (Get-ParticleTheme) + ")" + $script:PtReset)
    }
}

function /calm { Set-ParticleEffect 'calm' }
function /wind { Set-ParticleEffect 'wind' }
function /vortex { Set-ParticleEffect 'vortex' }
function /gravity { Set-ParticleEffect 'gravity' }
function /rain { Set-ParticleEffect 'rain' }
function /burst { Set-ParticleEffect 'burst' }

# Re-mount the current preset whenever the theme switches (day/night boards).
if (-not $script:ParticleHookRegistered) {
    $script:DsuThemeHooks = @($script:DsuThemeHooks) + @({
        param($themeName)
        if ($script:ParticleCurrent) {
            Set-ParticleEffect -Name $script:ParticleCurrent -Quiet
        }
    })
    $script:ParticleHookRegistered = $true
}

if (-not $PARTICLES_NOBOOT) {
    $state = Read-ParticleState
    Set-ParticleEffect -Name $state.preset -Quiet
}
