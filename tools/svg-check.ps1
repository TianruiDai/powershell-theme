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

function Count-NotColor($x0, $x1, $y0, $y1, $bgR, $bgG, $bgB, $tol) {
    $n = 0
    for ($x = $x0; $x -le $x1; $x += 2) {
        for ($y = $y0; $y -le $y1; $y += 2) {
            $c = $bmp.GetPixel($x, $y)
            if ([Math]::Abs($c.R - $bgR) -gt $tol -or [Math]::Abs($c.G - $bgG) -gt $tol -or [Math]::Abs($c.B - $bgB) -gt $tol) { $n++ }
        }
    }
    return $n
}

# key colors: night canvas corner, warm-dark terminal card, orange dot
$p1 = $bmp.GetPixel(20, 20)
if (-not ($p1.R -eq 11 -and $p1.G -eq 11 -and $p1.B -eq 12)) { Write-Host "SVG-CHECK: canvas not night"; $fail = $true }
$p2 = $bmp.GetPixel(1100, 250)
if (-not ($p2.R -eq 38 -and $p2.G -eq 38 -and $p2.B -eq 36)) { Write-Host "SVG-CHECK: terminal card not warm dark"; $fail = $true }
$p3 = $bmp.GetPixel(684, 54)
if (-not ($p3.R -gt 200 -and $p3.G -gt 80 -and $p3.G -lt 160 -and $p3.B -lt 60)) { Write-Host "SVG-CHECK: orange dot missing"; $fail = $true }

# whale ink: the official blue (#4D6BFE) pixel whale must be present in the card
$blue = 0
for ($x = 684; $x -le 844; $x += 2) {
    for ($y = 96; $y -le 216; $y += 2) {
        $c = $bmp.GetPixel($x, $y)
        if ($c.B -gt 200 -and $c.R -lt 120 -and $c.G -lt 170) { $blue++ }
    }
}
if ($blue -lt 100) { Write-Host "SVG-CHECK: whale blue ink missing ($blue px)"; $fail = $true }

# ink presence: left title block bands and card content must contain non-background pixels
$checks = @(
    @('title band', 56, 600, 50, 170, 50),
    @('subtitle band', 56, 600, 185, 240, 30),
    @('capsules band', 56, 600, 262, 318, 30),
    @('footer band', 56, 600, 384, 404, 10)
)
foreach ($c in $checks) {
    $ink = Count-NotColor $c[1] $c[2] $c[3] $c[4] 11 11 12 10
    if ($ink -lt $c[5]) { Write-Host "SVG-CHECK: no ink in $($c[0]) ($ink px)"; $fail = $true }
}
$cardText = Count-NotColor 860 1110 100 200 38 38 36 30
if ($cardText -lt 30) { Write-Host "SVG-CHECK: no ink in card welcome text ($cardText px)"; $fail = $true }
$cardLower = Count-NotColor 680 1110 240 382 38 38 36 30
if ($cardLower -lt 30) { Write-Host "SVG-CHECK: no ink in card prompt/index ($cardLower px)"; $fail = $true }

# Negative-space probes: ink must NOT appear where it should not.
# 1. Gutter between the title block and the terminal card.
$gutter = Count-NotColor 600 652 40 320 11 11 12 10
if ($gutter -gt 3) { Write-Host "SVG-CHECK: title ink leaked into the card gutter ($gutter px)"; $fail = $true }

# 2. Card inner right gutter (warm-dark background): content must end before x~1112.
$innerGutter = Count-NotColor 1112 1138 84 380 38 38 36 20
if ($innerGutter -gt 6) { Write-Host "SVG-CHECK: card text overflows the inner gutter ($innerGutter px)"; $fail = $true }

$bmp.Dispose()
Remove-Item -LiteralPath $png -Force -ErrorAction SilentlyContinue

if ($fail) { Write-Host "SVG-CHECK: FAIL ($full)"; exit 1 }
Write-Host "SVG-CHECK: PASS ($([System.IO.Path]::GetFileName($full)))"
exit 0
