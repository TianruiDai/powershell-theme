# Shared test fixtures. Dot-source from Pester test files:
#   . "$PSScriptRoot\test-helpers.ps1"

function New-TestWtSettings {
    param(
        [string]$Scheme = 'DSU Night',
        [switch]$WithSchemes,
        [switch]$WithComments,
        [string]$ProfileName = '',
        [string]$OnlyScheme = ''
    )
    $lines = @()
    if ($WithComments) { $lines += '// user comment' }
    $lines += '{'
    $lines += '    "profiles": {'
    $lines += '        "defaults": {'
    $lines += ('            "colorScheme": "' + $Scheme + '"')
    $lines += ('        }' + $(if ($ProfileName) { ',' } else { '' }))
    if ($ProfileName) {
        $lines += '        "list": ['
        $lines += ('            { "name": "' + $ProfileName + '" }')
        $lines += '        ]'
    }
    $hasSchemes = $WithSchemes -or $OnlyScheme
    $lines += ('    }' + $(if ($hasSchemes) { ',' } else { '' }))
    if ($hasSchemes) {
        $lines += '    "schemes": ['
        if ($OnlyScheme) {
            $lines += ('        { "name": "' + $OnlyScheme + '" }')
        }
        else {
            $lines += '        { "name": "DSU Day" },'
            $lines += '        { "name": "DSU Night" }'
        }
        $lines += '    ]'
    }
    $lines += '}'
    return ($lines -join "`r`n")
}
