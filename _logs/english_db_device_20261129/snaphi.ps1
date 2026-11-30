param([string]$Name)
Add-Type -AssemblyName System.Drawing
$adb = "C:\Users\janghwi\AppData\Local\Android\Sdk\platform-tools\adb.exe"
$d = $PSScriptRoot
cmd /c "`"$adb`" -s R3CW10NYYET exec-out screencap -p > `"$d\snap_raw.png`""
$img = [System.Drawing.Image]::FromFile("$d\snap_raw.png")
$w = 1158; $h = [int]($img.Height * $w / $img.Width)
$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.DrawImage($img, 0, 0, $w, $h); $g.Dispose()
$bmp.Save("$d\$Name.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg); $bmp.Dispose(); $img.Dispose()
