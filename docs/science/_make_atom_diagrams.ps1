Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 14
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontTiny = New-Object System.Drawing.Font 'Malgun Gothic', 12

$nTitleA = (U 0xC6D0,0xC790) + ' ' + (U 0xBAA8,0xD615)
$nNuc = U 0xC6D0,0xC790,0xD575
$nP = U 0xC591,0xC131,0xC790
$nN = U 0xC911,0xC131,0xC790
$nE = U 0xC804,0xC790
$nTitleP = U 0xC8FC,0xAE30,0xC728,0xD45C
$nG1 = (U 0x0031) + (U 0xC871)
$nG18 = (U 0x0031,0x0038) + (U 0xC871)
$nPer2 = (U 0x0032) + (U 0xC8FC,0xAE30)
$nTitleI = (U 0xC774,0xC628) + ' ' + (U 0xC774) + (U 0xB428)
$nTitleF = (U 0xBD88,0xAF43) + ' ' + (U 0xC0C9)
$nLi = U 0xB9AC,0xD28C
$nNa = U 0xB098,0xD2B8,0xB968
$nK = U 0xCE7C,0xB968
$nCu = U 0xAD6C,0xB9AC
$nCa = U 0xCE7C,0xC298
$nTitleR = U 0xC559,0xAE08

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
$orange = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 90, 30))
$red = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 50, 50))
$gray = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90, 90, 90))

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

function Draw-Model($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleA, $fontT, $ink, 600, 18)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 3)
  $c.G.DrawEllipse($pen, 420, 80, 560, 560)
  $c.G.DrawEllipse((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(140, 160, 200), 2)), 500, 160, 400, 400)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 230, 200))), 640, 300, 120, 120)
  $c.G.DrawEllipse($pen, 640, 300, 120, 120)
  $c.G.FillEllipse($red, 660, 330, 28, 28)
  $c.G.FillEllipse($gray, 710, 355, 28, 28)
  $c.G.FillEllipse($blue, 520, 200, 22, 22)
  $c.G.FillEllipse($blue, 860, 240, 22, 22)
  $c.G.FillEllipse($blue, 900, 480, 22, 22)
  $c.G.FillEllipse($blue, 500, 500, 22, 22)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + $nNuc, $font, $ink, 1020, 340)
    $c.G.DrawString((U 0x2461) + ' ' + $nP + ' +', $font, $red, 1020, 390)
    $c.G.DrawString((U 0x2462) + ' ' + $nN + ' 0', $font, $gray, 1020, 440)
    $c.G.DrawString((U 0x2463) + ' ' + $nE + ' -', $font, $blue, 1020, 200)
  } else {
    Draw-Num $c.G 600 360 '1' $orange
    Draw-Num $c.G 674 344 '2' $red
    Draw-Num $c.G 724 369 '3' $gray
    Draw-Num $c.G 531 211 '4' $blue
  }
  return $c
}

function Draw-Periodic($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleP, $fontT, $ink, 600, 18)
  $cells = @(
    @(180, 160, 'H'), @(1100, 160, 'He'),
    @(180, 300, 'Li'), @(300, 300, 'Be'), @(420, 300, 'B'), @(540, 300, 'C'), @(660, 300, 'N'), @(780, 300, 'O'), @(900, 300, 'F'), @(1100, 300, 'Ne'),
    @(180, 440, 'Na'), @(300, 440, 'Mg'), @(420, 440, 'Al'), @(540, 440, 'Si'), @(660, 440, 'P'), @(780, 440, 'S'), @(900, 440, 'Cl'), @(1100, 440, 'Ar'),
    @(180, 580, 'K'), @(300, 580, 'Ca')
  )
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(80, 80, 80), 2)
  $g1 = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 230, 200))
  $g18 = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 230, 255))
  $mid = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(236, 236, 230))
  foreach ($cell in $cells) {
    $x = [int]$cell[0]; $y = [int]$cell[1]; $t = [string]$cell[2]
    $fill = $mid
    if ($t -in @('H', 'Li', 'Na', 'K')) { $fill = $g1 }
    if ($t -in @('He', 'Ne', 'Ar')) { $fill = $g18 }
    $c.G.FillRectangle($fill, $x, $y, 90, 90)
    $c.G.DrawRectangle($pen, $x, $y, 90, 90)
    $c.G.DrawString($t, $fontT, $ink, ($x + 22), ($y + 24))
  }
  if ($named) {
    $c.G.DrawString($nG1, $font, $orange, 180, 120)
    $c.G.DrawString($nG18, $font, $blue, 1080, 120)
    $c.G.DrawString($nPer2, $font, $ink, 540, 260)
  } else {
    Draw-Num $c.G 225 490 '1' $orange
    Draw-Num $c.G 585 345 '2' $gray
    Draw-Num $c.G 1145 345 '3' $blue
    Draw-Num $c.G 700 255 '4' $ink
  }
  return $c
}

