Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 14
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16

$nMouth = U 0xC785
$nStom = U 0xC704
$nInt = U 0xC18C,0xC7A5
$nTitleE = U 0xD6A8,0xC18C
$nTitleC = (U 0xB450) + ' ' + (U 0xBC14,0xD034)
$nLvent = U 0xC88C,0xC2EC,0xC2E4
$nRvent = U 0xC6B0,0xC2EC,0xC2E4
$nLung = U 0xD3D0
$nBody = U 0xBAB8
$nTitleB = (U 0xD638,0xD761) + ' ' + (U 0xC6B4,0xB3D9)
$nIn = U 0xB4E4,0xC228
$nOut = U 0xB0A0,0xC228
$nTitleI = (U 0xB124) + ' ' + (U 0xACC4)
$nDig = U 0xC18C,0xD654
$nCir = U 0xC21C,0xD658
$nRes = U 0xD638,0xD761
$nExc = U 0xBC30,0xC124

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
$red = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 60, 60))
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

function Draw-Enzyme($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleE, $fontT, $ink, 640, 18)
  $fills = @(
    [System.Drawing.Color]::FromArgb(255, 220, 200),
    [System.Drawing.Color]::FromArgb(255, 200, 160),
    [System.Drawing.Color]::FromArgb(255, 230, 180)
  )
  $labels = @($nMouth, $nStom, $nInt)
  $xs = @(80, 500, 920)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(80, 80, 80), 2)
  for ($i = 0; $i -lt 3; $i++) {
    $c.G.FillEllipse((New-Object System.Drawing.SolidBrush $fills[$i]), $xs[$i], 180, 360, 400)
    $c.G.DrawEllipse($pen, $xs[$i], 180, 360, 400)
    if ($named) {
      $c.G.DrawString($labels[$i], $fontT, $ink, ($xs[$i] + 130), 340)
    } else {
      Draw-Num $c.G ($xs[$i] + 180) 160 ([string]($i + 1)) $orange
    }
  }
  return $c
}

function Draw-Circuit($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleC, $fontT, $ink, 620, 18)
  $c.G.FillEllipse($red, 560, 260, 280, 220)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 210, 240))), 80, 220, 280, 280)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(220, 180, 140))), 1040, 220, 280, 280)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 60, 60), 4)
  $penB = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 90, 170), 4)
  $c.G.DrawLine($pen, 840, 330, 1040, 330)
  $c.G.DrawLine($penB, 360, 360, 560, 360)
  $c.G.DrawLine($penB, 700, 260, 220, 200)
  $c.G.DrawLine($pen, 700, 480, 1180, 540)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + $nLvent, $font, $ink, 600, 500)
    $c.G.DrawString((U 0x2461) + ' ' + $nRvent, $font, $ink, 600, 220)
    $c.G.DrawString((U 0x2462) + ' ' + $nLung, $font, $ink, 160, 180)
    $c.G.DrawString((U 0x2463) + ' ' + $nBody, $font, $ink, 1140, 180)
  } else {
    Draw-Num $c.G 760 430 '1' $red
    Draw-Num $c.G 620 300 '2' $blue
    Draw-Num $c.G 220 240 '3' $blue
    Draw-Num $c.G 1180 240 '4' $orange
  }
  return $c
}

function Draw-Breath($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleB, $fontT, $ink, 600, 18)
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(80, 80, 80), 3)
  # left inhale: diaphragm down
  $c.G.DrawRectangle($pen, 120, 140, 480, 500)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 230, 255))), 200, 220, 320, 200)
  $c.G.DrawArc($pen, 180, 480, 360, 120, 200, 140)
  # right exhale: diaphragm up
  $c.G.DrawRectangle($pen, 800, 140, 480, 500)
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(220, 210, 200))), 880, 260, 320, 160)
  $c.G.DrawArc($pen, 860, 380, 360, 120, 200, 140)
  if ($named) {
    $c.G.DrawString((U 0x2460) + ' ' + $nIn, $fontT, $ink, 280, 160)
    $c.G.DrawString((U 0x2461) + ' ' + $nOut, $fontT, $ink, 960, 160)
  } else {
    Draw-Num $c.G 360 180 '1' $blue
    Draw-Num $c.G 1040 180 '2' $orange
  }
  return $c
}

function Draw-Integrate($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitleI, $fontT, $ink, 640, 18)
  $labels = @($nDig, $nCir, $nRes, $nExc)
  $xs = @(80, 400, 720, 1040)
  $cols = @(
    [System.Drawing.Color]::FromArgb(255, 230, 180),
    [System.Drawing.Color]::FromArgb(255, 200, 200),
    [System.Drawing.Color]::FromArgb(200, 230, 255),
    [System.Drawing.Color]::FromArgb(220, 210, 255)
  )
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(80, 80, 80), 2)
  for ($i = 0; $i -lt 4; $i++) {
    $c.G.FillRectangle((New-Object System.Drawing.SolidBrush $cols[$i]), $xs[$i], 160, 260, 200)
    $c.G.DrawRectangle($pen, $xs[$i], 160, 260, 200)
    if ($named) {
      $c.G.DrawString($labels[$i], $fontT, $ink, ($xs[$i] + 70), 230)
    } else {
      Draw-Num $c.G ($xs[$i] + 130) 140 ([string]($i + 1)) $blue
    }
  }
  $c.G.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 220, 160))), 560, 460, 280, 180)
  $c.G.DrawString((U 0xC138,0xD3EC) + (U 0xD638,0xD761), $font, $ink, 620, 530)
  return $c
}

Save-Fig (Draw-Enzyme $true) 'animal_enzyme.png'
Save-Fig (Draw-Enzyme $false) 'animal_enzyme_numbers.png'
Save-Fig (Draw-Circuit $true) 'animal_circuit.png'
Save-Fig (Draw-Circuit $false) 'animal_circuit_numbers.png'
Save-Fig (Draw-Breath $true) 'animal_breath.png'
Save-Fig (Draw-Breath $false) 'animal_breath_numbers.png'
Save-Fig (Draw-Integrate $true) 'animal_integrate.png'
Save-Fig (Draw-Integrate $false) 'animal_integrate_numbers.png'
