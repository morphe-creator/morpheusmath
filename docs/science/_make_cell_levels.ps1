Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 18
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 22
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 15
$fontBox = New-Object System.Drawing.Font 'Malgun Gothic', 20

$nTitle = (U 0xAD6C,0xC131) + ' ' + (U 0xB2E8,0xACC4)
$nAnimal = U 0xB3D9,0xBB3C
$nPlant = U 0xC2DD,0xBB3C
$nCell = U 0xC138,0xD3EC
$nTis = U 0xC870,0xC9C1
$nOrg = U 0xAE30,0xAD00
$nSys = U 0xAE30,0xAD00,0xACC4
$nTisSys = U 0xC870,0xC9C1,0xACC4
$nBody = U 0xAC1C,0xCCB4
$nNote = (U 0xB2E8,0xC138,0xD3EC,0xB294) + ' ' + (U 0xC774) + ' ' + (U 0xC313,0xC784,0xC774) + ' ' + (U 0xC5C6,0xB2E4)
$nThree = (U 0xD45C,0xD53C) + ' · ' + (U 0xAE30,0xBCF8) + ' · ' + (U 0xAD00,0xB2E4,0xBC1C) + ' ' + $nTisSys

$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.TextRenderingHint = 'ClearTypeGridFit'
$g.Clear([System.Drawing.Color]::FromArgb(252, 252, 248))

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$muted = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 80, 80))
$div = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 200, 196), 2)

function Draw-Box($g, [int]$x, [int]$y, [int]$bw, [int]$bh, $fill, $edge, [string]$text, $font, $ink) {
  $brush = New-Object System.Drawing.SolidBrush $fill
  $pen = New-Object System.Drawing.Pen $edge, 3
  $g.FillRectangle($brush, $x, $y, $bw, $bh)
  $g.DrawRectangle($pen, $x, $y, $bw, $bh)
  $sz = $g.MeasureString($text, $font)
  $g.DrawString($text, $font, $ink, ($x + ($bw - $sz.Width) / 2), ($y + ($bh - $sz.Height) / 2))
}

function Draw-Arrow($g, [int]$x, [int]$y1, [int]$y2) {
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(90, 90, 90), 3)
  $g.DrawLine($pen, $x, $y1, $x, $y2 - 8)
  $g.FillPolygon((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90, 90, 90))), @(
    (New-Object System.Drawing.Point ($x - 7), ($y2 - 10)),
    (New-Object System.Drawing.Point ($x + 7), ($y2 - 10)),
    (New-Object System.Drawing.Point $x, $y2)
  ))
}

$g.DrawString($nTitle, $fontT, $ink, 610, 18)

# animal column
$ax = 160
$g.DrawString($nAnimal, $fontT, $ink, 330, 70)
$aFill = [System.Drawing.Color]::FromArgb(232, 244, 252)
$aEdge = [System.Drawing.Color]::FromArgb(70, 130, 180)
$hiA = [System.Drawing.Color]::FromArgb(255, 236, 179)
$hiAEdge = [System.Drawing.Color]::FromArgb(200, 140, 40)
$ys = @(120, 220, 320, 420, 520)
$aLabs = @($nCell, $nTis, $nOrg, $nSys, $nBody)
for ($i = 0; $i -lt 5; $i++) {
  $fill = $aFill
  $edge = $aEdge
  if ($i -eq 3) { $fill = $hiA; $edge = $hiAEdge }
  Draw-Box $g $ax $ys[$i] 380 72 $fill $edge $aLabs[$i] $fontBox $ink
  if ($i -lt 4) { Draw-Arrow $g ($ax + 190) ($ys[$i] + 72) $ys[$i + 1] }
}

# plant column
$px = 820
$g.DrawString($nPlant, $fontT, $ink, 990, 70)
$pFill = [System.Drawing.Color]::FromArgb(236, 248, 230)
$pEdge = [System.Drawing.Color]::FromArgb(90, 140, 60)
$hiP = [System.Drawing.Color]::FromArgb(255, 236, 179)
$hiPEdge = [System.Drawing.Color]::FromArgb(200, 140, 40)
$pLabs = @($nCell, $nTis, $nTisSys, $nOrg, $nBody)
for ($i = 0; $i -lt 5; $i++) {
  $fill = $pFill
  $edge = $pEdge
  if ($i -eq 2) { $fill = $hiP; $edge = $hiPEdge }
  Draw-Box $g $px $ys[$i] 380 72 $fill $edge $pLabs[$i] $fontBox $ink
  if ($i -lt 4) { Draw-Arrow $g ($px + 190) ($ys[$i] + 72) $ys[$i + 1] }
}

$g.DrawLine($div, 700, 90, 700, 620)
$g.DrawString($nThree, $fontSm, $muted, 850, 610)
$g.DrawString($nNote, $font, $muted, 500, 690)

$path = Join-Path $outDir 'cell_levels.png'
$bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Output "wrote $path"
