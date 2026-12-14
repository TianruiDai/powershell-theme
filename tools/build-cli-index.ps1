# Build the CLI index data file.
# Two stages:
#   -Scan               : export Name + raw help text from this machine's
#                         Get-Command into <RawDir>/*.json (stage 1)
#   (default, no -Scan) : merge translated *.zh.json files and the theme
#                         commands into data/cli-index.psd1 (stage 2)
# Typical flow: -Scan -> translate the *.json into *.zh.json -> build.
param(
    [switch]$Scan,
    [string]$RawDir = (Join-Path $env:TEMP 'dsu-cli-raw'),
    [string]$OutPath = (Join-Path $PSScriptRoot '..\data\cli-index.psd1')
)

$ErrorActionPreference = 'Stop'

$modules = @(
    'Microsoft.PowerShell.Utility'
    'Microsoft.PowerShell.Management'
    'Microsoft.PowerShell.Core'
)

if ($Scan) {
    New-Item -ItemType Directory -Force -Path $RawDir | Out-Null
    $total = 0
    foreach ($m in $modules) {
        $out = Get-Command -Module $m -CommandType Cmdlet | Sort-Object Name | ForEach-Object {
            $syn = ($_ | Get-Help -ErrorAction SilentlyContinue).Synopsis
            if ($syn) { $syn = ($syn -join ' ') } else { $syn = '' }
            [pscustomobject]@{ Name = $_.Name; Synopsis = $syn }
        }
        $total += @($out).Count
        $out | ConvertTo-Json -Depth 3 | Set-Content -LiteralPath (Join-Path $RawDir ($m + '.json')) -Encoding UTF8
        Write-Host ("$m : " + @($out).Count)
    }
    Write-Host "TOTAL: $total exported to $RawDir"
    Write-Host 'Next: translate each *.json into the matching *.zh.json, then run without -Scan.'
    return
}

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
        if ($desc.Length -gt 20) { throw "Desc too long ($($desc.Length) chars) for $($it.Name): $desc" }
        [void]$sb.AppendLine("        @{ Cmd = '$($it.Name)'; Desc = '$desc' }")
        $count++
    }
    [void]$sb.AppendLine('    )')
}
[void]$sb.AppendLine("    'DSU Theme' = @(")
[void]$sb.AppendLine("        @{ Cmd = '/day'; Desc = '切换到白天（暖白）主题' }")
[void]$sb.AppendLine("        @{ Cmd = '/night'; Desc = '切换到黑夜（深色）主题' }")
[void]$sb.AppendLine("        @{ Cmd = '/showcli'; Desc = '展示命令行索引树' }")
[void]$sb.AppendLine('    )')
[void]$sb.AppendLine('}')

New-Item -ItemType Directory -Force -Path (Split-Path $OutPath) | Out-Null
[System.IO.File]::WriteAllText($OutPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($true)))
Write-Host "Wrote $OutPath with $count cmdlets + 3 theme commands."
