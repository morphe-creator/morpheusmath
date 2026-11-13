Add-Type -AssemblyName System.Drawing

function U([int[]]$codes) { -join ($codes | ForEach-Object { [char]$_ }) }

$outDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$w, $h = 1400, 760

$font = New-Object System.Drawing.Font 'Malgun Gothic', 16
$fontT = New-Object System.Drawing.Font 'Malgun Gothic', 22
$fontSm = New-Object System.Drawing.Font 'Malgun Gothic', 14
$fontB = New-Object System.Drawing.Font 'Malgun Gothic', 18

$nStart = U 0xC2DC,0xC791
$nEnd = U 0xB05D
$nLen = U 0xAE38,0xC774
$nDir = U 0xBC29,0xD5A5
$nForce = U 0xD798
$nGrav = U 0xC911,0xB825
$nGround = (U 0xC9C0,0xBA74,0xC774) + ' ' + (U 0xBBF8,0xB294) + ' ' + $nForce
$nEarth = (U 0xC9C0,0xAD6C) + ' ' + (U 0xC911,0xC2EC)
$nStand = (U 0xBC14,0xB2E5) + ' ' + (U 0xC788,0xC74C)
$nFall = (U 0xBC14,0xB2E5) + (U 0xC774) + ' ' + (U 0xC5C6,0xC74C)
$nDrop = U 0xB5A8,0xC5B4,0xC9D0
$nMany = (U 0xD55C) + ' ' + (U 0xBB3C,0xCCB4) + (U 0xC5D0) + ' ' + (U 0xC5EC,0xB7EC) + ' ' + $nForce
$nJoin = (U 0xC2DC,0xC791) + (U 0xACFC) + ' ' + (U 0xB05D) + (U 0xC744) + ' ' + (U 0xC774,0xC73C,0xBA74)
$nLeft = (U 0xB0A8,0xB294) + ' ' + $nForce
$nBox = U 0xC0C1,0xC790
$nRight = U 0xC624,0xB978,0xCABD
$nLeftD = U 0xC67C,0xCABD
$nSameL = (U 0xAE38,0xC774) + ' ' + (U 0xAC19,0xC74C)

$ink = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 40, 40))
$muted = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90, 90, 90))
$redB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(180, 50, 40))
$blueB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40, 90, 170))
$greenB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(30, 120, 70))
$goldB = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(170, 120, 20))
$skin = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(232, 196, 160))
$shirt = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90, 140, 190))
$groundFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(196, 168, 120))
$boxFill = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(236, 214, 170))
$cream = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(245, 248, 252))
$cream2 = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 246, 220))

function New-Canvas {
  $bmp = New-Object System.Drawing.Bitmap $script:w, $script:h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'ClearTypeGridFit'
  $g.Clear([System.Drawing.Color]::FromArgb(252, 252, 248))
  return @{ Bmp = $bmp; G = $g }
}

function Save-Fig($c, $name) {
  $path = Join-Path $outDir $name
  $c.Bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $c.G.Dispose(); $c.Bmp.Dispose()
  Write-Output "wrote $path"
}

function New-ArrowPen([System.Drawing.Color]$color, [int]$width) {
  $p = New-Object System.Drawing.Pen $color, $width
  $p.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $p.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
  return $p
}

function Draw-Vec($g, $x1, $y1, $x2, $y2, [System.Drawing.Color]$color, [int]$width) {
  $p = New-ArrowPen $color $width
  $g.DrawLine($p, [int]$x1, [int]$y1, [int]$x2, [int]$y2)
  $p.Dispose()
}

function Draw-Panel($g, $x, $y, $bw, $bh, $fill) {
  $g.FillRectangle($fill, $x, $y, $bw, $bh)
  $g.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 180, 170), 2)), $x, $y, $bw, $bh)
}

function Draw-Box($g, $x, $y, $s) {
  $g.FillRectangle($script:boxFill, $x, $y, $s, $s)
  $g.DrawRectangle((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(120, 90, 50), 3)), $x, $y, $s, $s)
  $sz = $g.MeasureString($script:nBox, $script:fontSm)
  $g.DrawString($script:nBox, $script:fontSm, $script:ink, ($x + ($s - $sz.Width) / 2), ($y + ($s - $sz.Height) / 2))
}

function Draw-Person($g, $cx, $cy) {
  $g.FillEllipse($script:skin, $cx - 22, $cy - 118, 44, 44)
  $g.FillRectangle($script:shirt, $cx - 20, $cy - 72, 40, 58)
  $body = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(50, 50, 50), 5)
  $g.DrawLine($body, $cx, $cy - 14, $cx - 22, $cy + 62)
  $g.DrawLine($body, $cx, $cy - 14, $cx + 22, $cy + 62)
  $g.DrawLine($body, $cx, $cy - 58, $cx - 34, $cy - 8)
  $g.DrawLine($body, $cx, $cy - 58, $cx + 34, $cy - 8)
  $body.Dispose()
}

# 1. one arrow
$c = New-Canvas
Draw-Box $c.G 560 280 180
Draw-Vec $c.G 740 370 1120 370 ([System.Drawing.Color]::FromArgb(180, 50, 40)) 8
$c.G.FillEllipse($redB, 732, 362, 16, 16)
$c.G.DrawString($nStart, $fontB, $ink, 700, 400)
$c.G.DrawString($nEnd, $fontB, $ink, 1060, 400)
$c.G.DrawString($nDir, $font, $muted, 1080, 300)
Save-Fig $c 'arrow_one.png'

