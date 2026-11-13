Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 13
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontAx = New-Object System.Drawing.Font 'Malgun Gothic', 14

$nSolid = U 0xACE0,0xCCB4
$nLiq = U 0xC561,0xCCB4
$nGas = U 0xAE30,0xCCB4
$nFix = (U 0xC790,0xB9AC) + ' ' + (U 0xACE0,0xC815)
$nFlow = U 0xD758,0xB978,0xB2E4
$nFar = (U 0xC0AC,0xC774) + ' ' + (U 0xBA40,0xB2E4)
$nTitleP = (U 0xC138) + ' ' + (U 0xC0C1,0xD0DC) + (U 0xC758) + ' ' + (U 0xBC30,0xC5F4)
$nTitleC = (U 0xAC00,0xC5F4) + ' ' + (U 0xACE1,0xC120)
$nTime = U 0xC2DC,0xAC04
$nTemp = U 0xC628,0xB3C4
$nMelt = U 0xC735,0xD574
$nBoil = U 0xAE30,0xD654
$nHeatS = $nSolid + ' ' + (U 0xAC00,0xC5F4)
$nHeatL = $nLiq + ' ' + (U 0xAC00,0xC5F4)

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$muted = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 80, 80))
$dot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 110, 170))

function New-Canvas {
  $bmp = New-Object System.Drawing.Bitmap $script:w, $script:h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'ClearTypeGridFit'
  $g.Clear([System.Drawing.Color]::FromArgb(252, 252, 248))
  return @{ Bmp = $bmp; G = $g }
}

function CT($g, $t, $f, $b, $x, $y, $bw) {
  $sz = $g.MeasureString($t, $f)
  $g.DrawString($t, $f, $b, ($x + ($bw - $sz.Width) / 2), $y)
}

function Draw-Num($g, [int]$x, [int]$y, [string]$n, $fill) {
  $g.FillEllipse([System.Drawing.Brushes]::White, $x - 16, $y - 16, 32, 32)
  $g.DrawEllipse((New-Object System.Drawing.Pen $fill.Color, 2.5), $x - 16, $y - 16, 32, 32)
  $g.DrawString($n, $script:fontNum, $fill, $x - 8, $y - 12)
}

function Draw-Dots($g, $pts, $brush) {
  foreach ($p in $pts) {
    $g.FillEllipse($brush, $p[0], $p[1], 22, 22)
  }
}

# --- three states ---
function Draw-States($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleP, $fontT, $ink, 540, 18)
  $blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
  $fills = @(
    [System.Drawing.Color]::FromArgb(232, 244, 252),
    [System.Drawing.Color]::FromArgb(236, 248, 230),
    [System.Drawing.Color]::FromArgb(255, 236, 179)
  )
  $edges = @(
    [System.Drawing.Color]::FromArgb(70, 130, 180),
    [System.Drawing.Color]::FromArgb(90, 140, 60),
    [System.Drawing.Color]::FromArgb(200, 140, 40)
  )
  $xs = @(60, 500, 940)
  $titles = @($nSolid, $nLiq, $nGas)
  $caps = @($nFix, $nFlow, $nFar)
  for ($i = 0; $i -lt 3; $i++) {
    $c.G.FillRectangle((New-Object System.Drawing.SolidBrush $fills[$i]), $xs[$i], 90, 400, 580)
    $c.G.DrawRectangle((New-Object System.Drawing.Pen $edges[$i], 3), $xs[$i], 90, 400, 580)
    if ($named) {
      CT $c.G $titles[$i] $fontT $ink $xs[$i] 110 400
    } else {
      Draw-Num $c.G ($xs[$i] + 200) 130 "$($i + 1)" $blue
    }
    CT $c.G $caps[$i] $font $muted $xs[$i] 610 400
  }
  $solid = @()
  for ($r = 0; $r -lt 5; $r++) {
    for ($col = 0; $col -lt 5; $col++) {
      $solid += , @((140 + $col * 48), (220 + $r * 48))
    }
  }
  Draw-Dots $c.G $solid $dot
  $liq = @(
    @(560, 250), @(620, 240), @(690, 255), @(750, 245), @(820, 260),
    @(580, 320), @(650, 310), @(720, 330), @(790, 315),
    @(570, 400), @(640, 390), @(710, 410), @(780, 395), @(840, 405),
    @(600, 480), @(670, 470), @(740, 485), @(800, 475)
  )
  Draw-Dots $c.G $liq $dot
  $gas = @(
    @(1000, 220), @(1180, 250), @(1280, 210),
    @(1040, 340), @(1140, 380), @(1260, 330),
    @(980, 470), @(1100, 500), @(1220, 460), @(1300, 520)
  )
  Draw-Dots $c.G $gas (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 90, 50)))
  return $c
}

$c = Draw-States $true
$path = Join-Path $outDir 'state_particles.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

$c = Draw-States $false
$path = Join-Path $outDir 'state_particles_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- heating curve ---
function Draw-Curve($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleC, $fontT, $ink, 580, 18)
  $ox = 160
  $oy = 640
  $penAx = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40, 40, 40), 2)
  $c.G.DrawLine($penAx, $ox, $oy, 1280, $oy)
  $c.G.DrawLine($penAx, $ox, $oy, $ox, 80)
  $c.G.DrawString($nTime, $fontAx, $ink, 1220, 660)
  $c.G.DrawString($nTemp, $fontAx, $ink, 70, 70)
  # points: (t, T) in pixel: start, melt start, melt end, boil start, boil end
  $pts = @(
    (New-Object System.Drawing.Point 200, 560),
    (New-Object System.Drawing.Point 420, 380),
    (New-Object System.Drawing.Point 620, 380),
    (New-Object System.Drawing.Point 880, 180),
    (New-Object System.Drawing.Point 1140, 180)
  )
  $curve = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 4)
  for ($i = 0; $i -lt 4; $i++) {
    $c.G.DrawLine($curve, $pts[$i], $pts[$i + 1])
  }
  $blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
  $orange = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 90, 30))
  if ($named) {
    $c.G.DrawString($nHeatS, $fontSm, $ink, 240, 500)
    $c.G.DrawString($nMelt, $fontSm, $ink, 480, 330)
    $c.G.DrawString($nHeatL, $fontSm, $ink, 700, 250)
    $c.G.DrawString($nBoil, $fontSm, $ink, 960, 130)
  } else {
    Draw-Num $c.G 300 470 '1' $blue
    Draw-Num $c.G 520 380 '2' $orange
    Draw-Num $c.G 750 280 '3' $blue
    Draw-Num $c.G 1010 180 '4' $orange
  }
  return $c
}

$c = Draw-Curve $true
$path = Join-Path $outDir 'heating_curve.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

$c = Draw-Curve $false
$path = Join-Path $outDir 'heating_curve_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"
