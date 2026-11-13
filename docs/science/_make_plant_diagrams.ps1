Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 14
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontAx = New-Object System.Drawing.Font 'Malgun Gothic', 13

$nTitleP = U 0xAD11,0xD569,0xC131
$nWater = U 0xBB3C
$nCo2 = (U 0xC774,0xC0B0,0xD654) + ' ' + (U 0xD0C4,0xC18C)
$nGlu = U 0xD3EC,0xB3C4,0xB2F9
$nO2 = U 0xC0B0,0xC18C
$nLight = U 0xBE5B
$nTitleF = (U 0xD658,0xACBD) + ' ' + (U 0xC694,0xC778)
$nLightS = (U 0xBE5B) + (U 0xC758) + ' ' + (U 0xC138,0xAE30)
$nTemp = U 0xC628,0xB3C4
$nPhoto = (U 0xAD11,0xD569,0xC131) + (U 0xB7C9)
$nTitleG = (U 0xAE30,0xCCB4) + ' ' + (U 0xCD9C,0xC785)
$nDay = (U 0xAC15,0xD55C) + ' ' + (U 0xBE5B)
$nWeak = (U 0xC57D,0xD55C) + ' ' + (U 0xBE5B)
$nNight = U 0xBC24
$nTitleS = (U 0xC0B0,0xBB3C) + ' ' + (U 0xC800,0xC7A5)
$nLeaf = U 0xC78E
$nStem = U 0xC904,0xAE30
$nRoot = U 0xBBF8,0xB9AC
$nSeed = U 0xC528

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
$green = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 130, 70))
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

function Draw-Photo($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleP, $fontT, $ink, 620, 18)
  $leaf = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(170, 210, 120))
  $c.G.FillEllipse($leaf, 480, 160, 440, 420)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90, 150, 60))), 640, 300, 120, 90)
  $c.G.DrawString($nLight, $fontT, $orange, 660, 80)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 90, 30), 4)
  $c.G.DrawLine($pen, 700, 130, 700, 200)
  $boxL = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 230, 255))
  $boxR = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 236, 179))
  $c.G.FillRectangle($boxL, 80, 280, 280, 160)
  $c.G.FillRectangle($boxR, 1040, 280, 280, 160)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + $nWater, $font, $ink, 140, 300)
    $c.G.DrawString((U 0x2461) + ' ' + $nCo2, $font, $ink, 120, 360)
    $c.G.DrawString((U 0x2462) + ' ' + $nGlu, $font, $ink, 1100, 300)
    $c.G.DrawString((U 0x2463) + ' ' + $nO2, $font, $ink, 1120, 360)
  } else {
    Draw-Num $c.G 220 320 '1' $blue
    Draw-Num $c.G 220 400 '2' $blue
    Draw-Num $c.G 1180 320 '3' $orange
    Draw-Num $c.G 1180 400 '4' $green
  }
  $c.G.DrawLine((New-Object System.Drawing.Pen $blue.Color, 4), 360, 360, 500, 360)
  $c.G.DrawLine((New-Object System.Drawing.Pen $orange.Color, 4), 900, 360, 1040, 360)
  return $c
}

function Draw-Factors($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleF, $fontT, $ink, 600, 18)
  $penAx = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40, 40, 40), 2)
  $penL = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 4)
  $penT = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 90, 30), 4)
  # light
  $c.G.DrawLine($penAx, 80, 640, 480, 640)
  $c.G.DrawLine($penAx, 80, 640, 80, 140)
  $c.G.DrawLine($penL, 100, 560, 280, 220)
  $c.G.DrawLine($penL, 280, 220, 450, 220)
  $c.G.DrawString($nLightS, $fontAx, $ink, 300, 680)
  $c.G.DrawString($nPhoto, $fontAx, $ink, 20, 110)
  # CO2 similar
  $c.G.DrawLine($penAx, 520, 640, 920, 640)
  $c.G.DrawLine($penAx, 520, 640, 520, 140)
  $c.G.DrawLine($penL, 540, 560, 720, 240)
  $c.G.DrawLine($penL, 720, 240, 900, 240)
  $c.G.DrawString($nCo2, $fontAx, $ink, 680, 680)
  # temperature rise then drop
  $c.G.DrawLine($penAx, 960, 640, 1360, 640)
  $c.G.DrawLine($penAx, 960, 640, 960, 140)
  $c.G.DrawLine($penT, 980, 560, 1160, 220)
  $c.G.DrawLine($penT, 1160, 220, 1340, 520)
  $c.G.DrawString($nTemp, $fontAx, $ink, 1180, 680)
  if ($named) {
    $c.G.DrawString((U 0x2460), $font, $blue, 180, 380)
    $c.G.DrawString((U 0x2461), $font, $blue, 340, 170)
    $c.G.DrawString((U 0x2462), $font, $orange, 1240, 360)
  } else {
    Draw-Num $c.G 190 400 '1' $blue
    Draw-Num $c.G 360 220 '2' $blue
    Draw-Num $c.G 1260 380 '3' $orange
  }
  return $c
}

