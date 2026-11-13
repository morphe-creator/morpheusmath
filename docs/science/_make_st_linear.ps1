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
$brush = [System.Drawing.Brushes]::DimGray
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(21,101,192))
function X([double]$t) { return $marginL + ($t / 4.0) * $plotW }
function Y([double]$s) { return $marginT + (1.0 - $s / 32.0) * $plotH }
for ($t = 0; $t -le 4; $t++) {
  $x = X $t
  $g.DrawLine($penGrid, $x, $marginT, $x, $marginT + $plotH)
  $label = "$t"
  $g.DrawString($label, $font, $blue, $x - 8, $marginT + $plotH + 8)
}
foreach ($s in 0,8,16,24,32) {
  $y = Y $s
  $g.DrawLine($penGrid, $marginL, $y, $marginL + $plotW, $y)
  $g.DrawString("$s", $font, $blue, 18, $y - 10)
}
$g.DrawLine($penAxis, $marginL, $marginT + $plotH, $marginL + $plotW, $marginT + $plotH)
$g.DrawLine($penAxis, $marginL, $marginT, $marginL, $marginT + $plotH)
$pts = 0..4 | ForEach-Object { New-Object System.Drawing.PointF (X $_), (Y (8 * $_)) }
$g.DrawLines($penLine, [System.Drawing.PointF[]]$pts)
$dot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(92,107,192))
foreach ($p in $pts) { $g.FillEllipse($dot, $p.X - 6, $p.Y - 6, 12, 12) }
$g.DrawString('t (s)', $font, $blue, $marginL + $plotW / 2 - 20, $h - 36)
$g.DrawString('s (m)', $font, $blue, 8, 8)
$out = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice\st_linear.png'
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Output "wrote $out"
