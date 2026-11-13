Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 15
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 13
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16

$nTitle = (U 0xC54C,0xC9DC,0xD798) + ' ' + (U 0xC138) + ' ' + (U 0xAC08,0xB798)
$nPar = U 0xB098,0xB780
$nPerp = U 0xC218,0xC9C1
$nObl = U 0xBE44,0xC2A4,0xB4EC
$nSpeed = (U 0xC18D,0xB825) + ' ' + [char]0x2191
$nDir = (U 0xBC29,0xD5A5) + ' ' + (U 0xB9CC)
$nBoth = (U 0xB458) + ' ' + (U 0xB2E4)
$nF = U 0xD798
$nV = U 0xC6B4,0xB3D9
$nEarth = U 0xC9C0,0xAD6C
$nMoon = U 0xB2EC
$nMass = (U 0xC9C8,0xB7C9) + '  2 kg'
$nW = (U 0xBB34,0xAC8C) + '  20 N'
$nWm = (U 0xBB34,0xAC8C) + '  ' + (U 0xB354) + ' ' + (U 0xC791,0xC74C)
$nSame = (U 0xC9C8,0xB7C9) + (U 0xC740) + ' ' + (U 0xADF8,0xB300,0xB85C)

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$muted = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 80, 80))
$red = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 50, 40), 5)
$red.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$blue = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(40, 90, 170), 5)
$blue.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$ball = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 110, 170))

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

function Draw-Three($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitle, $fontT, $ink, 500, 16)
  $numFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
  $boxes = @(80, 500, 920)
  $caps = @($nPar, $nPerp, $nObl)
  $subs = @($nSpeed, $nDir, $nBoth)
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
  for ($i = 0; $i -lt 3; $i++) {
    $c.G.FillRectangle((New-Object System.Drawing.SolidBrush $fills[$i]), $boxes[$i], 70, 400, 620)
    $c.G.DrawRectangle((New-Object System.Drawing.Pen $edges[$i], 3), $boxes[$i], 70, 400, 620)
    if ($named) {
      CT $c.G $caps[$i] $fontT $ink $boxes[$i] 90 400
    } else {
      Draw-Num $c.G ($boxes[$i] + 200) 115 "$($i + 1)" $numFill
    }
    CT $c.G $subs[$i] $font $muted $boxes[$i] 620 400
  }
  # parallel: ball, v right, F right
  $c.G.FillEllipse($ball, 230, 340, 50, 50)
  $c.G.DrawLine($blue, 285, 365, 420, 365)
  $c.G.DrawLine($red, 255, 400, 255, 520)
  $c.G.DrawLine($red, 255, 400, 380, 400)
  $c.G.DrawString($nV, $fontSm, $ink, 360, 330)
  $c.G.DrawString($nF, $fontSm, $ink, 330, 410)
  # wait F should be same direction as v for 나란 같은 쪽. Draw F to the right from ball too.
  # I drew F down then right - that's wrong. F should be right like v.
  return $c
}

# rewrite Draw-Three more carefully without the mistaken F
function Draw-Three2($named) {
  $c = New-Canvas
  $c.G.DrawString($nTitle, $fontT, $ink, 500, 16)
  $numFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
  $boxes = @(80, 500, 920)
  $caps = @($nPar, $nPerp, $nObl)
  $subs = @($nSpeed, $nDir, $nBoth)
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
  for ($i = 0; $i -lt 3; $i++) {
    $c.G.FillRectangle((New-Object System.Drawing.SolidBrush $fills[$i]), $boxes[$i], 70, 400, 620)
    $c.G.DrawRectangle((New-Object System.Drawing.Pen $edges[$i], 3), $boxes[$i], 70, 400, 620)
    if ($named) {
      CT $c.G $caps[$i] $fontT $ink $boxes[$i] 90 400
    } else {
      Draw-Num $c.G ($boxes[$i] + 200) 115 "$($i + 1)" $numFill
    }
    CT $c.G $subs[$i] $font $muted $boxes[$i] 620 400
  }
  # 1 parallel: both right
  $c.G.FillEllipse($ball, 200, 330, 56, 56)
  $c.G.DrawLine($blue, 260, 358, 420, 358)
  $c.G.DrawLine($red, 228, 400, 228, 400)
  $c.G.DrawLine($red, 228, 390, 400, 390)
  $c.G.DrawString($nV, $fontSm, $ink, 360, 320)
  $c.G.DrawString($nF, $fontSm, $ink, 340, 400)
  # 2 perpendicular: v right, F down
  $c.G.FillEllipse($ball, 640, 300, 56, 56)
  $c.G.DrawLine($blue, 700, 328, 850, 328)
  $c.G.DrawLine($red, 668, 360, 668, 520)
  $c.G.DrawString($nV, $fontSm, $ink, 790, 290)
  $c.G.DrawString($nF, $fontSm, $ink, 680, 480)
  # 3 oblique: v right, F down-right
  $c.G.FillEllipse($ball, 1060, 280, 56, 56)
  $c.G.DrawLine($blue, 1120, 308, 1260, 308)
  $c.G.DrawLine($red, 1088, 340, 1220, 500)
  $c.G.DrawString($nV, $fontSm, $ink, 1200, 270)
  $c.G.DrawString($nF, $fontSm, $ink, 1180, 460)
  return $c
}

$c = Draw-Three2 $true
$path = Join-Path $outDir 'net_force_three.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

$c = Draw-Three2 $false
$path = Join-Path $outDir 'net_force_three_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# mass vs weight
$c = New-Canvas
$c.G.DrawString((U 0xC9C8,0xB7C9) + ' / ' + (U 0xBB34,0xAC8C), $fontT, $ink, 560, 18)
CT $c.G $nEarth $fontT $ink 80 80 560
CT $c.G $nMoon $fontT $ink 760 80 560
$c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 200, 196), 2)), 700, 80, 700, 700)
$rock = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120, 120, 125))
$c.G.FillEllipse($rock, 300, 220, 120, 90)
$c.G.FillEllipse($rock, 980, 220, 120, 90)
$c.G.DrawLine($red, 360, 310, 360, 520)
$c.G.DrawLine($red, 1040, 310, 1040, 420)
$c.G.DrawString($nMass, $font, $ink, 280, 180)
$c.G.DrawString($nMass, $font, $ink, 960, 180)
$c.G.DrawString($nW, $font, $ink, 300, 540)
$c.G.DrawString($nWm, $font, $ink, 960, 450)
CT $c.G $nSame $font $muted 80 640 560
CT $c.G ((U 0xB2F9,0xAE40) + (U 0xC774) + ' ' + (U 0xC57D,0xD574,0xC9D0)) $font $muted 760 640 560
$path = Join-Path $outDir 'gravity_mass_weight.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"
