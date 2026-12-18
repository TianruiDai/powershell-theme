# DEEPCODE tests - seams: OSC palette, whale/header, help text, prompt, /model, /ask key, Esc binding
$DSU_NOBOOT = $true
$PARTICLES_NOBOOT = $true
$SHOWCLI_NOBOOT = $true
. "$PSScriptRoot\..\src\dsu-theme.ps1"
. "$PSScriptRoot\..\src\showcli.ps1"
. "$PSScriptRoot\..\src\particles.ps1"
. "$PSScriptRoot\..\src\deepcode.ps1"
. "$PSScriptRoot\test-helpers.ps1"

Describe 'DeepCode OSC palette and prompt' {
    It 'emits 18 sequences with the warm-dark background and cream foreground' {
        $seq = @(Get-DeepCodeOscPalette)
        $seq.Count | Should Be 18
        $joined = $seq -join "`n"
        $joined | Should Match ([regex]::Escape([string][char]27 + ']11;#262624' + [string][char]27 + '\'))
        $joined | Should Match ([regex]::Escape([string][char]27 + ']10;#F0EEE6' + [string][char]27 + '\'))
    }

    It 'formats the prompt as deepcode > without the old chevron glyph' {
        $p = Format-DeepCodePrompt
        $p | Should Match 'deepcode'
        $p | Should Match '> '
        $p | Should Not Match '❯'
    }

    It 'resets the OSC palette/fg/bg when leaving deepcode' {
        $reset = @(Get-DeepCodeOscReset)
        $reset.Count | Should Be 3
        $joined = $reset -join ''
        $joined | Should Match ([regex]::Escape([string][char]27 + ']104' + [string][char]27 + '\'))
        $joined | Should Match ([regex]::Escape([string][char]27 + ']110' + [string][char]27 + '\'))
        $joined | Should Match ([regex]::Escape([string][char]27 + ']111' + [string][char]27 + '\'))
    }
}

Describe 'DeepCode whale and header' {
    It 'renders the 32x24 whale mask as 12 transparent half-block lines' {
        $whale = @(Get-DeepCodeWhaleLines)
        $whale.Count | Should Be 12
        $joined = $whale -join ''
        $joined | Should Match ([regex]::Escape([string][char]27 + '[38;2;77;107;254m'))
        $joined | Should Not Match '48;2'
    }

    It 'puts the banner lines, status and hints beside the whale' {
        $text = (Get-DeepCodeHeaderTextLines) -join "`n"
        $text | Should Match 'D E E P S E E K'
        $text | Should Match 'SYNTHESIZE INTELLIGENCE'
        $text | Should Match 'H A R N E S S   O S'
        $text | Should Match 'AUTHORIZATION · REV 0\.1\.0'
        $text | Should Match '/help'
        $text | Should Match 'need help\?'
        $text | Should Match '/calm'
        $text | Should Match 'particle background mode'
        $text | Should Match '/showcli'
        $text | Should Match '/ask'
        $text | Should Match 'ask deepseek'
        $text | Should Match '/exit'
        $text | Should Match 'Esc'
        $text | Should Not Match '\[ 01/01 \]'
        $text | Should Not Match '/day'
    }
}

Describe 'DeepCode help' {
    It 'lists every current command in English without defensive day-mode wording' {
        $help = (Get-DeepCodeHelpLines) -join "`n"
        $help | Should Match '/calm'
        $help | Should Match '/showcli'
        $help | Should Match '/ask'
        $help | Should Match '/model'
        $help | Should Match '/help'
        $help | Should Match '/exit'
        $help | Should Match 'Esc'
        $help | Should Match 'DEEPSEEK_API_KEY'
        $help | Should Match '/model <1-8>'
        $help | Should Match '/model <flash\|pro> <effort>'
        $help | Should Not Match 'night only: there is no /day mode'
        $help | Should Not Match '\(night only\)'
    }
}

Describe 'DeepCode /model choices' {
    It 'defaults to deepseek-flash with medium effort' {
        $script:DeepCodeAskModel | Should Be 'deepseek-flash'
        $script:DeepCodeAskEffort | Should Be 'medium'
        (Get-DeepCodeAskModelLabel) | Should Be 'flash-1214'
    }

    It 'offers 8 choices: 2 models x 4 efforts' {
        $choices = @(Get-DeepCodeAskChoices)
        $choices.Count | Should Be 8
        $choices[0].model | Should Be 'deepseek-flash'
        $choices[0].effort | Should Be 'low'
        $choices[7].model | Should Be 'deepseek-v4-pro'
        $choices[7].effort | Should Be 'max'
    }

    It 'sets the choice directly with /model <number> and /model <alias> <effort>' {
        $oldModel = $script:DeepCodeAskModel
        $oldEffort = $script:DeepCodeAskEffort
        try {
            /model 5
            $script:DeepCodeAskModel | Should Be 'deepseek-v4-pro'
            $script:DeepCodeAskEffort | Should Be 'low'
            /model flash high
            $script:DeepCodeAskModel | Should Be 'deepseek-flash'
            $script:DeepCodeAskEffort | Should Be 'high'
            /model pro medium
            $script:DeepCodeAskModel | Should Be 'deepseek-v4-pro'
            $script:DeepCodeAskEffort | Should Be 'medium'
        }
        finally {
            $script:DeepCodeAskModel = $oldModel
            $script:DeepCodeAskEffort = $oldEffort
        }
    }
}

Describe 'DeepCode /ask key handling' {
    It 'trims spaces and strips surrounding quotes from the API key' {
        $prev = $env:DEEPSEEK_API_KEY
        try {
            $env:DEEPSEEK_API_KEY = ' "test-key-123" '
            Get-DeepCodeApiKey | Should Be 'test-key-123'
        }
        finally { $env:DEEPSEEK_API_KEY = $prev }
    }

    It 'returns an empty key when the env var is unset' {
        $prev = $env:DEEPSEEK_API_KEY
        try {
            $env:DEEPSEEK_API_KEY = ''
            Get-DeepCodeApiKey | Should Be ''
        }
        finally { $env:DEEPSEEK_API_KEY = $prev }
    }

    It 'reports a missing key without calling the API and keeps history empty' {
        $prev = $env:DEEPSEEK_API_KEY
        $prevHistory = @($script:DeepCodeAskHistory)
        try {
            $env:DEEPSEEK_API_KEY = ''
            $script:DeepCodeAskHistory = @()
            { & '/ask' 'hello' } | Should Not Throw
            @($script:DeepCodeAskHistory).Count | Should Be 0
        }
        finally {
            $env:DEEPSEEK_API_KEY = $prev
            $script:DeepCodeAskHistory = $prevHistory
        }
    }

    It 'clears the conversation with /ask /new' {
        $prevHistory = @($script:DeepCodeAskHistory)
        try {
            $script:DeepCodeAskHistory = @(@{ role = 'user'; content = 'x' })
            & '/ask' '/new'
            @($script:DeepCodeAskHistory).Count | Should Be 0
        }
        finally { $script:DeepCodeAskHistory = $prevHistory }
    }
}

Describe 'DeepCode Esc binding' {
    It 'binds Escape to the welcome-page handler and restores the original handler' {
        if (-not (Get-Module PSReadLine)) {
            Import-Module PSReadLine -ErrorAction SilentlyContinue
        }
        if (-not (Get-Module PSReadLine)) { return }
        $orig = Get-PSReadLineKeyHandler | Where-Object { $_.Key -eq 'Escape' } | Select-Object -First 1
        $script:DeepCodeEscapeBound = $false
        try {
            Register-DeepCodeEscapeKey
            $bound = Get-PSReadLineKeyHandler | Where-Object { $_.Key -eq 'Escape' } | Select-Object -First 1
            $bound.Function | Should Be 'DeepCodeWelcome'
            Unregister-DeepCodeEscapeKey
            $restored = Get-PSReadLineKeyHandler | Where-Object { $_.Key -eq 'Escape' } | Select-Object -First 1
            $restored.Function | Should Be $orig.Function
        }
        finally {
            Unregister-DeepCodeEscapeKey
            if ($orig -and $orig.Function) {
                Set-PSReadLineKeyHandler -Chord Escape -Function $orig.Function
            }
        }
    }
}
