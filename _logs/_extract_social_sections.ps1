$ErrorActionPreference = "Stop"
$files = Get-ChildItem "C:\Users\janghwi\StudioProjects\morpheusmath\lib\features\social\data" -Filter "social_integrated*.dart" |
  Where-Object { $_.Name -match "unit" -and $_.Name -ne "social_integrated_unit2.dart" }

$outDir = "C:\Users\janghwi\StudioProjects\morpheusmath\_logs"
$auditPath = Join-Path $outDir "social_concept_audit_raw_20261125.txt"
$sumPath = Join-Path $outDir "social_concept_audit_summary_20261125.txt"

function Get-NamedString([string]$block, [string]$name) {
  $p = [regex]::Match($block, "$name\s*:\s*")
  if (-not $p.Success) { return "" }
  $j = $p.Index + $p.Length
  while ($j -lt $block.Length -and [char]::IsWhiteSpace($block[$j])) { $j++ }
  if ($j -ge $block.Length) { return "" }
  $c = $block[$j]
  if ($c -ne "'" -and $c -ne '"') { return "" }
  $triple = ($j+2 -lt $block.Length -and $block[$j+1] -eq $c -and $block[$j+2] -eq $c)
  if ($triple) {
    $start = $j+3
    $k = $start
    while ($k -le $block.Length-3) {
      if ($block[$k] -eq $c -and $block[$k+1] -eq $c -and $block[$k+2] -eq $c) {
        return $block.Substring($start, $k-$start)
      }
      $k++
    }
    return ""
  } else {
    $start = $j+1
    $esc = $false
    for ($k = $start; $k -lt $block.Length; $k++) {
      if ($esc) { $esc = $false; continue }
      if ($block[$k] -eq [char]92) { $esc = $true; continue }
      if ($block[$k] -eq $c) { return $block.Substring($start, $k-$start) }
    }
    return ""
  }
}

$sb = New-Object System.Text.StringBuilder
$sum = New-Object System.Text.StringBuilder
$sectionCount = 0
foreach ($f in $files) {
  $text = [System.IO.File]::ReadAllText($f.FullName)
  [void]$sb.AppendLine("========== FILE $($f.Name) ==========")
  $idx = 0
  while (($idx = $text.IndexOf("SocialConceptSection(", $idx)) -ge 0) {
    $end = $idx
    $depth = 0
    $inS = $false
    $q = [char]0
    $esc = $false
    $triple = $false
    for ($i = $idx; $i -lt $text.Length; $i++) {
      $c = $text[$i]
      if ($inS) {
        if ($triple) {
          if ($c -eq $q -and $i+2 -lt $text.Length -and $text[$i+1] -eq $q -and $text[$i+2] -eq $q) { $inS = $false; $triple = $false; $i += 2 }
          continue
        }
        if ($esc) { $esc = $false; continue }
        if ($c -eq [char]92) { $esc = $true; continue }
        if ($c -eq $q) { $inS = $false }
        continue
      }
      if ($c -eq "'" -or $c -eq '"') {
        $inS = $true; $q = $c
        if ($i+2 -lt $text.Length -and $text[$i+1] -eq $c -and $text[$i+2] -eq $c) { $triple = $true; $i += 2 }
        continue
      }
      if ($c -eq '(') { $depth++ }
      elseif ($c -eq ')') {
        $depth--
        if ($depth -eq 0) { $end = $i; break }
      }
    }
    $block = $text.Substring($idx, $end-$idx+1)
    $sectionCount++
    $title = Get-NamedString $block "title"
    $points = Get-NamedString $block "points"
    $body = Get-NamedString $block "body"
    $titleOne = ($title -replace '\\n',' ' -replace '\s+',' ')
    $pointsClean = ($points -replace '\\n',"`n")
    $bodyClean = ($body -replace '\\n',"`n")
    $ptsLen = $pointsClean.Length
    $bodyLen = $bodyClean.Length
    [void]$sb.AppendLine(("---SEC--- FILE={0} TITLE={1}" -f $f.Name, $titleOne))
    [void]$sb.AppendLine(("LEN points={0} body={1}" -f $ptsLen, $bodyLen))
    [void]$sb.AppendLine("POINTS:")
    [void]$sb.AppendLine($pointsClean)
    [void]$sb.AppendLine("BODY:")
    [void]$sb.AppendLine($bodyClean)
    [void]$sb.AppendLine("")
    [void]$sum.AppendLine(("FILE={0}`tP={1}`tB={2}`tTITLE={3}" -f $f.Name, $ptsLen, $bodyLen, $titleOne))
    $idx = $end + 1
  }
}
[void]$sb.AppendLine("TOTAL_SECTIONS=$sectionCount")
[System.IO.File]::WriteAllText($auditPath, $sb.ToString())
[System.IO.File]::WriteAllText($sumPath, $sum.ToString())
Write-Host "Wrote $auditPath sections=$sectionCount size=$($sb.Length)"
Write-Host "Wrote $sumPath"