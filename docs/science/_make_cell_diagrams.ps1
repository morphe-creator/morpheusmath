Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 15
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 18
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 13
$fontNum = New-Object System.Drawing.Font 'Malgun Gothic', 14

$nAnimal = U 0xB3D9,0xBB3C,0x20,0xC138,0xD3EC
$nPlant = U 0xC2DD,0xBB3C,0x20,0xC138,0xD3EC
$nNuc = U 0xD575
$nMem = U 0xC138,0xD3EC,0xB9C9
$nCyt = U 0xC138,0xD3EC,0xC9C8
$nMit = U 0xB9C8,0xC774,0xD1A0,0xCF58,0xB4DC,0xB9AC,0xC544
$nWall = U 0xC138,0xD3EC,0xBCD1
$nChl = U 0xC5FD,0xB85D,0xCCB4
$nVac = U 0xC561,0xD3EC

function New-Canvas {
  $bmp = New-Object System.Drawing.Bitmap $script:w, $script:h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'ClearTypeGridFit'
  $g.Clear([System.Drawing.Color]::FromArgb(252, 252, 248))
  return @{ Bmp = $bmp; G = $g }
}

function Draw-Leader($g, [int]$x1, [int]$y1, [int]$x2, [int]$y2, [string]$text, $brush) {
  $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(70, 70, 70), 1.5)
  $g.DrawLine($pen, $x1, $y1, $x2, $y2)
  $g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 70, 70))), $x1 - 3, $y1 - 3, 6, 6)
  $g.DrawString($text, $script:font, $brush, $x2, $y2 - 12)
}

function Draw-Num($g, [int]$x, [int]$y, [string]$n, $fill) {
  $g.FillEllipse([System.Drawing.Brushes]::White, $x - 13, $y - 13, 26, 26)
  $ring = New-Object System.Drawing.Pen $fill.Color, 2.5
  $g.DrawEllipse($ring, $x - 13, $y - 13, 26, 26)
  $g.DrawString($n, $script:fontNum, $fill, $x - 7, $y - 11)
}

function Draw-Animal($g, [int]$ox, [int]$oy, [bool]$named) {
  $mem = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(70, 130, 180), 4)
  $fill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(232, 244, 252))
  $nucFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(210, 190, 230))
  $nucPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(120, 80, 160), 2)
  $mitFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(196, 140, 90))
  $ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
  $g.FillEllipse($fill, $ox + 70, $oy + 90, 420, 430)
  $g.DrawEllipse($mem, $ox + 70, $oy + 90, 420, 430)
  $g.FillEllipse($nucFill, $ox + 210, $oy + 230, 130, 120)
  $g.DrawEllipse($nucPen, $ox + 210, $oy + 230, 130, 120)
  $g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(150, 100, 180))), $ox + 255, $oy + 270, 36, 36)
  $g.FillEllipse($mitFill, $ox + 140, $oy + 180, 70, 36)
  $g.DrawEllipse((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(140, 80, 40), 1.5)), $ox + 140, $oy + 180, 70, 36)
  $g.FillEllipse($mitFill, $ox + 330, $oy + 390, 62, 32)
  $g.DrawEllipse((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(140, 80, 40), 1.5)), $ox + 330, $oy + 390, 62, 32)
  $g.DrawString($script:nAnimal, $script:fontT, $ink, $ox + 180, $oy + 28)
  if ($named) {
    Draw-Leader $g ($ox + 275) ($oy + 250) ($ox + 20) ($oy + 70) $script:nNuc $ink
    Draw-Leader $g ($ox + 90) ($oy + 220) ($ox + 8) ($oy + 160) $script:nMem $ink
    Draw-Leader $g ($ox + 175) ($oy + 198) ($ox + 8) ($oy + 520) $script:nMit $ink
    Draw-Leader $g ($ox + 400) ($oy + 250) ($ox + 500) ($oy + 70) $script:nCyt $ink
  } else {
    $blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
    Draw-Num $g ($ox + 275) ($oy + 250) '1' $blue
    Draw-Num $g ($ox + 80) ($oy + 300) '2' $blue
    Draw-Num $g ($ox + 175) ($oy + 198) '3' (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(170, 90, 40)))
    Draw-Num $g ($ox + 400) ($oy + 250) '4' (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 90, 70)))
  }
}

