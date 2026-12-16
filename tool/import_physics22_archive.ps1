[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][string]$Archive,
 [switch]$Apply
)
$ErrorActionPreference='Stop'
$root=(Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$target=Join-Path $root 'assets/science/physics_2022'
if(-not (Test-Path -LiteralPath $target -PathType Container)){throw 'Physics 2022 asset directory is missing.'}
$archivePath=(Resolve-Path -LiteralPath $Archive).Path
$expected='43191fc6843be9e84b7f1b1f60be39cf17b89b269db3697ee4e1bf9ba4e8df9d'
if((Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLowerInvariant() -cne $expected){throw 'Unexpected archive revision.'}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip=[IO.Compression.ZipFile]::OpenRead($archivePath)
try {
 $files=[ordered]@{}
 for($i=1;$i -le 18;$i++){
  $id='PHY22-{0:d2}' -f $i
  $concept=@($zip.Entries|Where-Object {$_.Name -like ($id+'_*.txt')})
  $practice=@($zip.Entries|Where-Object {$_.Name -eq ($id+'.practice.txt')})
  $graphic=@($zip.Entries|Where-Object {$_.Name -like ($id+'_*.webp')})
  if($concept.Count -ne 1 -or $practice.Count -ne 1 -or $graphic.Count -ne 1){throw "Incomplete chapter: $id"}
  $files[$id+'.txt']=$concept[0]
  $files[$id+'.practice.txt']=$practice[0]
  $files[$graphic[0].Name]=$graphic[0]
  foreach($en in $concept[0],$practice[0]){
   $rd=[IO.StreamReader]::new($en.Open())
   try {$raw=$rd.ReadToEnd()} finally {$rd.Dispose()}
   if([regex]::Matches($raw,'(?m)^@unit '+[regex]::Escape($id)+'\s*$').Count -ne 1){throw "Bad chapter ID: $id"}
  }
 }
 if(-not $Apply){Write-Output 'Preflight: 18 lessons, 18 question banks, 18 images. No files changed.';return}
 $backup=Join-Path $root ('docs/physics_2022_asset_backup_'+(Get-Date -Format yyyyMMdd_HHmmssfff))
 [void](New-Item -ItemType Directory -Path $backup)
 foreach($name in $files.Keys){
  if([IO.Path]::GetFileName($name) -cne $name){throw "Invalid asset name: $name"}
  $file=Join-Path $target $name
  if(Test-Path -LiteralPath $file){Copy-Item -LiteralPath $file -Destination (Join-Path $backup $name)}
  $temp=$file+'.importing'
  if(Test-Path -LiteralPath $temp){throw "Incomplete prior import: $temp"}
  [IO.Compression.ZipFileExtensions]::ExtractToFile($files[$name],$temp,$false)
  if(Test-Path -LiteralPath $file){[IO.File]::Replace($temp,$file,[NullString]::Value)}
  else {[IO.File]::Move($temp,$file)}
 }
 Write-Output 'Bundled 18 lessons, 18 question banks, 18 images.'
} finally {$zip.Dispose()}