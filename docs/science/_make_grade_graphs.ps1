Add-Type -AssemblyName System.Drawing
$dir = 'C:\Users\janghwi\StudioProjects\morpheusmath\assets\science\practice'
function Save-Bmp([System.Drawing.Bitmap]$bmp, [string]$name) {
  $p = Join-Path $dir $name
  $bmp.Save($p, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Output $p
}
function New-Canvas([int]$w, [int]$h) {
  $bmp = New-Object System.Drawing.Bitmap $w, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.TextRenderingHint = 'AntiAlias'
  $g.Clear([System.Drawing.Color]::White)
  return @{ bmp = $bmp; g = $g; w = $w; h = $h }
}
function Font16 { New-Object System.Drawing.Font 'Segoe UI', 16, Bold }
function Font13 { New-Object System.Drawing.Font 'Segoe UI', 13 }

# 1) 등속 v-t (수평)
$c = New-Canvas 1100 640
$g = $c.g
$ml, $mb, $mt, $mr = 90, 70, 50, 40
$pw = $c.w - $ml - $mr; $ph = $c.h - $mt - $mb
$grid = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(230,230,230), 1)
$axis = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(70,70,70), 2)
$line = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(46,125,50), 4)
$blue = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(21,101,192))
function Xuni([double]$t) { return $ml + ($t / 8.0) * $pw }
function Yuni([double]$v) { return $mt + (1.0 - $v / 12.0) * $ph }
for ($t=0; $t -le 8; $t+=2) { $g.DrawLine($grid, (Xuni $t), $mt, (Xuni $t), $mt+$ph); $g.DrawString("$t", (Font13), $blue, (Xuni $t)-8, $mt+$ph+8) }
foreach ($v in 0,4,8,12) { $g.DrawLine($grid, $ml, (Yuni $v), $ml+$pw, (Yuni $v)); $g.DrawString("$v", (Font13), $blue, 18, (Yuni $v)-10) }
$g.DrawLine($axis, $ml, $mt+$ph, $ml+$pw, $mt+$ph)
$g.DrawLine($axis, $ml, $mt, $ml, $mt+$ph)
$g.DrawLine($line, (Xuni 0), (Yuni 8), (Xuni 8), (Yuni 8))
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(46,125,50))), (Xuni 0)-6, (Yuni 8)-6, 12, 12)
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(46,125,50))), (Xuni 8)-6, (Yuni 8)-6, 12, 12)
$g.DrawString('t (s)', (Font13), $blue, $ml+$pw/2-20, $c.h-36)
$g.DrawString('v (m/s)', (Font13), $blue, 8, 10)
$g.Dispose(); Save-Bmp $c.bmp 'vt_uniform.png'

# 2) 충돌 전후 운동량
$c = New-Canvas 1100 520
$g = $c.g
$font = Font16
$navy = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(40,53,147))
$red = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(198,40,40))
$gray = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(120,144,156))
$g.DrawString('before', $font, $navy, 80, 30)
$g.DrawString('after (stick)', $font, $navy, 620, 30)
$penBox = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(93,64,55), 3)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,204,128))), 80, 180, 90, 70)
$g.DrawRectangle($penBox, 80, 180, 90, 70)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(144,202,249))), 280, 170, 130, 90)
$g.DrawRectangle($penBox, 280, 170, 130, 90)
$g.DrawString('2 kg', (Font13), [System.Drawing.Brushes]::Black, 95, 200)
$g.DrawString('4 kg', (Font13), [System.Drawing.Brushes]::Black, 315, 200)
$penA = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(198,40,40), 5)
$penA.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$g.DrawLine($penA, 80, 160, 200, 160)
$g.DrawString('6 m/s', (Font13), $red, 100, 128)
$g.DrawString('rest', (Font13), $gray, 310, 128)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255,204,128))), 640, 175, 90, 70)
$g.DrawRectangle($penBox, 640, 175, 90, 70)
$g.FillRectangle((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(144,202,249))), 730, 165, 130, 90)
$g.DrawRectangle($penBox, 730, 165, 130, 90)
$g.DrawString('2 kg', (Font13), [System.Drawing.Brushes]::Black, 655, 195)
$g.DrawString('4 kg', (Font13), [System.Drawing.Brushes]::Black, 765, 195)
$g.DrawLine($penA, 640, 150, 860, 150)
$g.DrawString('v = ?', (Font13), $red, 720, 118)
$g.DrawString('sum p = 12 kg m/s', (Font13), $navy, 300, 420)
$g.Dispose(); Save-Bmp $c.bmp 'collision_stick.png'