# 2. length = size
$c = New-Canvas
Draw-Box $c.G 280 200 140
Draw-Vec $c.G 350 340 350 460 ([System.Drawing.Color]::FromArgb(180, 50, 40)) 7
$c.G.DrawString('3', $fontT, $redB, 370, 380)
Draw-Box $c.G 900 200 140
Draw-Vec $c.G 970 340 970 580 ([System.Drawing.Color]::FromArgb(180, 50, 40)) 7
$c.G.DrawString('6', $fontT, $redB, 990, 440)
$c.G.DrawString($nLen, $fontT, $ink, 640, 40)
Save-Fig $c 'arrow_length.png'

# 3. direction
$c = New-Canvas
Draw-Box $c.G 250 300 160
Draw-Vec $c.G 250 380 80 380 ([System.Drawing.Color]::FromArgb(40, 90, 170)) 8
$c.G.DrawString($nLeftD, $fontB, $blueB, 90, 410)
Draw-Box $c.G 900 300 160
Draw-Vec $c.G 1060 380 1230 380 ([System.Drawing.Color]::FromArgb(180, 50, 40)) 8
$c.G.DrawString($nRight, $fontB, $redB, 1080, 410)
$c.G.DrawString($nSameL, $fontT, $ink, 560, 40)
$c.G.DrawString($nDir, $fontT, $ink, 620, 90)
Save-Fig $c 'arrow_dir.png'

# 4. gravity vs ground — equal-length opposite arrows beside the person
$c = New-Canvas
Draw-Panel $c.G 40 70 640 640 $cream
Draw-Panel $c.G 720 70 640 640 $cream2
$c.G.DrawString($nStand, $fontT, $ink, 250, 90)
$c.G.DrawString($nFall, $fontT, $ink, 930, 90)
$gx = 300; $gy = 400
Draw-Person $c.G $gx $gy
$c.G.FillRectangle($groundFill, 80, 470, 560, 80)
$c.G.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(120, 90, 40), 3)), 80, 470, 640, 470)
$eq = 180
Draw-Vec $c.G ($gx + 70) ($gy - 50) ($gx + 70) ($gy - 50 + $eq) ([System.Drawing.Color]::FromArgb(180, 50, 40)) 7
Draw-Vec $c.G ($gx - 70) ($gy + 60) ($gx - 70) ($gy + 60 - $eq) ([System.Drawing.Color]::FromArgb(40, 90, 170)) 7
$c.G.DrawString($nGrav, $font, $redB, 390, 430)
$c.G.DrawString($nEarth, $fontSm, $redB, 390, 458)
$c.G.DrawString($nGround, $font, $blueB, 80, 240)
$fx = 1040; $fy = 300
Draw-Person $c.G $fx $fy
Draw-Vec $c.G ($fx + 70) ($fy - 50) ($fx + 70) ($fy - 50 + $eq) ([System.Drawing.Color]::FromArgb(180, 50, 40)) 7
$c.G.DrawString($nGrav, $font, $redB, 1120, 360)
$c.G.DrawString($nEarth, $fontSm, $redB, 1120, 388)
$c.G.DrawString($nDrop, $fontT, $redB, 980, 560)
$dash = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(180, 50, 40), 2)
$dash.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
$c.G.DrawLine($dash, ($fx + 70), ($fy - 50 + $eq), ($fx + 70), 620)
$dash.Dispose()
Save-Fig $c 'arrow_gravity_ground.png'

# 5. many arrows + tip-to-tail
$c = New-Canvas
Draw-Panel $c.G 30 70 660 650 $cream
Draw-Panel $c.G 710 70 660 650 $cream2
$c.G.DrawString($nMany, $fontT, $ink, 140, 90)
$c.G.DrawString($nJoin, $fontT, $ink, 800, 90)
$bx = 280; $by = 340
Draw-Box $c.G $bx $by 140
$cx = $bx + 70; $cy = $by + 70
$redC = [System.Drawing.Color]::FromArgb(180, 50, 40)
$blueC = [System.Drawing.Color]::FromArgb(40, 90, 170)
$greenC = [System.Drawing.Color]::FromArgb(30, 120, 70)
$goldC = [System.Drawing.Color]::FromArgb(170, 120, 20)
Draw-Vec $c.G $cx $cy ($cx + 220) $cy $redC 6
Draw-Vec $c.G $cx $cy $cx ($cy - 160) $blueC 6
Draw-Vec $c.G $cx $cy ($cx + 140) ($cy + 140) $greenC 6
$c.G.DrawString('1', $fontB, $redB, ($cx + 180), ($cy - 40))
$c.G.DrawString('2', $fontB, $blueB, ($cx + 16), ($cy - 150))
$c.G.DrawString('3', $fontB, $greenB, ($cx + 150), ($cy + 110))
# tip to tail on the right
$sx = 820; $sy = 520
$p1x = $sx + 220; $p1y = $sy
$p2x = $p1x; $p2y = $p1y - 160
$p3x = $p2x + 140; $p3y = $p2y + 140
Draw-Vec $c.G $sx $sy $p1x $p1y $redC 6
Draw-Vec $c.G $p1x $p1y $p2x $p2y $blueC 6
Draw-Vec $c.G $p2x $p2y $p3x $p3y $greenC 6
$dashR = New-Object System.Drawing.Pen $goldC, 7
$dashR.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
$dashR.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$c.G.DrawLine($dashR, $sx, $sy, $p3x, $p3y)
$dashR.Dispose()
$c.G.DrawString('1', $fontB, $redB, ($sx + 90), ($sy + 12))
$c.G.DrawString('2', $fontB, $blueB, ($p1x + 12), ($p1y - 90))
$c.G.DrawString('3', $fontB, $greenB, ($p2x + 70), ($p2y + 80))
$c.G.DrawString($nLeft, $fontT, $goldB, 980, 620)
Save-Fig $c 'arrow_many.png'
