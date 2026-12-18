# tools/pre-commit.ps1 - deterministic commit gates, run by hooks/pre-commit.
# 1. Every staged .ps1/.psd1 must carry a UTF-8 BOM.
# 2. On main, staged files must not live under prototype/.
# 3. Staged text files must not contain key-like secrets.
# Exit 0 = allow commit, 1 = block.

$ErrorActionPreference = 'Stop'
Set-ExecutionPolicy -Scope Process Bypass -Force

$repoRoot = Split-Path $PSScriptRoot -Parent
Push-Location $repoRoot
try {
    $failed = $false

    $branch = git rev-parse --abbrev-ref HEAD
    $staged = @(git diff --cached --name-only --diff-filter=ACM)

    foreach ($f in $staged) {
        if ($f -notmatch '\.(ps1|psd1)$') { continue }
        $full = Join-Path $repoRoot $f
        if (-not (Test-Path -LiteralPath $full)) { continue }  # deleted in this commit
        $bytes = [System.IO.File]::ReadAllBytes($full)
        $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
        if (-not $hasBom) {
            Write-Host "PRE-COMMIT: $f is missing the UTF-8 BOM. Run tools/check.ps1."
            $failed = $true
        }
    }

    if ($branch -eq 'main') {
        $proto = @($staged | Where-Object { $_ -like 'prototype/*' })
        if ($proto.Count -gt 0) {
            Write-Host "PRE-COMMIT: prototypes do not belong on main: $($proto -join ', ')"
            Write-Host 'PRE-COMMIT: commit them on the prototype/showcli branch instead.'
            $failed = $true
        }
    }

    & (Join-Path $PSScriptRoot 'secret-scan.ps1') -Staged
    if ($LASTEXITCODE -ne 0) { $failed = $true }

    if ($failed) { exit 1 }
    Write-Host 'PRE-COMMIT: OK'
    exit 0
}
finally {
    Pop-Location
}
