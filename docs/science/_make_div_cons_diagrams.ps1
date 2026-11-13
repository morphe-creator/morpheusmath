Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760
$nArrow = [char]0x2192

$font = New-Object System.Drawing.Font 'Malgun Gothic', 15
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 20
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 13
$fontBox = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 15

$nTitle = '5' + (U 0xACC4)
$nProk = U 0xC6D0,0xD575,0xC0DD,0xBB3C
$nProt = U 0xC6D0,0xC0DD,0xC0DD,0xBB3C
$nPlant = U 0xC2DD,0xBB3C
$nFung = U 0xADE0
$nAnim = U 0xB3D9,0xBB3C
$nNoNuc = (U 0xD575) + ' ' + (U 0xC5C6,0xC74C)
$nYesNuc = (U 0xD575) + ' ' + (U 0xC788,0xC74C)
$nOne = (U 0xD55C) + ' ' + (U 0xC138,0xD3EC)
$nMany = (U 0xB9CE,0xC740) + ' ' + (U 0xC138,0xD3EC)
$nBact = U 0xC138,0xADA4
$nAmoeba = U 0xC544,0xBA54,0xBC14
$nLight = (U 0xBE5B,0xC73C,0xB85C) + ' ' + (U 0xC9D3,0xB294,0xB2E4)
$nAbs = (U 0xBC16,0xC5D0,0xC11C) + ' ' + (U 0xD761,0xC218)
$nEat = U 0xBA39,0xB294,0xB2E4
$nSimple = (U 0xB2E8,0xC21C,0xD55C) + ' ' + (U 0xADF8,0xBB3C)
$nComplex = (U 0xBCF5,0xC7A1,0xD55C) + ' ' + (U 0xADF8,0xBB3C)
$nWeed = U 0xBB3C,0xD480
$nFish = U 0xBB3C,0xACE0,0xAE30
$nShrimp = U 0xC0C8,0xC6B0
$nBird = U 0xC0C8
$nFall = (U 0xD55C) + ' ' + (U 0xAC00,0xB2E5) + ' ' + (U 0xB04A,0xAE30,0xBA74) + ' ' + (U 0xBB34,0xB108,0xC9D0)
$nStay = (U 0xB2E4,0xB978) + ' ' + (U 0xAE38) + (U 0xC774) + ' ' + (U 0xB0A8,0xC74C)
$nCut = (U 0xB3C4,0xB85C,0xAC00) + ' ' + (U 0xC232) + (U 0xC744) + ' ' + (U 0xC790,0xB984)
$nJoin = (U 0xC0DD,0xD0DC) + ' ' + (U 0xD1B5,0xB85C)
$nJoinWhy = (U 0xB04A,0xAE34) + ' ' + (U 0xAE38) + (U 0xC744) + ' ' + (U 0xB2E4,0xC2DC) + ' ' + (U 0xC787,0xB294,0xB2E4)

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

function Draw-Box($g, [int]$x, [int]$y, [int]$bw, [int]$bh, $fill, $edge) {
  $g.FillRectangle((New-Object System.Drawing.SolidBrush $fill), $x, $y, $bw, $bh)
  $g.DrawRectangle((New-Object System.Drawing.Pen $edge, 3), $x, $y, $bw, $bh)
}

function Center-Text($g, [string]$text, $font, $brush, [int]$x, [int]$y, [int]$bw) {
  $sz = $g.MeasureString($text, $font)
  $g.DrawString($text, $font, $brush, ($x + ($bw - $sz.Width) / 2), $y)
}

function Draw-Num($g, [int]$x, [int]$y, [string]$n, $fill) {
  $g.FillEllipse([System.Drawing.Brushes]::White, $x - 15, $y - 15, 30, 30)
  $g.DrawEllipse((New-Object System.Drawing.Pen $fill.Color, 2.5), $x - 15, $y - 15, 30, 30)
  $g.DrawString($n, $script:fontNum, $fill, $x - 7, $y - 11)
}

function Draw-Node($g, [int]$x, [int]$y, [int]$nw, [int]$nh, $fill, $edge, [string]$text) {
  Draw-Box $g $x $y $nw $nh $fill $edge
  $sz = $g.MeasureString($text, $script:fontBox)
  $g.DrawString($text, $script:fontBox, $script:ink, ($x + ($nw - $sz.Width) / 2), ($y + ($nh - $sz.Height) / 2))
}

function Draw-Arr($g, [int]$x1, [int]$y1, [int]$x2, [int]$y2) {
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(90, 90, 90), 3)
  $g.DrawLine($pen, $x1, $y1, $x2, $y2)
}

