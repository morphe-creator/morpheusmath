Add-Type -AssemblyName System.Drawing
$w, $h = 1120, 672
$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::White)
$marginL, $marginB, $marginT, $marginR = 90, 70, 40, 40
$plotW = $w - $marginL - $marginR
$plotH = $h - $marginT - $marginB
$penGrid = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(224,224,224), 1)
$penAxis = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(90,90,90), 1.5)
$penLine = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(92,107,192), 4)
$font = New-Object System.Drawing.Font 'Segoe UI', 14
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(21,101,192))
function X([double]$t) { return $marginL + ($t / 8.0) * $plotW }
function Y([double]$s) { return $marginT + (1.0 - $s / 80.0) * $plotH }
function S([double]$t) { return 2.0 * $t + $t * $t }
for ($t = 0; $t -le 8; $t += 2) {
  $x = X $t
  $g.DrawLine($penGrid, $x, $marginT, $x, $marginT + $plotH)
  $g.DrawString("$t", $font, $blue, $x - 8, $marginT + $plotH + 8)
}
foreach ($s in 0,16,32,48,64,80) {
  $y = Y $s
  $g.DrawLine($penGrid, $marginL, $y, $marginL + $plotW, $y)
  $g.DrawString("$s", $font, $blue, 18, $y - 10)
}
$g.DrawLine($penAxis, $marginL, $marginT + $plotH, $marginL + $plotW, $marginT + $plotH)
$g.DrawLine($penAxis, $marginL, $marginT, $marginL, $marginT + $plotH)
$pts = @()
for ($i = 0; $i -le 80; $i++) {
  $t = $i / 10.0
  $pts += New-Object System.Drawing.PointF (X $t), (Y (S $t))
}
$g.DrawLines($penLine, [System.Drawing.PointF[]]$pts)
$dot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(92,107,192))
foreach ($t in 0,2,4,6,8) {
  $pX = X $t
  $pY = Y (S $t)
  $g.FillEllipse($dot, $pX - 6, $pY - 6, 12, 12)
}
$g.DrawString('t (s)', $font, $blue, $marginL + $plotW / 2 - 20, $h - 36)
$g.DrawString('s (m)', $font, $blue, 8, 8)
$scriptDir = 'C:\Users\janghwi\StudioProjects\morpheusmath\docs\science'
$out = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice\st_accel.png'
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Output "wrote $out"
