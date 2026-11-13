Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) {
  -join ($codes | ForEach-Object { [char]$_ })
}

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1100, 700
$L, $B, $T, $R = 108, 82, 62, 40
$pw = $w - $L - $R
$ph = $h - $T - $B
$xMax = 4.0
$yMax = 4.0

function X([double]$v) { return [single]($script:L + ($v / $script:xMax) * $script:pw) }
function Y([double]$v) { return [single]($script:T + (1.0 - $v / $script:yMax) * $script:ph) }

function New-Base([string]$title, [string]$xLabel, [string]$yLabel) {
  $bmp = New-Object System.Drawing.Bitmap $script:w, $script:h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'ClearTypeGridFit'
  $g.Clear([System.Drawing.Color]::FromArgb(252, 252, 250))
  $penGrid = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(228, 228, 224), 1)
  $penAxis = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(70, 70, 70), 2)
  $font = New-Object System.Drawing.Font 'Malgun Gothic', 15
  $fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 13
  $fontT = New-Object System.Drawing.Font 'Malgun Gothic', 16
  $brush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(55, 55, 55))
  $blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(25, 90, 170))
  $g.DrawString($title, $fontT, $blue, 108, 14)
  for ($i = 0; $i -le 4; $i++) {
    $x = X ([double]$i)
    $g.DrawLine($penGrid, $x, $script:T, $x, $script:T + $script:ph)
    if ($i -gt 0) { $g.DrawString("$i", $fontSm, $blue, $x - 8, $script:T + $script:ph + 8) }
  }
  for ($j = 0; $j -le 4; $j++) {
    $y = Y ([double]$j)
    $g.DrawLine($penGrid, $script:L, $y, $script:L + $script:pw, $y)
    if ($j -gt 0) { $g.DrawString("$j", $fontSm, $blue, 62, $y - 11) }
  }
  $g.DrawLine($penAxis, $script:L, $script:T + $script:ph, $script:L + $script:pw, $script:T + $script:ph)
  $g.DrawLine($penAxis, $script:L, $script:T, $script:L, $script:T + $script:ph)
  $g.DrawString($xLabel, $font, $brush, $script:L + $script:pw / 2 - 90, $script:h - 44)
  $g.DrawString($yLabel, $font, $brush, 8, 16)
  $hint = New-Object System.Drawing.Font 'Malgun Gothic', 12
  $hintBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(95, 95, 95))
  $how = (U 0xC77D,0xB294,0xBC95) + '  1. ' + (U 0xAC00,0xB85C) + '  2. ' + (U 0xC62C,0xB77C,0xAC04,0xB2E4) + '  3. ' + (U 0xC138,0xB85C)
  $g.DrawString($how, $hint, $hintBrush, 108, $script:h - 26)
  return @{ Bmp = $bmp; G = $g; Font = $font }
}

function Add-Mark($g, $font, [double]$xv, [double]$yv, [string]$name) {
  $x = X $xv
  $y = Y $yv
  $dash = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(190, 95, 45), 2)
  $dash.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
  $g.DrawLine($dash, $x, $script:T + $script:ph, $x, $y)
  $g.DrawLine($dash, $script:L, $y, $x, $y)
  $dot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 80, 40))
  $g.FillEllipse($dot, $x - 7, $y - 7, 14, 14)
  $g.DrawString($name, $font, $dot, $x + 9, $y - 24)
}

$boyleTitle = (U 0xC628,0xB3C4,0xAC00,0x20,0xC77C,0xC815) + '  |  ' + (U 0xBCF4,0xC77C)
$boyleX = (U 0xBD80,0xD53C) + '  x'
$boyleY = (U 0xC555,0xB825) + '  y'
$b = New-Base $boyleTitle $boyleX $boyleY
$penB = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(30, 110, 190), 4)
$pts = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
for ($v = 1.0; $v -le 4.001; $v += 0.04) {
  $p = 4.0 / $v
  [void]$pts.Add((New-Object System.Drawing.PointF (X $v), (Y $p)))
}
$b.G.DrawLines($penB, $pts.ToArray())
Add-Mark $b.G $b.Font 1 4 'A'
Add-Mark $b.G $b.Font 2 2 'B'
$pathB = Join-Path $outDir 'boyle_pv.png'
$b.Bmp.Save($pathB, [System.Drawing.Imaging.ImageFormat]::Png)
$b.G.Dispose(); $b.Bmp.Dispose()

$chTitle = (U 0xC555,0xB825,0xC774,0x20,0xC77C,0xC815) + '  |  ' + (U 0xC0E4,0xB97C)
$chX = (U 0xC628,0xB3C4) + '  x'
$chY = (U 0xBD80,0xD53C) + '  y'
$c = New-Base $chTitle $chX $chY
$penC = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(30, 140, 90), 4)
$c.G.DrawLine($penC, (X 1), (Y 1), (X 4), (Y 4))
Add-Mark $c.G $c.Font 1 1 'C'
Add-Mark $c.G $c.Font 3 3 'D'
$pathC = Join-Path $outDir 'charles_vt.png'
$c.Bmp.Save($pathC, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()

Write-Output "wrote $pathB"
Write-Output "wrote $pathC"
