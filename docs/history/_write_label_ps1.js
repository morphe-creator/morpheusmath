const fs = require("fs");
const script = `
Add-Type -AssemblyName System.Drawing
function Save-Jpeg([System.Drawing.Bitmap]$bmp, [string]$path, [int]$quality = 92) {
  $enc = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
  $ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]$quality)
  $tmp = "$path.tmp.jpg"
  if (Test-Path $tmp) { Remove-Item $tmp -Force }
  $bmp.Save($tmp, $enc, $ep)
  $bmp.Dispose()
  if (Test-Path $path) { Remove-Item $path -Force }
  Move-Item $tmp $path -Force
}
$src = 'C:\\Users\\janghwi\\StudioProjects\\morpheusmath\\assets\\image\\history\\_ref\\gojoseon_markers_unlabeled.jpg'
$dst = 'C:\\Users\\janghwi\\StudioProjects\\morpheusmath\\assets\\image\\history\\gojoseon_markers.jpg'
$tmpSrc = [System.IO.Path]::GetTempFileName() + '.jpg'
Copy-Item -LiteralPath $src -Destination $tmpSrc -Force
$img = [System.Drawing.Image]::FromFile($tmpSrc)
$bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.DrawImage($img, 0, 0, $img.Width, $img.Height)
$img.Dispose()
Remove-Item $tmpSrc -Force
$font = New-Object System.Drawing.Font('Malgun Gothic', 24, [System.Drawing.FontStyle]::Bold)
function Draw-Label($g, $text, $x, $y, $font) {
  $size = $g.MeasureString($text, $font)
  $padX = 10; $padY = 5
  $w = [math]::Ceiling($size.Width) + $padX * 2
  $h = [math]::Ceiling($size.Height) + $padY * 2
  $rect = New-Object System.Drawing.Rectangle($x, $y, $w, $h)
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $r = 10; $d = $r * 2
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
  $path.Dispose(); $fill.Dispose(); $pen.Dispose(); $textBrush.Dispose()
}
Draw-Label $g '탁자식 고인돌' 70 36 $font
Draw-Label $g '비파형 동검' 780 36 $font
$font.Dispose()
$g.Dispose()
Save-Jpeg $bmp $dst 92
Write-Host 'labeled gojoseon_markers.jpg'
`;
const out = "C:/Users/janghwi/StudioProjects/morpheusmath/docs/history/_label_gojoseon_markers.ps1";
fs.writeFileSync(out, "\uFEFF" + script.trimStart(), "utf8");
console.log("wrote", out);
