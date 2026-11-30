$ErrorActionPreference='Stop'
$d='C:\Users\janghwi\StudioProjects\morpheusmath\lib\features\math_training\elementary\data'
$bk='C:\Users\janghwi\StudioProjects\morpheusmath\_backup\elem_tts_grade_20261129\round2\data'
New-Item -ItemType Directory -Force $bk | Out-Null
$utf8=New-Object System.Text.UTF8Encoding($false)
$rs=Get-Content "$PSScriptRoot\r.json" -Raw -Encoding UTF8 | ConvertFrom-Json
foreach($r in $rs){
  $parts=$r.f.Split('|'); $f=$parts[0]; $want= if($parts.Count -gt 1){[int]$parts[1]}else{1}
  $p=Join-Path $d $f
  if(-not (Test-Path (Join-Path $bk $f))){ Copy-Item $p $bk }
  $t=[IO.File]::ReadAllText($p,$utf8)
  $n=([regex]::Matches($t,[regex]::Escape($r.a))).Count
  if($n -ne $want){ "SKIP $f count=$n :: $($r.a)"; continue }
  $t=$t.Replace($r.a,$r.b)
  [IO.File]::WriteAllText($p,$t,$utf8)
  "OK $f x$n"
}
