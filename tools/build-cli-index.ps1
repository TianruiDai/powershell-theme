# Build the CLI index data file from translated descriptions.
# Reads the three *.zh.json translation outputs and the theme commands,
# writes data/cli-index.psd1 (UTF-8 with BOM, PowerShell data format).
param(
    [string]$RawDir = (Join-Path $env:TEMP 'dsu-cli-raw'),
    [string]$OutPath = (Join-Path $PSScriptRoot '..\data\cli-index.psd1')
)

$ErrorActionPreference = 'Stop'

$groups = [ordered]@{
    'Microsoft.PowerShell.Utility' = 'Microsoft.PowerShell.Utility.zh.json'
    'Microsoft.PowerShell.Management' = 'Microsoft.PowerShell.Management.zh.json'
    'Microsoft.PowerShell.Core' = 'Microsoft.PowerShell.Core.zh.json'
}

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('@{')
$count = 0
foreach ($g in $groups.Keys) {
    $file = Join-Path $RawDir $groups[$g]
    if (-not (Test-Path -LiteralPath $file)) { throw "Translation missing: $file" }
    $items = @([System.IO.File]::ReadAllText($file) | ConvertFrom-Json | ForEach-Object { $_ })
    if ($items.Count -eq 0) { throw "Empty translation: $file" }
    [void]$sb.AppendLine("    '$g' = @(")
    foreach ($it in $items) {
        $desc = ([string]$it.Desc) -replace "'", "''"
        if (-not $desc) { throw "Empty Desc for $($it.Name) in $g" }
        [void]$sb.AppendLine("        @{ Cmd = '$($it.Name)'; Desc = '$desc' }")
        $count++
    }
    [void]$sb.AppendLine('    )')
}
[void]$sb.AppendLine("    'DSU 主题' = @(")
[void]$sb.AppendLine("        @{ Cmd = '/day'; Desc = '切换到白天（暖白）主题' }")
[void]$sb.AppendLine("        @{ Cmd = '/night'; Desc = '切换到黑夜（深色）主题' }")
[void]$sb.AppendLine("        @{ Cmd = '/showcli'; Desc = '展示命令行索引树' }")
[void]$sb.AppendLine('    )')
[void]$sb.AppendLine('}')

New-Item -ItemType Directory -Force -Path (Split-Path $OutPath) | Out-Null
[System.IO.File]::WriteAllText($OutPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($true)))
Write-Host "Wrote $OutPath with $count cmdlets + 3 theme commands."