function Draw-Gas($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleG, $fontT, $ink, 600, 18)
  $titles = @($nDay, $nWeak, $nNight)
  $fills = @(
    [System.Drawing.Color]::FromArgb(255, 248, 200),
    [System.Drawing.Color]::FromArgb(230, 236, 220),
    [System.Drawing.Color]::FromArgb(200, 210, 230)
  )
  $xs = @(60, 500, 940)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(80, 80, 80), 2)
  $leaf = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120, 170, 80))
  for ($i = 0; $i -lt 3; $i++) {
    $c.G.FillRectangle((New-Object System.Drawing.SolidBrush $fills[$i]), $xs[$i], 90, 400, 580)
    $c.G.DrawRectangle($pen, $xs[$i], 90, 400, 580)
    $c.G.FillEllipse($leaf, ($xs[$i] + 120), 280, 160, 200)
    if ($named) {
      $c.G.DrawString($titles[$i], $font, $ink, ($xs[$i] + 110), 120)
    } else {
      Draw-Num $c.G ($xs[$i] + 200) 140 ([string]($i + 1)) $blue
    }
  }
  # arrows: 1 CO2 in O2 out, 2 none, 3 O2 in CO2 out
  $arr = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 4)
  $arrO = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40, 130, 70), 4)
  $c.G.DrawLine($arr, 260, 250, 260, 300)
  $c.G.DrawLine($arrO, 260, 460, 260, 520)
  $c.G.DrawLine($arrO, 1140, 250, 1140, 300)
  $c.G.DrawLine($arr, 1140, 460, 1140, 520)
  if ($named) {
    $c.G.DrawString($nCo2, $fontSm, $blue, 150, 220)
    $c.G.DrawString($nO2, $fontSm, $green, 230, 530)
    $c.G.DrawString($nO2, $fontSm, $green, 1080, 220)
    $c.G.DrawString($nCo2, $fontSm, $blue, 1060, 530)
  }
  return $c
}

function Draw-Store($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleS, $fontT, $ink, 620, 18)
  $leaf = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(140, 190, 80))
  $stem = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120, 160, 70))
  $root = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 130, 70))
  $seed = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 160, 80))
  $c.G.FillEllipse($leaf, 560, 80, 280, 160)
  $c.G.FillRectangle($stem, 670, 230, 60, 220)
  $c.G.FillEllipse($stem, 620, 400, 160, 90)
  $c.G.FillEllipse($root, 640, 520, 50, 140)
  $c.G.FillEllipse($root, 710, 540, 50, 130)
  $c.G.FillEllipse($seed, 980, 430, 90, 70)
  $c.G.FillEllipse($seed, 1090, 450, 80, 60)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + $nLeaf, $font, $ink, 860, 130)
    $c.G.DrawString((U 0x2461) + ' ' + $nStem, $font, $ink, 860, 300)
    $c.G.DrawString((U 0x2462) + ' ' + $nRoot, $font, $ink, 800, 580)
    $c.G.DrawString((U 0x2463) + ' ' + $nSeed, $font, $ink, 1080, 540)
  } else {
    Draw-Num $c.G 700 160 '1' $green
    Draw-Num $c.G 700 340 '2' $green
    Draw-Num $c.G 700 600 '3' $orange
    Draw-Num $c.G 1120 420 '4' $orange
  }
  return $c
}

Save-Fig (Draw-Photo $true) 'plant_photo.png'
Save-Fig (Draw-Photo $false) 'plant_photo_numbers.png'
Save-Fig (Draw-Factors $true) 'plant_factors.png'
Save-Fig (Draw-Factors $false) 'plant_factors_numbers.png'
Save-Fig (Draw-Gas $true) 'plant_gas.png'
Save-Fig (Draw-Gas $false) 'plant_gas_numbers.png'
function Draw-Transpire($named) {
  $c = New-Canvas
  $c.G.DrawString((U 0xC99D,0xC0B0), $fontT, $ink, 640, 18)
  $soil = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 140, 80))
  $c.G.FillRectangle($soil, 80, 560, 1240, 140)
  $stem = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90, 140, 60))
  $c.G.FillRectangle($stem, 680, 220, 40, 360)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(130, 180, 70))), 560, 80, 280, 160)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 4)
  $c.G.DrawLine($pen, 200, 620, 680, 400)
  $c.G.DrawLine($pen, 700, 400, 700, 160)
  $c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(120, 170, 220), 4)), 780, 120, 980, 60)
  $c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(120, 170, 220), 4)), 820, 150, 1040, 90)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + (U 0xB545) + (U 0xC758) + ' ' + $nWater, $font, $ink, 120, 620)
    $c.G.DrawString((U 0x2461) + ' ' + (U 0xBB3C,0xAD00), $font, $ink, 740, 360)
    $c.G.DrawString((U 0x2462) + ' ' + (U 0xC218,0xC99D,0xAE30), $font, $ink, 1000, 70)
  } else {
    Draw-Num $c.G 220 620 '1' $blue
    Draw-Num $c.G 760 360 '2' $green
    Draw-Num $c.G 1000 80 '3' $blue
  }
  return $c
}

Save-Fig (Draw-Store $true) 'plant_store.png'
Save-Fig (Draw-Store $false) 'plant_store_numbers.png'
Save-Fig (Draw-Transpire $true) 'plant_transpire.png'
Save-Fig (Draw-Transpire $false) 'plant_transpire_numbers.png'
