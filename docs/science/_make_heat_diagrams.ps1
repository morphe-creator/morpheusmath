Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 14
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16

$nCond = U 0xC804,0xB3C4
$nConv = U 0xB300,0xB958
$nRad = U 0xBCF5,0xC0AC
$nHandle = U 0xC190,0xC7A1,0xC774
$nSoup = U 0xAD6D
$nSun = U 0xD587,0xBCBD
$nTitle3 = (U 0xC5F4) + (U 0xC774) + ' ' + (U 0xC62E,0xAE30,0xB294) + ' ' + (U 0xC138) + ' ' + (U 0xAE38)
$nBi = U 0xBC14,0xC774,0xBA54,0xD0C8
$nMore = (U 0xC798) + ' ' + (U 0xB298,0xC5B4,0xB0A8)
$nLess = (U 0xB35C) + ' ' + (U 0xB298,0xC5B4,0xB0A8)
$nCold = U 0xCC28,0xAC00,0xC6B4
$nHot = U 0xB354,0xC6B4
$nBend = (U 0xB354,0xC6B0,0xBA74) + ' ' + (U 0xB35C) + ' ' + (U 0xB298,0xC5B4,0xB098,0xB294) + ' ' + (U 0xCABD,0xC73C,0xB85C) + ' ' + (U 0xD718,0xB2E4)
$nPart = (U 0xC628,0xB3C4) + (U 0xC640) + ' ' + (U 0xC785,0xC790) + ' ' + (U 0xC0AC,0xC774)
$nClose = (U 0xC0AC,0xC774) + ' ' + (U 0xAC00,0xAE5D,0xB2E4)
$nFar = (U 0xC0AC,0xC774) + ' ' + (U 0xBA40,0xC5B4,0xC9C4,0xB2E4)

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$muted = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 80, 80))

function New-Canvas {
  $bmp = New-Object System.Drawing.Bitmap $script:w, $script:h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'ClearTypeGridFit'
  $g.Clear([System.Drawing.Color]::FromArgb(252, 252, 248))
  return @{ Bmp = $bmp; G = $g }
}

function Draw-Num($g, [int]$x, [int]$y, [string]$n, $fill) {
  $g.FillEllipse([System.Drawing.Brushes]::White, $x - 16, $y - 16, 32, 32)
  $g.DrawEllipse((New-Object System.Drawing.Pen $fill.Color, 2.5), $x - 16, $y - 16, 32, 32)
  $g.DrawString($n, $script:fontNum, $fill, $x - 8, $y - 12)
}

function Draw-Pot($g, [bool]$named) {
  $pot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(160, 160, 165))
  $edge = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(80, 80, 85), 3)
  $soup = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(220, 140, 70))
  $wood = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(160, 110, 60))
  $flame = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(230, 90, 40))
  $sun = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 200, 60))
  $blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
  $green = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 130, 50))
  $orange = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 90, 30))

  $g.FillEllipse($flame, 430, 560, 40, 70)
  $g.FillEllipse($flame, 490, 540, 50, 90)
  $g.FillEllipse($flame, 555, 560, 40, 70)
  $g.FillRectangle($pot, 360, 280, 300, 260)
  $g.DrawRectangle($edge, 360, 280, 300, 260)
  $g.FillRectangle($soup, 380, 300, 260, 160)
  $g.FillRectangle($wood, 660, 360, 180, 36)
  $g.DrawRectangle($edge, 660, 360, 180, 36)
  $g.FillEllipse($sun, 980, 80, 90, 90)
  $ray = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(230, 170, 40), 3)
  $g.DrawLine($ray, 1070, 170, 1180, 280)
  $g.DrawLine($ray, 1070, 140, 1220, 200)
  $g.DrawLine($ray, 1040, 170, 1100, 320)

  $g.DrawArc((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 80, 30), 3)), 430, 320, 50, 90, 200, 140)
  $g.DrawArc((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 80, 30), 3)), 520, 320, 50, 90, 200, 140)

  if ($named) {
    $g.DrawString($nCond + '  (' + $nHandle + ')', $script:font, $script:ink, 860, 350)
    $g.DrawString($nConv + '  (' + $nSoup + ')', $script:font, $script:ink, 200, 340)
    $g.DrawString($nRad + '  (' + $nSun + ')', $script:font, $script:ink, 1120, 90)
  } else {
    Draw-Num $g 750 378 '1' $blue
    Draw-Num $g 510 360 '2' $orange
    Draw-Num $g 1025 125 '3' $green
  }
}

