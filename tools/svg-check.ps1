# tools/svg-check.ps1 - render an SVG with headless Edge and sample key pixels.
# Useful when the working model cannot read images: layout is verified by
# pixel sampling instead of eyeballing. Exit 0 = pass.
#   .\tools\svg-check.ps1                     # checks assets/readme/hero.svg
#   .\tools\svg-check.ps1 -SvgPath <file>     # any SVG
param(
    [string]$SvgPath = (Join-Path $PSScriptRoot '..\assets\readme\hero.svg')
)

$ErrorActionPreference = 'Stop'
$full = [System.IO.Path]::GetFullPath($SvgPath)
if (-not (Test-Path -LiteralPath $full)) { Write-Host "SVG-CHECK: missing $full"; exit 1 }

$edgeCandidates = @(
    'C:\Program Files (x86)\Microsoft\EdgeCore',
    'C:\Program Files (x86)\Microsoft\Edge\Application',
    'C:\Program Files\Microsoft\Edge\Application'
) | ForEach-Object { Get-ChildItem $_ -Recurse -Filter msedge.exe -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName }
$edge = $edgeCandidates | Where-Object { $_ } | Select-Object -First 1
if (-not $edge) { Write-Host 'SVG-CHECK: msedge.exe not found'; exit 1 }

$png = Join-Path $env:TEMP ('svg-check-' + [guid]::NewGuid() + '.png')
$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'   # Edge writes noisy stderr; do not treat it as terminating
& $edge --headless --disable-gpu --screenshot="$png" --window-size=1200,420 "file:///$($full -replace '\\','/')" 2>$null | Out-Null
$ErrorActionPreference = $prevEap
Start-Sleep -Milliseconds 2
if (-not (Test-Path -LiteralPath $png)) { Write-Host 'SVG-CHECK: render failed'; exit 1 }

Add-Type -AssemblyName System.Drawing
$bmp = [System.Drawing.Bitmap]::FromFile($png)
$fail = $false

# canvas: 1200x420, night background #0B0B0C
if ($bmp.Width -ne 1200 -or $bmp.Height -ne 420) {
    Write-Host "SVG-CHECK: unexpected size $($bmp.Width)x$($bmp.Height)"
    $fail = $true
}

# ink presence: text bands must contain non-background pixels
function Count-Ink($x0, $x1, $y0, $y1) {
    $n = 0
    for ($x = $x0; $x -le $x1; $x += 3) {
        for ($y = $y0; $y -le $y1; $y += 3) {
            $c = $bmp.GetPixel($x, $y)
            if (-not ($c.R -eq 11 -and $c.G -eq 11 -and $c.B -eq 12)) { $n++ }
        }
    }
    return $n
}
$checks = @(
    @('title band', 84, 140), @('subtitle band', 100, 136), @('zh value band', 190, 225),
    @('capsules band', 336, 384), @('terminal banner', 80, 150), @('footer band', 390, 400)
)
foreach ($c in $checks) {
    $x0 = if ($c[0] -eq 'terminal banner') { 740 } else { 56 }
    $x1 = if ($c[0] -eq 'terminal banner') { 1100 } else { 640 }
    $ink = Count-Ink $x0 $x1 $c[1] $c[2]
    if ($ink -lt 20) { Write-Host "SVG-CHECK: no ink in $($c[0])"; $fail = $true }
}

# key colors: night canvas corner + terminal card + orange dot
$p1 = $bmp.GetPixel(20, 20)
if (-not ($p1.R -eq 11 -and $p1.G -eq 11 -and $p1.B -eq 12)) { Write-Host "SVG-CHECK: canvas not night"; $fail = $true }
$p2 = $bmp.GetPixel(740, 80)
if ($p2.R -lt 200 -or $p2.G -lt 200 -or $p2.B -lt 200) { Write-Host "SVG-CHECK: terminal card not warm-white"; $fail = $true }
$p3 = $bmp.GetPixel(752, 58)
if (-not ($p3.R -gt 200 -and $p3.G -gt 80 -and $p3.G -lt 160 -and $p3.B -lt 60)) { Write-Host "SVG-CHECK: orange dot missing"; $fail = $true }

# Negative-space probes: ink must NOT appear where it should not.
# 1. Gutter between the title block and the terminal card (night background,
#    white/colored glyphs differ strongly): title/subtitle must end before x~640.
function Count-NonBg($x0, $x1, $y0, $y1) {
    $n = 0
    for ($x = $x0; $x -le $x1; $x += 2) {
        for ($y = $y0; $y -le $y1; $y += 2) {
            $c = $bmp.GetPixel($x, $y)
            if ([Math]::Abs($c.R - 11) -gt 8 -or [Math]::Abs($c.G - 11) -gt 8 -or [Math]::Abs($c.B - 12) -gt 8) { $n++ }
        }
    }
    return $n
}
$gutter = Count-NonBg 640 716 80 160
if ($gutter -gt 3) { Write-Host "SVG-CHECK: title ink leaked into the card gutter ($gutter px)"; $fail = $true }

# 2. Card inner right gutter (warm-white background): card text is ink, the
#    card stroke is white-mixed, so dark pixels are the overflow sentinel.
function Count-Dark($x0, $x1, $y0, $y1) {
    $n = 0
    for ($x = $x0; $x -le $x1; $x++) {
        for ($y = $y0; $y -le $y1; $y += 2) {
            $c = $bmp.GetPixel($x, $y)
            if ($c.R -lt 100 -and $c.G -lt 100 -and $c.B -lt 100) { $n++ }
        }
    }
    return $n
}
$innerGutter = Count-Dark 1146 1158 84 380
if ($innerGutter -gt 6) { Write-Host "SVG-CHECK: card text overflows the inner gutter ($innerGutter px)"; $fail = $true }

# 3. Moved card content probe: the CLI INDEX block inside the terminal card
#    (repositioned when the DEEPCODE group replaced DSU Theme) must keep ink.
$indexInk = Count-Dark 750 1110 230 358
if ($indexInk -lt 10) { Write-Host "SVG-CHECK: terminal CLI index band lost its ink ($indexInk px)"; $fail = $true }

$bmp.Dispose()
Remove-Item -LiteralPath $png -Force -ErrorAction SilentlyContinue

if ($fail) { Write-Host "SVG-CHECK: FAIL ($full)"; exit 1 }
Write-Host "SVG-CHECK: PASS ($([System.IO.Path]::GetFileName($full)))"
exit 0
