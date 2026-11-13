Add-Type -AssemblyName System.Drawing

function Label-Scene([string]$src, [string]$dst, [scriptblock]$draw) {
  $img = [System.Drawing.Image]::FromFile($src)
  $bmp = New-Object System.Drawing.Bitmap $img.Width, $img.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'AntiAliasGridFit'
  $g.InterpolationMode = 'HighQualityBicubic'
  $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
  $img.Dispose()
  & $draw $g $bmp.Width $bmp.Height
  $g.Dispose()
  $dir = Split-Path $dst
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
  $bmp.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Output $dst
}

$font = New-Object System.Drawing.Font 'Segoe UI', 36, ([System.Drawing.FontStyle]::Bold)
$white = [System.Drawing.Brushes]::White
$red = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(198, 40, 40))
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(21, 101, 192))
$penR = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(198, 40, 40), 12)
$penB = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(21, 101, 192), 12)
$penR.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$penB.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$outline = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 255, 255), 3)

function Draw-Tag($g, $brush, $text, $x, $y) {
  $sz = $g.MeasureString($text, $font)
  $rw = [int]($sz.Width + 28)
  $rh = [int]($sz.Height + 10)
  $g.FillRectangle($brush, [int]$x, [int]$y, $rw, $rh)
  $g.DrawRectangle($outline, [int]$x, [int]$y, $rw, $rh)
  $g.DrawString($text, $font, $white, [int]($x + 10), [int]($y + 2))
}

$srcOpp = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\concept\sd_box_oppose.jpg'
$dstOpp = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice\sd_force_12_4.png'
Label-Scene $srcOpp $dstOpp {
  param($g, $w, $h)
  # Heukseol left: 12 N rightward. Eunseol right: 4 N leftward.
  Draw-Tag $g $red '12 N' ($w * 0.10) ($h * 0.10)
  $g.DrawLine($penR, [int]($w * 0.30), [int]($h * 0.50), [int]($w * 0.43), [int]($h * 0.50))
  Draw-Tag $g $blue '4 N' ($w * 0.74) ($h * 0.10)
  $g.DrawLine($penB, [int]($w * 0.70), [int]($h * 0.50), [int]($w * 0.57), [int]($h * 0.50))
}

$srcSame = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\concept\both_push.png'
$dstSame = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice\sd_force_12_5.png'
Label-Scene $srcSame $dstSame {
  param($g, $w, $h)
  # Eunseol rear-left 12 N, Heukseol front 5 N, both rightward.
  Draw-Tag $g $red '12 N' ($w * 0.06) ($h * 0.08)
  Draw-Tag $g $blue '5 N' ($w * 0.36) ($h * 0.06)
  $g.DrawLine($penR, [int]($w * 0.62), [int]($h * 0.54), [int]($w * 0.86), [int]($h * 0.54))
}

Write-Output 'labeled'
