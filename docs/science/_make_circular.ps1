Add-Type -AssemblyName System.Drawing
$dir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
$font = New-Object System.Drawing.Font 'Segoe UI', 14
$navy = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40,53,147))
$red = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(198,40,40))
$green = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(46,125,50))

$bmp = New-Object System.Drawing.Bitmap 900, 720
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::White)
$cx = 450; $cy = 360; $r = 180
$penC = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(66,66,66), 3)
$g.DrawEllipse($penC, ($cx-$r), ($cy-$r), (2*$r), (2*$r))
$g.FillEllipse([System.Drawing.Brushes]::Black, ($cx-6), ($cy-6), 12, 12)
$px = $cx; $py = $cy - $r
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(25,118,210))), ($px-12), ($py-12), 24, 24)
$penV = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(198,40,40), 5)
$penV.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$penA = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(46,125,50), 5)
$penA.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$g.DrawLine($penV, $px, $py, ($px+140), $py)
$g.DrawLine($penA, $px, $py, $cx, ($cy-20))
$g.DrawString('v', $font, $red, ($px+148), ($py-18))
$g.DrawString('a', $font, $green, ($cx-10), ($cy-110))
$g.DrawString('r', $font, $navy, ($cx+24), ($cy-90))
$g.Dispose()
$bmp.Save((Join-Path $dir 'circular_va.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

$bmp = New-Object System.Drawing.Bitmap 1100, 520
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::White)
$penBox = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(93,64,55), 3)
$penArr = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(198,40,40), 5)
$penArr.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$g.DrawString('before', $font, $navy, 80, 30)
$g.DrawString('after (stick)', $font, $navy, 620, 30)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,204,128))), 80, 180, 90, 70)
$g.DrawRectangle($penBox, 80, 180, 90, 70)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(144,202,249))), 280, 170, 130, 90)
$g.DrawRectangle($penBox, 280, 170, 130, 90)
$g.DrawString('2 kg', $font, [System.Drawing.Brushes]::Black, 95, 200)
$g.DrawString('4 kg', $font, [System.Drawing.Brushes]::Black, 315, 200)
$g.DrawLine($penArr, 80, 160, 200, 160)
$g.DrawString('6 m/s', $font, $red, 100, 128)
$g.DrawString('rest', $font, $navy, 310, 128)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,204,128))), 640, 175, 90, 70)
$g.DrawRectangle($penBox, 640, 175, 90, 70)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(144,202,249))), 730, 165, 130, 90)
$g.DrawRectangle($penBox, 730, 165, 130, 90)
$g.DrawString('2 kg', $font, [System.Drawing.Brushes]::Black, 655, 195)
$g.DrawString('4 kg', $font, [System.Drawing.Brushes]::Black, 765, 195)
$g.DrawLine($penArr, 640, 150, 860, 150)
$g.DrawString('v = ?', $font, $red, 720, 118)
$g.DrawString('sum p = 12', $font, $navy, 360, 420)
$g.Dispose()
$bmp.Save((Join-Path $dir 'collision_stick.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output 'ok'
