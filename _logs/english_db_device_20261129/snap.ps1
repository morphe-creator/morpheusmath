param([string]$Name = "cur")
Add-Type -AssemblyName System.Drawing
$adb = "C:\Users\janghwi\AppData\Local\Android\Sdk\platform-tools\adb.exe"
$d = $PSScriptRoot
$raw = Join-Path $d "snap_raw.png"
cmd /c "`"$adb`" -s R3CW10NYYET exec-out screencap -p > `"$raw`""
$img = [System.Drawing.Image]::FromFile($raw)
$w = 540; $hgt = [int]($img.Height * $w / $img.Width)
$bmp = New-Object System.Drawing.Bitmap $w, $hgt
$g = [System.Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.DrawImage($img, 0, 0, $w, $hgt); $g.Dispose()
$dest = Join-Path $d "$Name.jpg"
$bmp.Save($dest, [System.Drawing.Imaging.ImageFormat]::Jpeg); $bmp.Dispose(); $img.Dispose()
"$dest  orig=$([int]($hgt*$img.Width/$w))"