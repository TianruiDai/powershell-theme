# tools/check.ps1 - one-command check chain for this repo.
# 1. Restores the UTF-8 BOM on every .ps1/.psd1 (PS 5.1 reads BOM-less files as GBK).
# 2. Syntax-checks every .ps1 with the PowerShell parser.
# 3. Runs all Pester suites and prints a one-line summary.
# Exit code: 0 = all green.

$ErrorActionPreference = 'Stop'
Set-ExecutionPolicy -Scope Process Bypass -Force

# The suites use Pester 3 syntax (Should Be). Pin it when present so a newer
# Pester elsewhere on the machine cannot silently take over.
try { Import-Module Pester -RequiredVersion 3.4.0 -Force -ErrorAction Stop } catch { }

$repoRoot = Split-Path $PSScriptRoot -Parent
Push-Location $repoRoot
try {
    $bom = New-Object System.Text.UTF8Encoding($true)
    $files = @(Get-ChildItem -Recurse -File -Include *.ps1, *.psd1 |
        Where-Object { $_.FullName -notmatch '\\(\.git|prototype)\\' } |
        ForEach-Object { $_.FullName })

    $bomFixed = 0
    $syntaxErrors = 0
    foreach ($f in $files) {
        $bytes = [System.IO.File]::ReadAllBytes($f)
        $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
        if (-not $hasBom) {
            $text = [System.IO.File]::ReadAllText($f)
            [System.IO.File]::WriteAllText($f, $text, $bom)
            $bomFixed++
            Write-Host "BOM restored: $($f.Substring($repoRoot.Length + 1))"
        }
        $tokens = $null; $errors = $null
        [System.Management.Automation.Language.Parser]::ParseFile($f, [ref]$tokens, [ref]$errors) | Out-Null
        foreach ($e in $errors) {
            $syntaxErrors++
            Write-Host "SYNTAX ERROR in $($f.Substring($repoRoot.Length + 1)) L$($e.Extent.StartLineNumber): $($e.Message)"
        }
    }
    Write-Host "BOM: fixed $bomFixed file(s), $($files.Count) checked"

    # Secret-literal guard (sk-... keys, literal DEEPSEEK_API_KEY assignments)
    $secretOk = $true
    & (Join-Path $PSScriptRoot 'secret-scan.ps1') | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -ne 0) { $secretOk = $false }

    $theme = Invoke-Pester -Path .\tests\dsu-theme.Tests.ps1 -PassThru
    $cli = Invoke-Pester -Path .\tests\showcli.Tests.ps1 -PassThru
    $particles = Invoke-Pester -Path .\tests\particles.Tests.ps1 -PassThru
    $deepcode = Invoke-Pester -Path .\tests\deepcode.Tests.ps1 -PassThru
    $install = Invoke-Pester -Path .\tests\install-helpers.Tests.ps1 -PassThru
    $secret = Invoke-Pester -Path .\tests\secret-scan.Tests.ps1 -PassThru

    $themeOk = ($theme.FailedCount -eq 0)
    $cliOk = ($cli.FailedCount -eq 0)
    $particlesOk = ($particles.FailedCount -eq 0)
    $deepcodeOk = ($deepcode.FailedCount -eq 0)
    $installOk = ($install.FailedCount -eq 0)
    $secretTestOk = ($secret.FailedCount -eq 0)
    Write-Host ("CHECK: theme {0}/{1}  showcli {2}/{3}  particles {4}/{5}  deepcode {6}/{7}  install {8}/{9}  secret-scan {10}/{11}  syntax-errors {12}  bom-fixed {13}" -f `
        $theme.PassedCount, ($theme.PassedCount + $theme.FailedCount), `
        $cli.PassedCount, ($cli.PassedCount + $cli.FailedCount), `
        $particles.PassedCount, ($particles.PassedCount + $particles.FailedCount), `
        $deepcode.PassedCount, ($deepcode.PassedCount + $deepcode.FailedCount), `
        $install.PassedCount, ($install.PassedCount + $install.FailedCount), `
        $secret.PassedCount, ($secret.PassedCount + $secret.FailedCount), `
        $syntaxErrors, $bomFixed)

    # SVG asset render check (headless Edge + pixel sampling)
    $svgOk = $true
    $hero = Join-Path $repoRoot 'assets\readme\hero.svg'
    if (Test-Path -LiteralPath $hero) {
        & (Join-Path $PSScriptRoot 'svg-check.ps1') -SvgPath $hero | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -ne 0) { $svgOk = $false }
    }

    if ($themeOk -and $cliOk -and $particlesOk -and $deepcodeOk -and $installOk -and $secretTestOk -and $secretOk -and $svgOk -and $syntaxErrors -eq 0) {
        Write-Host 'CHECK: GREEN'
        exit 0
    }
    Write-Host 'CHECK: RED'
    exit 1
}
finally {
    Pop-Location
}
