Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 13
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$muted = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 80, 80))
$numFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))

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
function Draw-Num($g, [int]$x, [int]$y, [string]$n) {
  $g.FillEllipse([System.Drawing.Brushes]::White, $x - 16, $y - 16, 32, 32)
  $g.DrawEllipse((New-Object System.Drawing.Pen $script:numFill.Color, 2.5), $x - 16, $y - 16, 32, 32)
  $g.DrawString($n, $script:fontNum, $script:numFill, $x - 8, $y - 12)
}

$nNail = U 0xBABB
$nBoard = U 0xB110,0xBE68,0xC9C0
$nHigh = (U 0xC555,0xB825) + ' ' + (U 0xD07C)
$nLow = (U 0xC555,0xB825) + ' ' + (U 0xC791,0xC74C)
$nSameF = (U 0xAC19,0xC740) + ' ' + (U 0xD798)
$nTerr = U 0xC9C0,0xAD6C,0xD615
$nJov = U 0xBAA9,0xC131,0xD615
$nRock = (U 0xC218,0xAE08,0xC9C0,0xD654) + '  ' + (U 0xAC00,0xAE5D,0xACE0) + ' ' + (U 0xC791,0xC74C) + ' ' + (U 0xBC14,0xC704)
$nGas = (U 0xBAA9,0xD1A0,0xCC9C,0xD574) + '  ' + (U 0xBA40,0xACE0) + ' ' + (U 0xD07C) + ' ' + (U 0xAE30,0xCCB4)
$nSun = U 0xD0DC,0xC591
$nEarth = U 0xC9C0,0xAD6C
$nMoon = U 0xB2EC
$nNew = U 0xC0AD
$nFQ = U 0xC0C1,0xD604
$nFull = U 0xB9DD
$nLQ = U 0xD558,0xD604
$nSolar = U 0xC77C,0xC2DD
$nLunar = U 0xC6D4,0xC2DD
$nSME = (U 0xD0DC,0xC591) + '-' + (U 0xB2EC) + '-' + (U 0xC9C0,0xAD6C)
$nSEM = (U 0xD0DC,0xC591) + '-' + (U 0xC9C0,0xAD6C) + '-' + (U 0xB2EC)

# --- pressure nail vs board ---
$c = New-Canvas
$c.G.DrawString($nSameF, $fontT, $ink, 580, 18)
$red = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 50, 40), 6)
$red.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$wood = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 130, 70))
$gray = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120, 120, 125))
$c.G.FillRectangle($wood, 80, 520, 540, 80)
$c.G.FillRectangle($wood, 780, 520, 540, 80)
$c.G.FillRectangle($gray, 330, 280, 28, 240)
$c.G.FillPolygon($gray, @(
  (New-Object System.Drawing.Point 330, 520),
  (New-Object System.Drawing.Point 358, 520),
  (New-Object System.Drawing.Point 344, 580)
))
$c.G.FillRectangle($gray, 860, 340, 380, 180)
$c.G.DrawLine($red, 344, 160, 344, 270)
$c.G.DrawLine($red, 1050, 160, 1050, 330)
CT $c.G $nNail $fontT $ink 80 90 540
CT $c.G $nBoard $fontT $ink 780 90 540
CT $c.G $nHigh $font $muted 80 640 540
CT $c.G $nLow $font $muted 780 640 540
$path = Join-Path $outDir 'pressure_area.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