# labeled three paths
$c = New-Canvas
$c.G.DrawString($nTitle3, $fontT, $ink, 520, 18)
Draw-Pot $c.G $true
$path = Join-Path $outDir 'heat_three_paths.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

$c = New-Canvas
$c.G.DrawString($nTitle3, $fontT, $ink, 520, 18)
Draw-Pot $c.G $false
$path = Join-Path $outDir 'heat_three_paths_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# bimetal
$c = New-Canvas
$c.G.DrawString($nBi, $fontT, $ink, 620, 18)
$yellow = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(230, 180, 70))
$gray = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(150, 150, 155))
$c.G.DrawString($nCold, $fontT, $ink, 250, 80)
$c.G.FillRectangle($yellow, 140, 280, 420, 50)
$c.G.FillRectangle($gray, 140, 330, 420, 50)
$c.G.DrawString($nMore, $fontSm, $ink, 160, 290)
$c.G.DrawString($nLess, $fontSm, $ink, 160, 340)

$c.G.DrawString($nHot, $fontT, $ink, 980, 80)
# curved strips approximated by three rectangles rotated conceptually - draw thick arcs
$penY = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(230, 180, 70), 36)
$penG = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(150, 150, 155), 36)
$c.G.DrawArc($penY, 820, 220, 480, 420, 200, 140)
$c.G.DrawArc($penG, 820, 255, 480, 420, 200, 140)
$c.G.DrawString($nMore, $fontSm, $ink, 1180, 280)
$c.G.DrawString($nLess, $fontSm, $ink, 1120, 430)
$c.G.DrawString($nBend, $font, $muted, 420, 680)
$path = Join-Path $outDir 'heat_bimetal.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# particles
$c = New-Canvas
$c.G.DrawString($nPart, $fontT, $ink, 520, 18)
$dot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 110, 170))
function CT($g, $t, $f, $b, $x, $y, $bw) {
  $sz = $g.MeasureString($t, $f)
  $g.DrawString($t, $f, $b, ($x + ($bw - $sz.Width) / 2), $y)
}
CT $c.G $nCold $fontT $ink 80 90 560
CT $c.G $nHot $fontT $ink 760 90 560
$c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 200, 196), 2)), 700, 80, 700, 700)
foreach ($p in @(
  @(180, 220), @(280, 220), @(380, 220), @(480, 220),
  @(180, 320), @(280, 320), @(380, 320), @(480, 320),
  @(180, 420), @(280, 420), @(380, 420), @(480, 420),
  @(230, 270), @(330, 270), @(430, 270),
  @(230, 370), @(330, 370), @(430, 370)
)) {
  $c.G.FillEllipse($dot, $p[0], $p[1], 28, 28)
}
$hot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 70, 50))
foreach ($p in @(
  @(820, 200), @(980, 180), @(1140, 210), @(1260, 190),
  @(860, 340), @(1020, 360), @(1180, 330), @(1280, 350),
  @(840, 500), @(1000, 480), @(1160, 520), @(1270, 490)
)) {
  $c.G.FillEllipse($hot, $p[0], $p[1], 28, 28)
}
CT $c.G $nClose $font $muted 80 600 560
CT $c.G $nFar $font $muted 760 600 560
$path = Join-Path $outDir 'heat_particles.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"
