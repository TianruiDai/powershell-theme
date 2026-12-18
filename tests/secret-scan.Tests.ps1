# Secret-literal guard tests - fixtures live in the temp dir, never in the repo.
$scan = Join-Path $PSScriptRoot '..\tools\secret-scan.ps1'

function New-ScanFixture {
    param([string]$Content)
    $path = Join-Path $env:TEMP ('secret-scan-' + [guid]::NewGuid() + '.txt')
    Set-Content -LiteralPath $path -Value $Content -Encoding UTF8
    return $path
}

Describe 'secret-scan' {
    It 'passes a clean file that only references the env var' {
        $f = New-ScanFixture 'DEEPSEEK_API_KEY = $env:DEEPSEEK_API_KEY'
        try {
            & $scan -Paths @($f) | Out-Null
            $LASTEXITCODE | Should Be 0
        }
        finally { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
    }

    It 'passes the docs placeholder sk-...' {
        $f = New-ScanFixture "`$env:DEEPSEEK_API_KEY = 'sk-...'"
        try {
            & $scan -Paths @($f) | Out-Null
            $LASTEXITCODE | Should Be 0
        }
        finally { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
    }

    It 'flags a real-looking sk key' {
        $fake = 'sk-' + ('A' * 24)
        $f = New-ScanFixture ('apiKey = "' + $fake + '"')
        try {
            & $scan -Paths @($f) | Out-Null
            $LASTEXITCODE | Should Be 1
        }
        finally { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
    }

    It 'flags a literal DEEPSEEK_API_KEY assignment' {
        $fake = 'DEEPSEEK_API_KEY = "' + ('B' * 20) + '"'
        $f = New-ScanFixture $fake
        try {
            & $scan -Paths @($f) | Out-Null
            $LASTEXITCODE | Should Be 1
        }
        finally { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
    }
}
