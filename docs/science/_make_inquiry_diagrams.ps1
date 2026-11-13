Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 22
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 14
$fontBox = New-Object System.Drawing.Font 'Malgun Gothic', 18
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 16

$nEijk = (U 0xC5D0,0xC774,0xD06C,0xB9CC) + ' ' + (U 0xC2E4,0xD5D8)
$nVars = $nEijk + (U 0xC758) + ' ' + (U 0xBCC0,0xC778)
$nInd = (U 0xB3C5,0xB9BD) + '(' + (U 0xC870,0xC791) + ')'
$nDep = U 0xC885,0xC18D
$nCtl = U 0xD1B5,0xC81C
$nIndJob = (U 0xC77C,0xBCE8,0xB7EC) + ' ' + (U 0xBC14,0xAFBC,0xB2E4)
$nDepJob = (U 0xB530,0xB77C,0xC11C) + ' ' + (U 0xC7AC,0xB294) + ' ' + (U 0xAC83)
$nCtlJob = (U 0xAC19,0xAC8C) + ' ' + (U 0xB460)
$nFood = (U 0xBA39,0xC774) + '  (' + (U 0xD604,0xBBF8) + ' / ' + (U 0xBC31,0xBBF8) + ')'
$nSick = (U 0xAC01,0xAE30,0xBCD1) + (U 0xC5D0) + ' ' + (U 0xAC78,0xB838,0xB294,0xC9C0)
$nSame = (U 0xC9D1) + ', ' + (U 0xBB3C) + ', ' + (U 0xB2ED) + (U 0xC758) + ' ' + (U 0xC0C1,0xD0DC)
$nBrown = (U 0xD604,0xBBF8) + ' ' + (U 0xBB34,0xB9AC)
$nWhite = (U 0xBC31,0xBBF8) + ' ' + (U 0xBB34,0xB9AC)
$nHealth = U 0xAC74,0xAC15
$nBeriberi = U 0xAC01,0xAE30,0xBCD1
$nBase = (U 0xBE44,0xAD50) + (U 0xC758) + ' ' + (U 0xAE30,0xC900)
$nBad = (U 0xC798,0xBABB,0xB41C) + ' ' + (U 0xC124,0xACC4)
$nGood = (U 0xC54C,0xB9DE,0xC740) + ' ' + (U 0xC124,0xACC4)
$nArrow = [char]0x2192
$nBadWhy = (U 0xBA39,0xC774,0xC640) + ' ' + (U 0xC628,0xB3C4) + (U 0xB97C) + ' ' + (U 0xAC19,0xC774) + ' ' + (U 0xBC14,0xAFB8) + '  ' + $nArrow + '  ' + (U 0xC6D0,0xC778) + (U 0xC744) + ' ' + (U 0xAC00,0xB9B4) + ' ' + (U 0xC218) + ' ' + (U 0xC5C6,0xB2E4)
$nGoodWhy = (U 0xBA39,0xC774,0xB9CC) + ' ' + (U 0xB2E4,0xB974,0xACE0) + ',  ' + (U 0xC9D1) + ', ' + (U 0xBB3C) + ' ' + (U 0xAC19,0xC74C)
$nWarm = (U 0xD604,0xBBF8) + ' + ' + (U 0xB530,0xB73B,0xD55C) + ' ' + (U 0xC9D1)
$nCool = (U 0xBC31,0xBBF8) + ' + ' + (U 0xBCF4,0xD1B5) + ' ' + (U 0xC9D1)
$nOnlyB = (U 0xD604,0xBBF8) + '  /  ' + (U 0xC9D1) + ', ' + (U 0xBB3C) + ' ' + (U 0xAC19,0xC74C)
$nOnlyW = (U 0xBC31,0xBBF8) + '  /  ' + (U 0xC9D1) + ', ' + (U 0xBB3C) + ' ' + (U 0xAC19,0xC74C)
$nTwo = (U 0xB450) + ' ' + (U 0xBB34,0xB9AC,0xB85C) + ' ' + (U 0xB098,0xB214)
$nNote = (U 0xC67C,0xCABD) + ' ' + $nBrown + '    |    ' + (U 0xC624,0xB978,0xCABD) + ' ' + $nWhite

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$muted = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 80, 80))
$white = [System.Drawing.Brushes]::White

