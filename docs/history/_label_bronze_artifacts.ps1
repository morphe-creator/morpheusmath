# Overlay Korean artifact names onto Bronze Age illustrations.
# Fonts: Malgun Gothic (Windows). Do not generate labels with image models.

Add-Type -AssemblyName System.Drawing

function Save-Jpeg([System.Drawing.Bitmap]$bmp, [string]$path, [int]$quality = 92) {
  $enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
    Where-Object { $_.MimeType -eq 'image/jpeg' }
  $ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
    [System.Drawing.Imaging.Encoder]::Quality, [long]$quality)
  $tmp = "$path.tmp.jpg"
  if (Test-Path $tmp) { Remove-Item $tmp -Force }
  $bmp.Save($tmp, $enc, $ep)
  $bmp.Dispose()
  if (Test-Path $path) { Remove-Item $path -Force }
  Move-Item $tmp $path -Force
}

function Draw-Label {
  param(
    [System.Drawing.Graphics]$g,
    [string]$text,
    [int]$x,
    [int]$y,
    [System.Drawing.Font]$font
  )
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $size = $g.MeasureString($text, $font)
  $padX = 10
  $padY = 5
  $w = [math]::Ceiling($size.Width) + $padX * 2
  $h = [math]::Ceiling($size.Height) + $padY * 2
  $rect = New-Object System.Drawing.Rectangle($x, $y, $w, $h)
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $r = 10
  $d = $r * 2
  $path.AddArc($rect.X, $rect.Y, $d, $d, 180, 90)
  $path.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
  $path.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90)
  $path.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  $fill = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(235, 255, 248, 225))
  $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 109, 76, 65), 2)
  $textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 62, 39, 35))
  $g.FillPath($fill, $path)
  $g.DrawPath($pen, $path)
  $g.DrawString($text, $font, $textBrush, $x + $padX, $y + $padY)
  $path.Dispose()
  $fill.Dispose()
  $pen.Dispose()
  $textBrush.Dispose()
}

function Label-Image {
  param(
    [string]$src,
    [string]$dst,
    [object[]]$labels,
    [int]$fontSize = 22
  )
  $tmpSrc = [System.IO.Path]::GetTempFileName() + '.jpg'
  Copy-Item -LiteralPath $src -Destination $tmpSrc -Force
  $img = [System.Drawing.Image]::FromFile($tmpSrc)
  $bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
  $img.Dispose()
  Remove-Item $tmpSrc -Force
  $font = New-Object System.Drawing.Font('Malgun Gothic', $fontSize, [System.Drawing.FontStyle]::Bold)
  foreach ($lb in $labels) {
    Draw-Label -g $g -text $lb.text -x $lb.x -y $lb.y -font $font
  }
  $font.Dispose()
  $g.Dispose()
  Save-Jpeg $bmp $dst 92
  Write-Host "labeled $dst"
}

$asset = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\image\history'
$src257 = 'C:\Users\janghwi\.grok\sessions\C%3A%5CUsers%5Cjanghwi%5C.grok%5Cbin\01a017c9-bb30-7501-a350-c22bb3d1c2ae\images\257.jpg'
$work = 'C:\Users\janghwi\StudioProjects\morpheusmath\docs\history\_tmp_bronze_work.jpg'

Copy-Item -LiteralPath $src257 -Destination $work -Force

# Scene: lute-shaped bronze dagger, coarse-pattern mirror, half-moon knives, plain pottery.
Label-Image -src $work -dst (Join-Path $asset 'bronze_prestige.jpg') -fontSize 22 -labels @(
  @{ text = '비파형 동검'; x = 12; y = 28 },
  @{ text = '거친무늬 거울'; x = 392; y = 338 },
  @{ text = '반달 돌칼'; x = 548; y = 628 },
  @{ text = '민무늬 토기'; x = 768; y = 708 }
)

$unLute = Join-Path $asset '_ref\lute_and_mirror_unlabeled.jpg'
$unHalf = Join-Path $asset '_ref\halfmoon_plain_unlabeled.jpg'
Label-Image -src $unLute -dst (Join-Path $asset 'lute_and_mirror.jpg') -fontSize 24 -labels @(
  @{ text = '비파형 동검'; x = 70; y = 28 },
  @{ text = '거친무늬 거울'; x = 690; y = 28 }
)

Label-Image -src $unHalf -dst (Join-Path $asset 'halfmoon_plain.jpg') -fontSize 24 -labels @(
  @{ text = '반달 돌칼'; x = 70; y = 40 },
  @{ text = '민무늬 토기'; x = 470; y = 40 },
  @{ text = '갈돌·갈판'; x = 820; y = 40 }
)

Write-Host 'done'
