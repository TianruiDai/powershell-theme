# Installer helper tests - settings/profile surgery stays fixture-only.
$DSU_NOBOOT = $true
. "$PSScriptRoot\test-helpers.ps1"
. "$PSScriptRoot\..\tools\install-helpers.ps1"

Describe 'Update-DeepCodeWtSettings' {
    It 'removes DSU Day and DSU Night schemes but keeps other schemes' {
        $sample = New-TestWtSettings -Scheme 'DSU Night' -WithLegacySchemes -ForeignScheme "Tianrui's theme"
        $wt = Update-DeepCodeWtSettings -Text $sample | ConvertFrom-Json
        $names = @($wt.schemes | ForEach-Object { $_.name })
        ($names -join ',') | Should Be "Tianrui's theme"
    }

    It 'removes a DSU colorScheme override from defaults' {
        $sample = New-TestWtSettings -Scheme 'DSU Night' -WithSchemes
        $wt = Update-DeepCodeWtSettings -Text $sample | ConvertFrom-Json
        @($wt.profiles.defaults.PSObject.Properties.Name) -contains 'colorScheme' | Should Be $false
    }

    It 'keeps a non-DSU colorScheme override' {
        $sample = New-TestWtSettings -Scheme "Tianrui's theme" -WithSchemes
        $wt = Update-DeepCodeWtSettings -Text $sample | ConvertFrom-Json
        $wt.profiles.defaults.colorScheme | Should Be "Tianrui's theme"
    }

    It 'removes particle background fields pointing into assets\particles' {
        $sample = New-TestWtSettings -Scheme "Tianrui's theme" `
            -BackgroundImage 'C:\repo\assets\particles\particles-night-calm.gif' `
            -BackgroundImageOpacity '0.5' -BackgroundImageStretchMode 'uniformToFill'
        $wt = Update-DeepCodeWtSettings -Text $sample | ConvertFrom-Json
        $props = @($wt.profiles.defaults.PSObject.Properties.Name)
        $props -contains 'backgroundImage' | Should Be $false
        $props -contains 'backgroundImageOpacity' | Should Be $false
        $props -contains 'backgroundImageStretchMode' | Should Be $false
    }

    It 'keeps a user-supplied background image' {
        $sample = New-TestWtSettings -Scheme "Tianrui's theme" `
            -BackgroundImage 'C:\Users\me\wallpaper.jpg' `
            -BackgroundImageOpacity '0.4' -BackgroundImageStretchMode 'uniform'
        $wt = Update-DeepCodeWtSettings -Text $sample | ConvertFrom-Json
        $wt.profiles.defaults.backgroundImage | Should Be 'C:\Users\me\wallpaper.jpg'
        $wt.profiles.defaults.backgroundImageOpacity | Should Be 0.4
        $wt.profiles.defaults.backgroundImageStretchMode | Should Be 'uniform'
    }
}

Describe 'Update-DeepCodeProfile' {
    $oldProfile = @"
# DSU PowerShell theme - dot-source the theme module.
# Theme repo: C:\repo
# Restricted hosts (e.g. DSH terminal running with AllSigned) would block the
# unsigned module below; a process-scoped Bypass unblocks it for this session only.
try { Set-ExecutionPolicy -Scope Process Bypass -Force -ErrorAction Stop } catch {}
. "C:\repo\src\dsu-theme.ps1"
. "C:\repo\src\showcli.ps1"
. "C:\repo\src\particles.ps1"
"@

    It 'drops the old DSU bootstrap lines and leaves bypass + deepcode entry point' {
        $out = Update-DeepCodeProfile -Text $oldProfile -RepoRoot 'C:\repo'
        $out | Should Not Match 'dsu-theme|showcli|particles|Theme repo|DSU PowerShell theme'
        $out | Should Match 'Bypass -Force'
        $out | Should Match 'src\\deepcode\.ps1'
    }

    It 'preserves unrelated user profile lines' {
        $text = "Set-Alias ll Get-ChildItem`n. `"C:\repo\src\dsu-theme.ps1`"`nWrite-Host hi"
        $out = Update-DeepCodeProfile -Text $text -RepoRoot 'C:\repo'
        $out | Should Match 'Set-Alias ll Get-ChildItem'
        $out | Should Match 'Write-Host hi'
        $out | Should Not Match 'dsu-theme'
    }

    It 'adds bypass + deepcode entry when the profile is empty' {
        $out = Update-DeepCodeProfile -Text '' -RepoRoot 'C:\repo'
        $nonEmpty = @($out -split "`r?`n" | Where-Object { $_.Trim() -ne '' })
        $nonEmpty.Count | Should Be 2
        $nonEmpty[0] | Should Match 'Bypass -Force'
        $nonEmpty[1] | Should Be ('. "' + 'C:\repo' + '\src\deepcode.ps1"')
    }

    It 'is idempotent' {
        $once = Update-DeepCodeProfile -Text $oldProfile -RepoRoot 'C:\repo'
        $twice = Update-DeepCodeProfile -Text $once -RepoRoot 'C:\repo'
        $twice | Should Be $once
    }

    It 'preserves CRLF when the profile uses CRLF' {
        $text = "Write-Host a`r`nWrite-Host b`r`n"
        $out = Update-DeepCodeProfile -Text $text -RepoRoot 'C:\repo'
        $out.Contains("`r`n") | Should Be $true
        $out | Should Match 'Write-Host a'
        $out | Should Match 'Write-Host b'
    }
}