function New-Canvas {
  $bmp = New-Object System.Drawing.Bitmap $script:w, $script:h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'ClearTypeGridFit'
  $g.Clear([System.Drawing.Color]::FromArgb(252, 252, 248))
  return @{ Bmp = $bmp; G = $g }
}

function Draw-RoundBox($g, [int]$x, [int]$y, [int]$bw, [int]$bh, $fill, $edge) {
  $brush = New-Object System.Drawing.SolidBrush $fill
  $pen = New-Object System.Drawing.Pen $edge, 3
  $g.FillRectangle($brush, $x, $y, $bw, $bh)
  $g.DrawRectangle($pen, $x, $y, $bw, $bh)
}

function Draw-Num($g, [int]$x, [int]$y, [string]$n, $fill) {
  $g.FillEllipse([System.Drawing.Brushes]::White, $x - 16, $y - 16, 32, 32)
  $ring = New-Object System.Drawing.Pen $fill.Color, 2.5
  $g.DrawEllipse($ring, $x - 16, $y - 16, 32, 32)
  $g.DrawString($n, $script:fontNum, $fill, $x - 8, $y - 12)
}

function Center-Text($g, [string]$text, $font, $brush, [int]$x, [int]$y, [int]$bw) {
  $sz = $g.MeasureString($text, $font)
  $g.DrawString($text, $font, $brush, ($x + ($bw - $sz.Width) / 2), $y)
}

