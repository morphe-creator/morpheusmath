# Register a checked batch, not arbitrary/legacy banks.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][string[]]$Unit,[string[]]$ItemExplanationOnly=@())
$ErrorActionPreference='Stop'
$root=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$stage=Join-Path $root 'docs/social_concept_versions/20261211_social_next'
$f=Join-Path $root 'lib/features/social/domain/social_reviewed_exam_bank.dart'
$s=[IO.File]::ReadAllText($f)
$entries=@()
foreach($id in $Unit){
 if($id -notmatch '^INT(?:1-\d{2}|2-(?:\d{2}|07B))$'){throw "Wrong unit $id"}
 if($s.Contains("'$id':")){throw "Already registered $id"}
 $path=Join-Path $stage "$($id)_candidate.json"
 $data=Get-Content -LiteralPath $path -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
 foreach($phase in 'schoolExam','csatStyle'){
   $list=@($data[$phase])
   if($list.Count -ne 10){throw "Bad count $id/$phase"}
   foreach($q in $list){
      if(!$q.id.StartsWith("$id-") -or $q.choices.Count -ne 5 -or !$q.why -or
         ($phase -eq 'csatStyle' -and !$q.source -and !$q.imageAsset -and !$q.tables)){
        throw "Invalid reviewed item: $($q.id)"
      }
      if(!$q.wrongReasons -and $id -notin $ItemExplanationOnly){throw "Missing individual option feedback $($q.id); authorize the item-explanation-only scope explicitly."}
   }
 }
 $book=$id.Substring(0,4).ToLowerInvariant()
 $asset="assets/social/$book/$($id)_exam_v2.json"
 $dest=Join-Path $root $asset
 if(Test-Path -LiteralPath $dest){throw "Existing exam asset: $dest"}
 $entries+=@([pscustomobject]@{id=$id;path=$path;asset=$asset;dest=$dest})
}
foreach($id in $ItemExplanationOnly){if($id -notin $Unit){throw "Non-batch explanation scope $id"}}
$marker='  static const assetByUnit = {'
if(!$s.Contains($marker) -or !$s.Contains('final allowItemExplanationOnly = const {')){throw 'Registry changed'}
$registry=($entries | ForEach-Object {"    '$($_.id)': '$($_.asset)',"}) -join [Environment]::NewLine
$s=$s.Replace($marker,($marker+[Environment]::NewLine+$registry))
if($ItemExplanationOnly.Count){
 $marker='final allowItemExplanationOnly = const {'
 $allows=($ItemExplanationOnly | ForEach-Object {"        '$_',"}) -join [Environment]::NewLine
 $s=$s.Replace($marker,($marker+[Environment]::NewLine+$allows))
}
foreach($entry in $entries){Copy-Item -LiteralPath $entry.path -Destination $entry.dest}
[IO.File]::WriteAllText($f,$s,[Text.UTF8Encoding]::new($false))
& C:/flutter/bin/cache/dart-sdk/bin/dart.exe format $f
if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
$entries | ForEach-Object {"$($_.id): registered 20"}