$c = New-Canvas
$c.G.DrawString($nSameF, $fontT, $ink, 580, 18)
$c.G.FillRectangle($wood, 80, 520, 540, 80)
$c.G.FillRectangle($wood, 780, 520, 540, 80)
$c.G.FillRectangle($gray, 330, 280, 28, 240)
$c.G.FillPolygon($gray, @(
  (New-Object System.Drawing.Point 330, 520),
  (New-Object System.Drawing.Point 358, 520),
  (New-Object System.Drawing.Point 344, 580)
))
$c.G.FillRectangle($gray, 860, 340, 380, 180)
$c.G.DrawLine($red, 344, 160, 344, 270)
$c.G.DrawLine($red, 1050, 160, 1050, 330)
Draw-Num $c.G 344 220 '1'
Draw-Num $c.G 1050 240 '2'
CT $c.G $nHigh $font $muted 80 640 540
CT $c.G $nLow $font $muted 780 640 540
$path = Join-Path $outDir 'pressure_area_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- planet types ---
$c = New-Canvas
$c.G.DrawString((U 0xC9C0,0xAD6C,0xD615) + ' / ' + (U 0xBAA9,0xC131,0xD615), $fontT, $ink, 520, 18)
$c.G.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(232, 220, 200))), 80, 90, 560, 580)
$c.G.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(160, 110, 70), 3)), 80, 90, 560, 580)
$c.G.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(220, 232, 245))), 760, 90, 560, 580)
$c.G.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(70, 110, 170), 3)), 760, 90, 560, 580)
CT $c.G $nTerr $fontT $ink 80 120 560
CT $c.G $nJov $fontT $ink 760 120 560
CT $c.G $nRock $font $ink 80 280 560
CT $c.G $nGas $font $ink 760 280 560
$rockB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(160, 120, 80))
$gasB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 200, 230))
$c.G.FillEllipse($rockB, 280, 400, 90, 90)
$c.G.FillEllipse($rockB, 400, 420, 70, 70)
$c.G.FillEllipse($gasB, 900, 380, 160, 160)
$c.G.FillEllipse($gasB, 1100, 410, 130, 130)
$path = Join-Path $outDir 'planet_types.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- moon phases ---
function Draw-Phases($named) {
  $c = New-Canvas
  $c.G.DrawString((U 0xB2EC) + (U 0xC758) + ' ' + (U 0xC704,0xC0C1), $fontT, $ink, 580, 16)
  $sunB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 200, 50))
  $earthB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 130, 180))
  $dark = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 50, 55))
  $lit = [System.Drawing.Brushes]::White
  $c.G.FillEllipse($sunB, 40, 300, 140, 140)
  $c.G.DrawString($nSun, $font, $ink, 70, 260)
  $cx, $cy = 780, 380
  $c.G.FillEllipse($earthB, ($cx - 50), ($cy - 50), 100, 100)
  $c.G.DrawString($nEarth, $font, $ink, ($cx - 30), ($cy - 80))
  # moons: new left, FQ top, full right, LQ bottom
  $moons = @(
    @{ X = 430; Y = 350; Lit = 'none'; Lab = $nNew; N = '1' },
    @{ X = 750; Y = 120; Lit = 'right'; Lab = $nFQ; N = '2' },
    @{ X = 1080; Y = 350; Lit = 'all'; Lab = $nFull; N = '3' },
    @{ X = 750; Y = 580; Lit = 'left'; Lab = $nLQ; N = '4' }
  )
  foreach ($m in $moons) {
    $c.G.FillEllipse($dark, $m.X, $m.Y, 70, 70)
    if ($m.Lit -eq 'all') { $c.G.FillEllipse($lit, $m.X, $m.Y, 70, 70) }
    if ($m.Lit -eq 'right') { $c.G.FillPie($lit, $m.X, $m.Y, 70, 70, 270, 180) }
    if ($m.Lit -eq 'left') { $c.G.FillPie($lit, $m.X, $m.Y, 70, 70, 90, 180) }
    if ($named) {
      $c.G.DrawString($m.Lab, $font, $ink, ($m.X + 8), ($m.Y + 76))
    } else {
      Draw-Num $c.G ($m.X + 35) ($m.Y - 18) $m.N
    }
  }
  return $c
}
$c = Draw-Phases $true
$path = Join-Path $outDir 'moon_phases.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"
$c = Draw-Phases $false
$path = Join-Path $outDir 'moon_phases_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- eclipses ---
function Draw-Ecl($named) {
  $c = New-Canvas
  $c.G.DrawString((U 0xC77C,0xC2DD) + ' / ' + (U 0xC6D4,0xC2DD), $fontT, $ink, 560, 16)
  $sunB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 200, 50))
  $earthB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 130, 180))
  $moonB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 180, 185))
  $c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 200, 196), 2)), 700, 80, 700, 700)
  if ($named) {
    CT $c.G $nSolar $fontT $ink 40 70 640
    CT $c.G $nLunar $fontT $ink 720 70 640
    CT $c.G $nSME $font $muted 40 640 640
    CT $c.G $nSEM $font $muted 720 640 640
  } else {
    Draw-Num $c.G 360 100 '1'
    Draw-Num $c.G 1060 100 '2'
  }
  # solar: sun moon earth
  $c.G.FillEllipse($sunB, 80, 300, 120, 120)
  $c.G.FillEllipse($moonB, 280, 335, 50, 50)
  $c.G.FillEllipse($earthB, 430, 310, 100, 100)
  $c.G.DrawString($nSun, $fontSm, $ink, 110, 260)
  $c.G.DrawString($nMoon, $fontSm, $ink, 285, 300)
  $c.G.DrawString($nEarth, $fontSm, $ink, 450, 270)
  # lunar: sun earth moon
  $c.G.FillEllipse($sunB, 760, 300, 120, 120)
  $c.G.FillEllipse($earthB, 1000, 310, 100, 100)
  $c.G.FillEllipse($moonB, 1220, 335, 50, 50)
  $c.G.DrawString($nSun, $fontSm, $ink, 790, 260)
  $c.G.DrawString($nEarth, $fontSm, $ink, 1020, 270)
  $c.G.DrawString($nMoon, $fontSm, $ink, 1220, 300)
  return $c
}
$c = Draw-Ecl $true
$path = Join-Path $outDir 'eclipse_align.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"
$c = Draw-Ecl $false
$path = Join-Path $outDir 'eclipse_align_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"
