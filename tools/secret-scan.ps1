# tools/secret-scan.ps1 - deterministic secret-literal guard.
# Scans text files for real-looking API keys (sk- + long token) and literal
# DEEPSEEK_API_KEY assignments. Exit 0 = clean, 1 = findings.
#   .\tools\secret-scan.ps1              # repo text files (.git / prototype skipped)
#   .\tools\secret-scan.ps1 -Staged      # staged files only (pre-commit)
#   .\tools\secret-scan.ps1 -Paths a,b   # explicit files (tests)
param(
    [switch]$Staged,
    [string[]]$Paths = @()
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
Push-Location $repoRoot
try {
    if ($Paths.Count -gt 0) {
        $files = @($Paths)
    }
    elseif ($Staged) {
        $files = @(git diff --cached --name-only --diff-filter=ACM)
    }
    else {
        $files = @(Get-ChildItem -Recurse -File -Include *.ps1, *.psd1, *.md, *.txt, *.json, *.yml, *.yaml, *.py, *.svg, *.sh |
            Where-Object { $_.FullName -notmatch '\\(\.git|prototype)\\' } |
            ForEach-Object { $_.FullName.Substring($repoRoot.Length + 1) })
    }

    $patterns = @(
        'sk-[A-Za-z0-9]{16,}',
        'DEEPSEEK_API_KEY\s*=\s*["''][A-Za-z0-9_\-]{16,}["'']'
    )
    $binary = '\.(gif|png|jpe?g|webp|zip|exe|dll|so|dylib|pyc)$'
    $failed = $false

    foreach ($f in $files) {
        if ($f -match $binary) { continue }
        $full = if ([System.IO.Path]::IsPathRooted($f)) { $f } else { Join-Path $repoRoot $f }
        if (-not (Test-Path -LiteralPath $full)) { continue }
        $text = [System.IO.File]::ReadAllText($full)
        foreach ($pat in $patterns) {
            if ([regex]::IsMatch($text, $pat)) {
                Write-Host "SECRET-SCAN: possible secret in $f (pattern $pat)"
                $failed = $true
            }
        }
    }

    if ($failed) { exit 1 }
    Write-Host 'SECRET-SCAN: OK'
    exit 0
}
finally {
    Pop-Location
}
