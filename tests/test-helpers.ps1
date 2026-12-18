# Shared test fixtures. Dot-source from Pester test files:
#   . "$PSScriptRoot\test-helpers.ps1"

function New-TestWtSettings {
    param(
        [string]$Scheme = 'DSU Night',
        [switch]$WithSchemes,
        [switch]$WithLegacySchemes,
        [switch]$WithComments,
        [string]$ProfileName = '',
        [string]$OnlyScheme = '',
        [string]$ForeignScheme = '',
        [string]$BackgroundImage = '',
        [string]$BackgroundImageOpacity = '',
        [string]$BackgroundImageStretchMode = ''
    )
    $lines = @()
    if ($WithComments) { $lines += '// user comment' }
    $lines += '{'
    $lines += '    "profiles": {'
    $lines += '        "defaults": {'
    $defaultItems = @()
    if ($Scheme) { $defaultItems += ('            "colorScheme": "' + $Scheme + '"') }
    if ($BackgroundImage) { $defaultItems += ('            "backgroundImage": "' + ($BackgroundImage -replace '\\', '\\') + '"') }
    if ($BackgroundImageOpacity) { $defaultItems += ('            "backgroundImageOpacity": ' + $BackgroundImageOpacity) }
    if ($BackgroundImageStretchMode) { $defaultItems += ('            "backgroundImageStretchMode": "' + $BackgroundImageStretchMode + '"') }
    for ($i = 0; $i -lt $defaultItems.Count; $i++) {
        $comma = if ($i -lt $defaultItems.Count - 1) { ',' } else { '' }
        $lines += ($defaultItems[$i] + $comma)
    }
    $lines += ('        }' + $(if ($ProfileName) { ',' } else { '' }))
    if ($ProfileName) {
        $lines += '        "list": ['
        $lines += ('            { "name": "' + $ProfileName + '" }')
        $lines += '        ]'
    }
    $schemeNames = @()
    if ($OnlyScheme) { $schemeNames += $OnlyScheme }
    elseif ($WithLegacySchemes) { $schemeNames += @('DSU Day', 'DSU Night') }
    elseif ($WithSchemes) { $schemeNames += 'DSU Night' }
    if ($ForeignScheme) { $schemeNames += $ForeignScheme }
    $hasSchemes = $schemeNames.Count -gt 0
    $lines += ('    }' + $(if ($hasSchemes) { ',' } else { '' }))
    if ($hasSchemes) {
        $lines += '    "schemes": ['
        for ($i = 0; $i -lt $schemeNames.Count; $i++) {
            $comma = if ($i -lt $schemeNames.Count - 1) { ',' } else { '' }
            $lines += ('        { "name": "' + $schemeNames[$i] + '" }' + $comma)
        }
        $lines += '    ]'
    }
    $lines += '}'
    return ($lines -join "`r`n")
}