# --- 5 kingdoms labeled ---
$c = New-Canvas
$c.G.DrawString($nTitle, $fontT, $ink, 640, 18)
$cards = @(
  @{ X = 30; Fill = [System.Drawing.Color]::FromArgb(255, 236, 179); Edge = [System.Drawing.Color]::FromArgb(200, 140, 40); T = $nProk; A = $nNoNuc; B = $nOne; C = $nBact },
  @{ X = 300; Fill = [System.Drawing.Color]::FromArgb(232, 244, 252); Edge = [System.Drawing.Color]::FromArgb(70, 130, 180); T = $nProt; A = $nYesNuc; B = $nOne; C = $nAmoeba },
  @{ X = 570; Fill = [System.Drawing.Color]::FromArgb(236, 248, 230); Edge = [System.Drawing.Color]::FromArgb(90, 140, 60); T = $nPlant; A = $nYesNuc; B = $nMany; C = $nLight },
  @{ X = 840; Fill = [System.Drawing.Color]::FromArgb(245, 236, 252); Edge = [System.Drawing.Color]::FromArgb(140, 90, 170); T = $nFung; A = $nYesNuc; B = $nMany; C = $nAbs },
  @{ X = 1110; Fill = [System.Drawing.Color]::FromArgb(255, 228, 220); Edge = [System.Drawing.Color]::FromArgb(180, 80, 70); T = $nAnim; A = $nYesNuc; B = $nMany; C = $nEat }
)
foreach ($card in $cards) {
  Draw-Box $c.G $card.X 90 250 520 $card.Fill $card.Edge
  Center-Text $c.G $card.T $fontT $ink $card.X 140 250
  Center-Text $c.G $card.A $font $ink $card.X 250 250
  Center-Text $c.G $card.B $font $ink $card.X 350 250
  Center-Text $c.G $card.C $fontBox $ink $card.X 470 250
}
$path = Join-Path $outDir 'diversity_5kingdoms.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- numbered 5 kingdoms ---
$c = New-Canvas
$c.G.DrawString($nTitle, $fontT, $ink, 640, 18)
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
$i = 1
foreach ($card in $cards) {
  Draw-Box $c.G $card.X 90 250 520 $card.Fill $card.Edge
  Draw-Num $c.G ($card.X + 125) 150 "$i" $blue
  Center-Text $c.G $card.A $font $ink $card.X 280 250
  Center-Text $c.G $card.B $font $ink $card.X 380 250
  Center-Text $c.G $card.C $fontBox $ink $card.X 490 250
  $i++
}
$path = Join-Path $outDir 'diversity_5kingdoms_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- food webs ---
$c = New-Canvas
$green = [System.Drawing.Color]::FromArgb(236, 248, 230)
$gEdge = [System.Drawing.Color]::FromArgb(90, 140, 60)
$blueF = [System.Drawing.Color]::FromArgb(232, 244, 252)
$bEdge = [System.Drawing.Color]::FromArgb(70, 130, 180)
$pink = [System.Drawing.Color]::FromArgb(255, 228, 220)
$pEdge = [System.Drawing.Color]::FromArgb(180, 80, 70)
$yellow = [System.Drawing.Color]::FromArgb(255, 236, 179)
$yEdge = [System.Drawing.Color]::FromArgb(200, 140, 40)

Center-Text $c.G $nSimple $fontT $ink 40 24 620
Center-Text $c.G $nComplex $fontT $ink 740 24 620
$c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 200, 196), 2)), 700, 80, 700, 700)

Draw-Node $c.G 240 160 220 70 $green $gEdge $nWeed
Draw-Node $c.G 240 420 220 70 $blueF $bEdge $nFish
Draw-Arr $c.G 350 230 350 420
$c.G.DrawString($nArrow, $fontT, $ink, 338, 310)
Center-Text $c.G $nFall $font $muted 40 560 620

Draw-Node $c.G 860 120 200 64 $green $gEdge $nWeed
Draw-Node $c.G 1120 260 200 64 $yellow $yEdge $nShrimp
Draw-Node $c.G 860 400 200 64 $blueF $bEdge $nFish
Draw-Node $c.G 1120 540 200 64 $pink $pEdge $nBird
Draw-Arr $c.G 1060 152 1120 280
Draw-Arr $c.G 960 184 960 400
Draw-Arr $c.G 1120 324 1060 420
Draw-Arr $c.G 1060 432 1120 540
Center-Text $c.G $nStay $font $muted 740 640 620

$path = Join-Path $outDir 'conservation_webs.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- corridor ---
$c = New-Canvas
Center-Text $c.G $nCut $fontT $ink 40 24 620
Center-Text $c.G $nJoin $fontT $ink 740 24 620
$c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 200, 196), 2)), 700, 80, 700, 700)

$forest = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120, 170, 90))
$road = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120, 120, 120))
$over = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90, 150, 70))

$c.G.FillRectangle($forest, 80, 140, 240, 420)
$c.G.FillRectangle($forest, 420, 140, 240, 420)
$c.G.FillRectangle($road, 320, 140, 100, 420)
Center-Text $c.G (U 0xC232) $font $ink 80 200 240
Center-Text $c.G (U 0xC232) $font $ink 420 200 240
Center-Text $c.G (U 0xB3C4,0xB85C) $fontSm $muted 320 330 100

$c.G.FillRectangle($forest, 780, 140, 240, 420)
$c.G.FillRectangle($forest, 1120, 140, 240, 420)
$c.G.FillRectangle($road, 1020, 140, 100, 420)
$c.G.FillRectangle($over, 980, 300, 180, 70)
Center-Text $c.G (U 0xC232) $font $ink 780 200 240
Center-Text $c.G (U 0xC232) $font $ink 1120 200 240
Center-Text $c.G $nJoin $fontSm $ink 980 318 180
Center-Text $c.G $nJoinWhy $font $muted 740 600 620

$path = Join-Path $outDir 'conservation_corridor.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"