# --- labeled variable cards ---
$c = New-Canvas
$c.G.DrawString($nVars, $fontT, $ink, 480, 24)
$cards = @(
  @{ X = 60; Fill = [System.Drawing.Color]::FromArgb(255, 236, 179); Edge = [System.Drawing.Color]::FromArgb(200, 140, 40); T = $nInd; J = $nIndJob; V = $nFood },
  @{ X = 500; Fill = [System.Drawing.Color]::FromArgb(232, 244, 252); Edge = [System.Drawing.Color]::FromArgb(70, 130, 180); T = $nDep; J = $nDepJob; V = $nSick },
  @{ X = 940; Fill = [System.Drawing.Color]::FromArgb(236, 248, 230); Edge = [System.Drawing.Color]::FromArgb(90, 140, 60); T = $nCtl; J = $nCtlJob; V = $nSame }
)
foreach ($card in $cards) {
  Draw-RoundBox $c.G $card.X 110 400 280 $card.Fill $card.Edge
  Center-Text $c.G $card.T $fontT $ink $card.X 150 400
  Center-Text $c.G $card.J $font $muted $card.X 220 400
  Center-Text $c.G $card.V $fontBox $ink $card.X 300 400
}
Draw-RoundBox $c.G 160 460 1080 220 ([System.Drawing.Color]::FromArgb(248, 248, 244)) ([System.Drawing.Color]::FromArgb(180, 180, 176))
Center-Text $c.G $nEijk $fontT $ink 160 480 1080
Center-Text $c.G ($nBrown + '  ' + $nArrow + '  ' + $nHealth + '           ' + $nWhite + '  ' + $nArrow + '  ' + $nBeriberi) $fontBox $ink 160 560 1080
Center-Text $c.G ($nWhite + ' = ' + $nBase) $font $muted 160 630 1080
$path = Join-Path $outDir 'inquiry_vars.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- two groups ---
$c = New-Canvas
$c.G.DrawString($nEijk, $fontT, $ink, 560, 24)
Draw-RoundBox $c.G 80 100 560 520 ([System.Drawing.Color]::FromArgb(236, 248, 230)) ([System.Drawing.Color]::FromArgb(90, 140, 60))
Draw-RoundBox $c.G 760 100 560 520 ([System.Drawing.Color]::FromArgb(255, 236, 179)) ([System.Drawing.Color]::FromArgb(200, 140, 40))
Center-Text $c.G $nBrown $fontT $ink 80 130 560
Center-Text $c.G $nWhite $fontT $ink 760 130 560
$c.G.DrawString((U 0xBA39,0xC774) + ' : ' + (U 0xD604,0xBBF8), $fontBox, $ink, 160, 230)
$c.G.DrawString((U 0xC9D1) + ', ' + (U 0xBB3C) + ' : ' + (U 0xAC19,0xC74C), $fontBox, $ink, 160, 300)
$c.G.DrawString((U 0xAC01,0xAE30,0xBCD1) + ' : ' + (U 0xC548) + ' ' + (U 0xAC78,0xB9BC), $fontBox, $ink, 160, 430)
$c.G.DrawString((U 0xBA39,0xC774) + ' : ' + (U 0xBC31,0xBBF8), $fontBox, $ink, 840, 230)
$c.G.DrawString((U 0xC9D1) + ', ' + (U 0xBB3C) + ' : ' + (U 0xAC19,0xC74C), $fontBox, $ink, 840, 300)
$c.G.DrawString((U 0xAC01,0xAE30,0xBCD1) + ' : ' + (U 0xAC78,0xB9BC), $fontBox, $ink, 840, 430)
Center-Text $c.G $nBase $font $muted 760 540 560
$div = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 200, 196), 2)
$c.G.DrawLine($div, 700, 120, 700, 600)
$path = Join-Path $outDir 'inquiry_groups.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- mixed vs good design ---
$c = New-Canvas
$c.G.DrawString((U 0xD55C) + ' ' + (U 0xAC00,0xC9C0) + (U 0xB9CC) + ' ' + (U 0xBC14,0xAFB8,0xB294) + ' ' + (U 0xC774,0xC720), $fontT, $ink, 430, 24)
Draw-RoundBox $c.G 50 100 620 560 ([System.Drawing.Color]::FromArgb(255, 228, 228)) ([System.Drawing.Color]::FromArgb(180, 70, 70))
Draw-RoundBox $c.G 730 100 620 560 ([System.Drawing.Color]::FromArgb(236, 248, 230)) ([System.Drawing.Color]::FromArgb(90, 140, 60))
Center-Text $c.G $nBad $fontT $ink 50 130 620
Center-Text $c.G $nGood $fontT $ink 730 130 620
Center-Text $c.G $nWarm $fontBox $ink 50 250 620
Center-Text $c.G $nCool $fontBox $ink 50 330 620
Center-Text $c.G $nBadWhy $fontSm $ink 50 460 620
Center-Text $c.G $nOnlyB $fontBox $ink 730 250 620
Center-Text $c.G $nOnlyW $fontBox $ink 730 330 620
Center-Text $c.G $nGoodWhy $fontSm $ink 730 460 620
$path = Join-Path $outDir 'inquiry_mixed.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"

# --- numbered quiz table (no answer legend) ---
$c = New-Canvas
$c.G.DrawString($nEijk, $fontT, $ink, 560, 20)
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
$rows = @(
  @{ Y = 110; N = '1'; T = $nFood },
  @{ Y = 250; N = '2'; T = $nSick },
  @{ Y = 390; N = '3'; T = $nSame },
  @{ Y = 530; N = '4'; T = $nTwo }
)
foreach ($row in $rows) {
  Draw-RoundBox $c.G 180 $row.Y 1040 110 ([System.Drawing.Color]::FromArgb(248, 248, 244)) ([System.Drawing.Color]::FromArgb(160, 160, 156))
  Draw-Num $c.G 240 ($row.Y + 55) $row.N $blue
  $c.G.DrawString($row.T, $fontBox, $ink, 300, ($row.Y + 38))
}
$path = Join-Path $outDir 'inquiry_numbers.png'
$c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$c.G.Dispose(); $c.Bmp.Dispose()
Write-Output "wrote $path"
