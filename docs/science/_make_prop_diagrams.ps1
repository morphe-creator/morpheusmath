Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 14
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontAx = New-Object System.Drawing.Font 'Malgun Gothic', 14

$nWater = U 0xBB3C
$nSalt = (U 0xC18C,0xAE08,0xBB3C)
$nTemp = U 0xC628,0xB3C4
$nTime = U 0xC2DC,0xAC04
$nTitleH = (U 0xBB3C) + (U 0xACFC) + ' ' + $nSalt + (U 0xC758) + ' ' + (U 0xAC00,0xC5F4) + ' ' + (U 0xACE1,0xC120)
$nCork = U 0xCF54,0xB974,0xD06C
$nOil = U 0xC2DD,0xC6A9,0xC720
$nGrape = U 0xD3EC,0xB3C4
$nSyrup = U 0xBB3C,0xC601
$nTitleD = (U 0xBC00,0xB3C4) + ' ' + (U 0xCE35)
$nMix = U 0xD63C,0xD569,0xBB3C
$nVapor = U 0xC99D,0xAE30
$nCool = U 0xB0C9,0xAC01
$nRecv = (U 0xBC1B,0xB294) + ' ' + (U 0xC561,0xCCB4)
$nTitleDist = U 0xC99D,0xB958
$nTap = U 0xAF2D,0xC9C0
$nTitleF = (U 0xBD84,0xBCC4) + ' ' + (U 0xAE68,0xB54C,0xAE30)
$nMass = U 0xC9C8,0xB7C9
$nVol = U 0xBD80,0xD53C
$nTitleG = $nMass + '-' + $nVol + ' ' + (U 0xADF8,0xB798,0xD504)

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$muted = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 80, 80))
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
$orange = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 90, 30))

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

function Save-Fig($c, $name) {
  $path = Join-Path $outDir $name
  $c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $c.G.Dispose(); $c.Bmp.Dispose()
  Write-Output "wrote $path"
}

function Draw-Heat($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleH, $fontT, $ink, 430, 18)
  $ox = 120
  $oy = 680
  $penAx = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40, 40, 40), 2)
  $c.G.DrawLine($penAx, $ox, $oy, 1320, $oy)
  $c.G.DrawLine($penAx, $ox, $oy, $ox, 80)
  $c.G.DrawString($nTime, $fontAx, $ink, 1260, 700)
  $c.G.DrawString($nTemp, $fontAx, $ink, 40, 70)
  $penW = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 4)
  $penS = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 90, 30), 4)
  # water: rise then flat
  $c.G.DrawLine($penW, 180, 560, 520, 260)
  $c.G.DrawLine($penW, 520, 260, 1100, 260)
  # salt: rise then keep rising slowly
  $c.G.DrawLine($penS, 180, 560, 480, 300)
  $c.G.DrawLine($penS, 480, 300, 1100, 140)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + $nWater, $font, $blue, 1120, 240)
    $c.G.DrawString((U 0x2461) + ' ' + $nSalt, $font, $orange, 1120, 120)
  } else {
    Draw-Num $c.G 800 260 '1' $blue
    Draw-Num $c.G 800 180 '2' $orange
  }
  return $c
}

function Draw-Layers($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleD, $fontT, $ink, 620, 18)
  $x = 480
  $bw = 440
  $labels = @($nCork, $nOil, $nWater, $nGrape, $nSyrup)
  $fills = @(
    [System.Drawing.Color]::FromArgb(210, 180, 140),
    [System.Drawing.Color]::FromArgb(255, 224, 130),
    [System.Drawing.Color]::FromArgb(160, 210, 240),
    [System.Drawing.Color]::FromArgb(150, 80, 160),
    [System.Drawing.Color]::FromArgb(210, 160, 70)
  )
  $ys = @(100, 210, 330, 460, 560)
  $hs = @(110, 120, 130, 100, 120)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(60, 60, 60), 3)
  $c.G.DrawRectangle($pen, $x, 90, $bw, 600)
  for ($i = 0; $i -lt 5; $i++) {
    $c.G.FillRectangle((New-Object System.Drawing.SolidBrush $fills[$i]), $x + 3, $ys[$i], $bw - 6, $hs[$i])
    $ly = [int]($ys[$i] + $hs[$i] / 2 - 14)
    if ($named) {
      $c.G.DrawString($labels[$i], $font, $ink, ($x + $bw + 24), $ly)
    } else {
      Draw-Num $c.G ($x + $bw + 40) ($ys[$i] + $hs[$i] / 2) ([string]($i + 1)) $blue
    }
  }
  $grape = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120, 50, 140))
  $c.G.FillEllipse($grape, 640, 475, 50, 50)
  $c.G.FillEllipse($grape, 720, 490, 40, 40)
  return $c
}