function Draw-Plant($g, [int]$ox, [int]$oy, [bool]$named) {
  $wallPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(90, 140, 60), 10)
  $mem = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(70, 130, 180), 3)
  $fill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(236, 248, 230))
  $vac = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(190, 220, 245))
  $chl = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 160, 70))
  $nucFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(210, 190, 230))
  $mitFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(196, 140, 90))
  $ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
  $g.FillRectangle($fill, $ox + 90, $oy + 90, 430, 450)
  $g.DrawRectangle($wallPen, $ox + 90, $oy + 90, 430, 450)
  $g.DrawRectangle($mem, $ox + 104, $oy + 104, 402, 422)
  $g.FillEllipse($vac, $ox + 200, $oy + 200, 250, 280)
  $g.FillEllipse($nucFill, $ox + 130, $oy + 150, 100, 90)
  $g.DrawEllipse((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(120, 80, 160), 2)), $ox + 130, $oy + 150, 100, 90)
  $g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(150, 100, 180))), $ox + 162, $oy + 178, 28, 28)
  $g.FillEllipse($chl, $ox + 360, $oy + 140, 72, 44)
  $g.FillEllipse($chl, $ox + 140, $oy + 430, 68, 40)
  $g.FillEllipse($chl, $ox + 400, $oy + 430, 64, 38)
  $g.FillEllipse($mitFill, $ox + 150, $oy + 320, 58, 28)
  $g.DrawString($script:nPlant, $script:fontT, $ink, $ox + 190, $oy + 28)
  if ($named) {
    Draw-Leader $g ($ox + 90) ($oy + 200) ($ox + 8) ($oy + 70) $script:nWall $ink
    Draw-Leader $g ($ox + 180) ($oy + 175) ($ox + 8) ($oy + 160) $script:nNuc $ink
    Draw-Leader $g ($ox + 325) ($oy + 280) ($ox + 8) ($oy + 540) $script:nVac $ink
    Draw-Leader $g ($ox + 396) ($oy + 162) ($ox + 530) ($oy + 70) $script:nChl $ink
    Draw-Leader $g ($ox + 179) ($oy + 334) ($ox + 530) ($oy + 540) $script:nMit $ink
    Draw-Leader $g ($ox + 104) ($oy + 250) ($ox + 530) ($oy + 250) $script:nMem $ink
    Draw-Leader $g ($ox + 160) ($oy + 400) ($ox + 530) ($oy + 400) $script:nCyt $ink
  } else {
    $blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 90, 170))
    $green = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(50, 130, 50))
    Draw-Num $g ($ox + 180) ($oy + 175) '1' $blue
    Draw-Num $g ($ox + 118) ($oy + 250) '2' $blue
    Draw-Num $g ($ox + 179) ($oy + 334) '3' (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(170, 90, 40)))
    Draw-Num $g ($ox + 160) ($oy + 400) '4' (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 90, 70)))
    Draw-Num $g ($ox + 90) ($oy + 200) '5' $green
    Draw-Num $g ($ox + 396) ($oy + 162) '6' $green
    Draw-Num $g ($ox + 325) ($oy + 280) '7' (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 110, 170)))
  }
}

$named = New-Canvas
Draw-Animal $named.G 20 20 $true
Draw-Plant $named.G 720 20 $true
$div = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(200, 200, 196), 2)
$named.G.DrawLine($div, 700, 40, 700, 720)
$pathN = Join-Path $outDir 'cell_animal_plant_labeled.png'
$named.Bmp.Save($pathN, [System.Drawing.Imaging.ImageFormat]::Png)
$named.G.Dispose(); $named.Bmp.Dispose()

$num = New-Canvas
Draw-Animal $num.G 20 20 $false
Draw-Plant $num.G 720 20 $false
$num.G.DrawLine($div, 700, 40, 700, 680)
$hint = (U 0xACF5,0xD1B5) + '  1 ' + $nNuc + '  2 ' + $nMem + '  3 ' + $nMit + '  4 ' + $nCyt + '     ' + (U 0xC2DD,0xBB3C) + '  5 ' + $nWall + '  6 ' + $nChl + '  7 ' + $nVac
# numbered quiz image must NOT include the answer key in a legend
$note = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(80, 80, 80))
$num.G.DrawString((U 0xC67C,0xCABD,0x20,0xB3D9,0xBB3C,0x20,0xC138,0xD3EC) + '    |    ' + (U 0xC624,0xB978,0xCABD,0x20,0xC2DD,0xBB3C,0x20,0xC138,0xD3EC), $fontSm, $note, 40, 720)
$pathQ = Join-Path $outDir 'cell_animal_plant_numbers.png'
$num.Bmp.Save($pathQ, [System.Drawing.Imaging.ImageFormat]::Png)
$num.G.Dispose(); $num.Bmp.Dispose()

Write-Output "wrote $pathN"
Write-Output "wrote $pathQ"
