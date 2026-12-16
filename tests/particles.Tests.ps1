# PARTICLES tests - seams: state read/write, preset set, gif path, orchestration, slash commands
$PARTICLES_NOBOOT = $true
$DSU_NOBOOT = $true
. "$PSScriptRoot\..\src\dsu-theme.ps1"
. "$PSScriptRoot\..\src\particles.ps1"

Describe 'Particle state file' {
    It 'defaults to calm when the state file is missing' {
        $p = Join-Path $env:TEMP ('particles-missing-' + [guid]::NewGuid() + '.json')
        try { (Read-ParticleState -Path $p).preset | Should Be 'calm' }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }

    It 'falls back to calm on malformed json' {
        $p = Join-Path $env:TEMP ('particles-bad-' + [guid]::NewGuid() + '.json')
        Set-Content -LiteralPath $p -Value '{oops' -Encoding UTF8
        try { (Read-ParticleState -Path $p).preset | Should Be 'calm' }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }

    It 'falls back to calm on an unknown preset' {
        $p = Join-Path $env:TEMP ('particles-bad-' + [guid]::NewGuid() + '.json')
        Set-Content -LiteralPath $p -Value '{"preset":"typhoon"}' -Encoding UTF8
        try { (Read-ParticleState -Path $p).preset | Should Be 'calm' }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }

    It 'reads a stored preset' {
        $p = Join-Path $env:TEMP ('particles-v-' + [guid]::NewGuid() + '.json')
        Set-Content -LiteralPath $p -Value '{"preset":"vortex"}' -Encoding UTF8
        try { (Read-ParticleState -Path $p).preset | Should Be 'vortex' }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }

    It 'writes the preset and reads it back' {
        $p = Join-Path $env:TEMP ('particles-w-' + [guid]::NewGuid() + '.json')
        try {
            Write-ParticleState -Path $p -Preset 'rain'
            (Read-ParticleState -Path $p).preset | Should Be 'rain'
        }
        finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
    }
}

Describe 'Particle presets and assets' {
    It 'knows the six presets' {
        ($script:ParticlePresets -join ',') | Should Be 'calm,wind,vortex,gravity,rain,burst'
    }

    It 'resolves every preset to an existing gif for both themes' {
        foreach ($theme in @('day', 'night')) {
            foreach ($preset in $script:ParticlePresets) {
                $gif = Get-ParticleGifPath -Preset $preset -Theme $theme
                (Test-Path -LiteralPath $gif) | Should Be $true
            }
        }
    }

    It 'rejects an unknown preset' {
        { Get-ParticleGifPath -Preset 'typhoon' -Theme 'night' } | Should Throw
    }
}

Describe 'Set-ParticleEffect orchestration' {
    It 'writes the background fields, the state file and the current preset' {
        $tmpSettings = Join-Path $env:TEMP ('wt-p-' + [guid]::NewGuid() + '.json')
        $statePath = Join-Path $env:TEMP ('ps-p-' + [guid]::NewGuid() + '.json')
        $sample = @"
{
    "profiles": {
        "defaults": {
            "colorScheme": "DSU Night"
        }
    },
    "schemes": [
        { "name": "DSU Night" }
    ]
}
"@
        [System.IO.File]::WriteAllText($tmpSettings, $sample, (New-Object System.Text.UTF8Encoding($false)))
        try {
            Set-ParticleEffect -Name 'vortex' -SettingsPath $tmpSettings -StatePath $statePath -Quiet
            $check = [System.IO.File]::ReadAllText($tmpSettings) | ConvertFrom-Json
            $check.profiles.defaults.backgroundImage | Should Match 'particles-night-vortex\.gif$'
            $check.profiles.defaults.backgroundImageOpacity | Should Be 0.5
            $check.profiles.defaults.backgroundImageStretchMode | Should Be 'none'
            (Read-ParticleState -Path $statePath).preset | Should Be 'vortex'
            $script:ParticleCurrent | Should Be 'vortex'
        }
        finally {
            Remove-Item -LiteralPath $tmpSettings, $statePath -Force -ErrorAction SilentlyContinue
        }
    }

    It 'picks the day gif when the day theme is active' {
        $tmpSettings = Join-Path $env:TEMP ('wt-p-' + [guid]::NewGuid() + '.json')
        $statePath = Join-Path $env:TEMP ('ps-p-' + [guid]::NewGuid() + '.json')
        $sample = '{ "profiles": { "defaults": { "colorScheme": "DSU Day" } } }'
        [System.IO.File]::WriteAllText($tmpSettings, $sample, (New-Object System.Text.UTF8Encoding($false)))
        $env:TERM_THEME = 'light'
        try {
            Set-ParticleEffect -Name 'calm' -SettingsPath $tmpSettings -StatePath $statePath -Quiet
            $check = [System.IO.File]::ReadAllText($tmpSettings) | ConvertFrom-Json
            $check.profiles.defaults.backgroundImage | Should Match 'particles-day-calm\.gif$'
        }
        finally {
            Remove-Item -LiteralPath $tmpSettings, $statePath -Force -ErrorAction SilentlyContinue
            Remove-Item Env:\TERM_THEME -ErrorAction SilentlyContinue
        }
    }

    It 'survives a JSONC settings file with comments via the line-level fallback' {
        $tmpSettings = Join-Path $env:TEMP ('wt-p-' + [guid]::NewGuid() + '.json')
        $statePath = Join-Path $env:TEMP ('ps-p-' + [guid]::NewGuid() + '.json')
        $sample = @"
// user comment
{
    "profiles": {
        "defaults": {
            "colorScheme": "DSU Night"
        }
    }
}
"@
        [System.IO.File]::WriteAllText($tmpSettings, $sample, (New-Object System.Text.UTF8Encoding($false)))
        try {
            Set-ParticleEffect -Name 'rain' -SettingsPath $tmpSettings -StatePath $statePath -Quiet
            $after = [System.IO.File]::ReadAllText($tmpSettings)
            $after | Should Match '// user comment'
            $after | Should Match '"backgroundImage"\s*:\s*"[^"]*particles-night-rain\.gif",'
        }
        finally {
            Remove-Item -LiteralPath $tmpSettings, $statePath -Force -ErrorAction SilentlyContinue
        }
    }
}

Describe 'Particle slash commands' {
    It 'defines the six slash commands' {
        foreach ($cmd in @('/calm', '/wind', '/vortex', '/gravity', '/rain', '/burst')) {
            { Get-Command -Name $cmd -ErrorAction Stop } | Should Not Throw
        }
    }

    It 'each slash command forwards to its preset' {
        Mock Set-ParticleEffect {}
        try {
            /wind
            Assert-MockCalled Set-ParticleEffect -Times 1 -ParameterFilter { $Name -eq 'wind' }
            /burst
            Assert-MockCalled Set-ParticleEffect -Times 1 -ParameterFilter { $Name -eq 'burst' }
        }
        finally {
            . "$PSScriptRoot\..\src\particles.ps1"
        }
    }

    It 'registers a theme-switch hook' {
        $count = @($script:DsuThemeHooks).Count
        $count | Should BeGreaterThan 0
    }
}