function Draw-Distill($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleDist, $fontT, $ink, 640, 18)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 3)
  $flask = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 220, 245))
  # boiling flask
  $c.G.FillEllipse($flask, 180, 360, 280, 280)
  $c.G.DrawEllipse($pen, 180, 360, 280, 280)
  $c.G.FillRectangle($flask, 290, 220, 60, 160)
  $c.G.DrawRectangle($pen, 290, 220, 60, 160)
  # heat
  $c.G.FillPolygon($orange, @(
    (New-Object System.Drawing.Point 260, 660),
    (New-Object System.Drawing.Point 320, 620),
    (New-Object System.Drawing.Point 380, 660)
  ))
  # condenser
  $c.G.DrawLine($pen, 350, 250, 980, 250)
  $c.G.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(90, 140, 180), 3)), 520, 210, 360, 80)
  $c.G.DrawLine($pen, 880, 250, 880, 420)
  # receiving flask
  $recv = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 236, 179))
  $c.G.FillEllipse($recv, 760, 420, 240, 240)
  $c.G.DrawEllipse($pen, 760, 420, 240, 240)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + $nMix, $font, $ink, 230, 480)
    $c.G.DrawString((U 0x2461) + ' ' + $nVapor, $font, $ink, 600, 160)
    $c.G.DrawString((U 0x2462) + ' ' + $nCool, $font, $ink, 620, 300)
    $c.G.DrawString((U 0x2463) + ' ' + $nRecv, $font, $ink, 800, 520)
  } else {
    Draw-Num $c.G 320 500 '1' $blue
    Draw-Num $c.G 700 250 '2' $blue
    Draw-Num $c.G 700 210 '3' $orange
    Draw-Num $c.G 880 540 '4' $orange
  }
  return $c
}

function Draw-Funnel($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleF, $fontT, $ink, 560, 18)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(60, 60, 60), 3)
  # pear body
  $oil = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 224, 130))
  $wat = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(160, 210, 240))
  $ptsOil = @(
    (New-Object System.Drawing.Point 520, 120),
    (New-Object System.Drawing.Point 880, 120),
    (New-Object System.Drawing.Point 820, 340),
    (New-Object System.Drawing.Point 580, 340)
  )
  $ptsWat = @(
    (New-Object System.Drawing.Point 580, 340),
    (New-Object System.Drawing.Point 820, 340),
    (New-Object System.Drawing.Point 760, 520),
    (New-Object System.Drawing.Point 640, 520)
  )
  $c.G.FillPolygon($oil, $ptsOil)
  $c.G.FillPolygon($wat, $ptsWat)
  $c.G.DrawPolygon($pen, ($ptsOil + $ptsWat))
  # stem
  $c.G.FillRectangle($wat, 680, 520, 40, 80)
  $c.G.DrawRectangle($pen, 680, 520, 40, 80)
  # stopcock
  $c.G.FillEllipse($orange, 660, 590, 80, 40)
  $c.G.DrawEllipse($pen, 660, 590, 80, 40)
  $c.G.FillRectangle($wat, 690, 630, 20, 70)
  $c.G.DrawRectangle($pen, 690, 630, 20, 70)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + $nOil, $font, $ink, 920, 180)
    $c.G.DrawString((U 0x2461) + ' ' + $nWater, $font, $ink, 920, 400)
    $c.G.DrawString((U 0x2462) + ' ' + $nTap, $font, $ink, 780, 590)
  } else {
    Draw-Num $c.G 700 220 '1' $orange
    Draw-Num $c.G 700 420 '2' $blue
    Draw-Num $c.G 700 610 '3' $orange
  }
  return $c
}

function Draw-Mv($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleG, $fontT, $ink, 520, 18)
  $ox = 160
  $oy = 660
  $penAx = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40, 40, 40), 2)
  $c.G.DrawLine($penAx, $ox, $oy, 1280, $oy)
  $c.G.DrawLine($penAx, $ox, $oy, $ox, 80)
  $c.G.DrawString($nVol, $fontAx, $ink, 1220, 680)
  $c.G.DrawString($nMass, $fontAx, $ink, 50, 70)
  $penA = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 4)
  $penB = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40, 140, 90), 4)
  $penC = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 90, 30), 4)
  # ① and ② same slope (density 2): (0,0)->(400,400) in plot space
  # ①·② same slope (density). ③ gentler.
  $c.G.DrawLine($penA, 160, 660, 860, 100)
  $c.G.DrawLine($penB, 160, 660, 610, 300)
  $c.G.DrawLine($penC, 160, 660, 1180, 480)
  $green = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 140, 90))
  $c.G.FillEllipse($blue, 440, 428, 16, 16)
  $c.G.FillEllipse($blue, 844, 108, 16, 16)
  $c.G.FillEllipse($green, 340, 508, 16, 16)
  $c.G.FillEllipse($green, 594, 308, 16, 16)
  $c.G.FillEllipse($orange, 520, 564, 16, 16)
  $c.G.FillEllipse($orange, 1164, 488, 16, 16)
  if ($named) {
    $c.G.DrawString((U 0x2460), $fontT, $blue, 880, 80)
    $c.G.DrawString((U 0x2461), $fontT, $green, 630, 260)
    $c.G.DrawString((U 0x2462), $fontT, $orange, 1200, 450)
  } else {
    Draw-Num $c.G 880 110 '1' $blue
    Draw-Num $c.G 630 300 '2' $green
    Draw-Num $c.G 1200 480 '3' $orange
  }
  return $c
}

Save-Fig (Draw-Heat $true) 'prop_heat_curves.png'
Save-Fig (Draw-Heat $false) 'prop_heat_curves_numbers.png'
Save-Fig (Draw-Layers $true) 'prop_density_layers.png'
Save-Fig (Draw-Layers $false) 'prop_density_layers_numbers.png'
Save-Fig (Draw-Distill $true) 'prop_distill.png'
Save-Fig (Draw-Distill $false) 'prop_distill_numbers.png'
Save-Fig (Draw-Funnel $true) 'prop_funnel.png'
Save-Fig (Draw-Funnel $false) 'prop_funnel_numbers.png'
Save-Fig (Draw-Mv $true) 'prop_mv_graph.png'
Save-Fig (Draw-Mv $false) 'prop_mv_graph_numbers.png'