function Draw-Ion($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleI, $fontT, $ink, 620, 18)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 3)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 230, 200))), 80, 250, 200, 200)
  $c.G.DrawEllipse($pen, 80, 250, 200, 200)
  $c.G.DrawString('Na', $fontT, $ink, 145, 325)
  $c.G.FillEllipse($blue, 250, 240, 22, 22)
  $c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 90, 30), 4)), 320, 350, 430, 350)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 210, 180))), 460, 250, 200, 200)
  $c.G.DrawEllipse($pen, 460, 250, 200, 200)
  $c.G.DrawString('Na+', $fontT, $ink, 510, 325)
  $c.G.FillEllipse($blue, 700, 330, 22, 22)
  $c.G.DrawString('e-', $fontSm, $blue, 728, 328)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 230, 255))), 820, 250, 200, 200)
  $c.G.DrawEllipse($pen, 820, 250, 200, 200)
  $c.G.DrawString('Cl', $fontT, $ink, 885, 325)
  $c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 90, 30), 4)), 1050, 350, 1160, 350)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(170, 210, 255))), 1180, 250, 180, 200)
  $c.G.DrawEllipse($pen, 1180, 250, 180, 200)
  $c.G.DrawString('Cl-', $fontT, $ink, 1225, 325)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' Na', $font, $ink, 130, 480)
    $c.G.DrawString((U 0x2461) + ' Cl', $font, $ink, 870, 480)
  } else {
    Draw-Num $c.G 180 230 '1' $orange
    Draw-Num $c.G 920 230 '2' $blue
  }
  return $c
}

function Draw-Flame($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleF, $fontT, $ink, 640, 18)
  $cols = @(
    ([System.Drawing.Color]::FromArgb(220, 40, 40)),
    ([System.Drawing.Color]::FromArgb(240, 210, 40)),
    ([System.Drawing.Color]::FromArgb(140, 70, 190)),
    ([System.Drawing.Color]::FromArgb(20, 160, 150)),
    ([System.Drawing.Color]::FromArgb(230, 130, 40))
  )
  $names = @($nLi, $nNa, $nK, $nCu, $nCa)
  $xs = @(80, 340, 600, 860, 1120)
  for ($i = 0; $i -lt 5; $i++) {
    $c.G.FillEllipse((New-Object System.Drawing.SolidBrush $cols[$i]), $xs[$i], 180, 200, 360)
    $c.G.FillPolygon((New-Object System.Drawing.SolidBrush $cols[$i]), @(
      (New-Object System.Drawing.Point ($xs[$i] + 40), 500),
      (New-Object System.Drawing.Point ($xs[$i] + 100), 640),
      (New-Object System.Drawing.Point ($xs[$i] + 160), 500)
    ))
    if ($named) {
      $c.G.DrawString($names[$i], $font, $ink, ($xs[$i] + 50), 680)
    } else {
      Draw-Num $c.G ($xs[$i] + 100) 140 ([string]($i + 1)) $blue
    }
  }
  return $c
}

function Draw-Precip($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleR, $fontT, $ink, 650, 18)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(60, 60, 60), 3)
  $fills = @(
    [System.Drawing.Color]::FromArgb(245, 245, 245),
    [System.Drawing.Color]::FromArgb(250, 220, 70),
    [System.Drawing.Color]::FromArgb(210, 230, 245)
  )
  $xs = @(220, 600, 980)
  $labels = @('AgCl', 'PbI2', (U 0xC5C6,0xC74C))
  for ($i = 0; $i -lt 3; $i++) {
    $x = $xs[$i]
    $c.G.DrawRectangle($pen, $x, 120, 200, 480)
    $c.G.FillRectangle((New-Object System.Drawing.SolidBrush $fills[$i]), ($x + 8), 360, 184, 232)
    if ($i -lt 2) {
      $c.G.FillEllipse((New-Object System.Drawing.SolidBrush $fills[$i]), ($x + 30), 420, 50, 30)
      $c.G.FillEllipse((New-Object System.Drawing.SolidBrush $fills[$i]), ($x + 90), 450, 60, 28)
    }
    if ($named) {
      $c.G.DrawString($labels[$i], $font, $ink, ($x + 50), 640)
    } else {
      Draw-Num $c.G ($x + 100) 90 ([string]($i + 1)) $blue
    }
  }
  return $c
}

Save-Fig (Draw-Model $true) 'atom_model.png'
Save-Fig (Draw-Model $false) 'atom_model_numbers.png'
Save-Fig (Draw-Periodic $true) 'atom_periodic.png'
Save-Fig (Draw-Periodic $false) 'atom_periodic_numbers.png'
Save-Fig (Draw-Ion $true) 'atom_ion.png'
Save-Fig (Draw-Ion $false) 'atom_ion_numbers.png'
Save-Fig (Draw-Flame $true) 'atom_flame.png'
Save-Fig (Draw-Flame $false) 'atom_flame_numbers.png'
Save-Fig (Draw-Precip $true) 'atom_precip.png'
Save-Fig (Draw-Precip $false) 'atom_precip_numbers.png'