# 3) 원운동
$c = New-Canvas 900 720
$g = $c.g
$cx, $cy, $r = 450, 360, 180
$penC = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(66,66,66), 3)
$g.DrawEllipse($penC, $cx-$r, $cy-$r, 2*$r, 2*$r)
$g.FillEllipse([System.Drawing.Brushes]::Black, $cx-6, $cy-6, 12, 12)
$px = $cx; $py = $cy - $r
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(25,118,210))), $px-12, $py-12, 24, 24)
$penV = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(198,40,40), 5)
$penV.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$penA = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(46,125,50), 5)
$penA.EndCap = [System.Drawing.Drawing2D.LineCap]::ArrowAnchor
$g.DrawLine($penV, $px, $py, $px+140, $py)
$g.DrawLine($penA, $px, $py, $cx, $cy-20)
$g.DrawString('v', (Font16), $red, $px+150, $py-18)
$g.DrawString('a (center)', (Font16), (New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(46,125,50))), $cx-40, $cy-90)
$g.DrawString('r', (Font13), $navy, $cx+20, $cy-100)
$g.Dispose(); Save-Bmp $c.bmp 'circular_va.png'

# 4) 광전효과 K vs f
$c = New-Canvas 1100 640
$g = $c.g
$ml=100; $mb=80; $mt=50; $mr=50
$pw=$c.w-$ml-$mr; $ph=$c.h-$mt-$mb
function Xf([double]$f) { return $ml + ($f / 12.0) * $pw }
function Yk([double]$k) { return $mt + (1.0 - $k / 8.0) * $ph }
$g.DrawLine($grid, $ml, $mt, $ml, $mt+$ph)
$g.DrawLine($grid, $ml, $mt+$ph, $ml+$pw, $mt+$ph)
for ($i=0; $i -le 12; $i+=2) { $g.DrawLine($grid, (Xf $i), $mt, (Xf $i), $mt+$ph); $g.DrawString("$i", (Font13), $blue, (Xf $i)-8, $mt+$ph+10) }
for ($k=0; $k -le 8; $k+=2) { $g.DrawLine($grid, $ml, (Yk $k), $ml+$pw, (Yk $k)); $g.DrawString("$k", (Font13), $blue, 40, (Yk $k)-10) }
# K = h(f-f0), f0=4, slope 1 → at f=4 K=0, f=12 K=8
$penP = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(123,31,162), 4)
$g.DrawLine($penP, (Xf 4), (Yk 0), (Xf 12), (Yk 8))
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(123,31,162))), (Xf 4)-6, (Yk 0)-6, 12, 12)
$g.DrawString('f0', (Font13), $navy, (Xf 4)-10, (Yk 0)+12)
$g.DrawString('f (10^14 Hz)', (Font13), $blue, $ml+$pw/2-60, $c.h-40)
$g.DrawString('K (eV)', (Font13), $blue, 8, 12)
$g.Dispose(); Save-Bmp $c.bmp 'photoelectric_kf.png'

# 5) 부력: 민물 vs 바닷물 잠긴 높이
$c = New-Canvas 1100 620
$g = $c.g
$water = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(179,229,252))
$sea = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(128,203,196))
$boat = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(141,110,99))
$g.FillRectangle($water, 80, 280, 420, 260)
$g.FillRectangle($sea, 580, 280, 420, 260)
$g.FillRectangle($boat, 180, 230, 220, 120)  # deeper sink freshwater
$g.FillRectangle($boat, 700, 200, 220, 120) # shallower in seawater
$g.DrawString('fresh  d = 1.0', (Font16), $navy, 160, 80)
$g.DrawString('sea  d = 1.1', (Font16), $navy, 680, 80)
$g.DrawString('same boat, same load', (Font13), $gray, 400, 40)
$g.DrawString('sinks deeper', (Font13), $navy, 210, 560)
$g.DrawString('sits higher', (Font13), $navy, 730, 560)
$g.Dispose(); Save-Bmp $c.bmp 'buoyancy_two_waters.png'

Write-Output 'graphs done'
