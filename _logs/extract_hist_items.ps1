param()
$ErrorActionPreference = 'Stop'
function Get-DartStrings {
  param([string]$Text, [int]$Start)
  # Collect concatenated / adjacent single-quoted strings starting at or after Start, skipping whitespace/comments? 
  $i = $Start
  $len = $Text.Length
  while ($i -lt $len -and [char]::IsWhiteSpace($Text[$i])) { $i++ }
  $sb = New-Object System.Text.StringBuilder
  $found = $false
  $end = $Start
  while ($i -lt $len) {
    while ($i -lt $len -and ($Text[$i] -eq "`n" -or $Text[$i] -eq "`r" -or $Text[$i] -eq " " -or $Text[$i] -eq "`t")) { $i++ }
    if ($i -ge $len) { break }
    if ($Text[$i] -eq '+') { $i++; continue }
    if ($Text[$i] -ne "'") { break }
    $found = $true
    $i++ # skip opening quote
    while ($i -lt $len) {
      $ch = $Text[$i]
      if ($ch -eq '\' -and ($i+1) -lt $len) {
        $n = $Text[$i+1]
        switch ($n) {
          'n' { [void]$sb.Append("`n"); $i += 2; continue }
          't' { [void]$sb.Append("`t"); $i += 2; continue }
          'r' { [void]$sb.Append("`r"); $i += 2; continue }
          '\' { [void]$sb.Append('\'); $i += 2; continue }
          "'" { [void]$sb.Append("'"); $i += 2; continue }
          default { [void]$sb.Append($n); $i += 2; continue }
        }
      }
      if ($ch -eq "'") { $i++; break }
      [void]$sb.Append($ch)
      $i++
    }
    $end = $i
  }
  if (-not $found) { return $null }
  return [pscustomobject]@{ Value = $sb.ToString(); End = $end }
}

function Get-StringList {
  param([string]$Text, [int]$OpenBracket)
  # $OpenBracket points at '['
  $i = $OpenBracket + 1
  $items = @()
  $len = $Text.Length
  while ($i -lt $len) {
    while ($i -lt $len -and [char]::IsWhiteSpace($Text[$i])) { $i++ }
    if ($i -ge $len) { break }
    if ($Text[$i] -eq ']') { return [pscustomobject]@{ Items = $items; End = $i+1 } }
    if ($Text[$i] -eq ',') { $i++; continue }
    if ($Text.Substring($i, [Math]::Min(4, $len-$i)) -eq 'null') {
      $items += $null
      $i += 4
      continue
    }
    if ($Text[$i] -eq "'") {
      $r = Get-DartStrings -Text $Text -Start $i
      if ($null -eq $r) { break }
      $items += $r.Value
      $i = $r.End
      continue
    }
    # skip unexpected
    $i++
  }
  return [pscustomobject]@{ Items = $items; End = $i }
}

function Extract-File {
  param([string]$Path, [string]$Kind)
  $text = [IO.File]::ReadAllText($Path, [Text.UTF8Encoding]::new($false))
  $results = @()
  $idx = 0
  while ($true) {
    $pos = $text.IndexOf('SciencePredictItem(', $idx)
    if ($pos -lt 0) { break }
    # find matching close paren roughly by scanning, respecting strings
    $i = $pos + 'SciencePredictItem('.Length
    $depth = 1
    $len = $text.Length
    while ($i -lt $len -and $depth -gt 0) {
      $ch = $text[$i]
      if ($ch -eq "'") {
        $i++
        while ($i -lt $len) {
          if ($text[$i] -eq '\' -and ($i+1) -lt $len) { $i += 2; continue }
          if ($text[$i] -eq "'") { $i++; break }
          $i++
        }
        continue
      }
      if ($ch -eq '(') { $depth++; $i++; continue }
      if ($ch -eq ')') { $depth--; if ($depth -eq 0) { break } ; $i++; continue }
      $i++
    }
    $block = $text.Substring($pos, $i - $pos + 1)
    $item = [ordered]@{
      file = [IO.Path]::GetFileName($Path)
      path = $Path
      kind = $Kind
      id = $null
      question = $null
      choices = @()
      correctIndex = $null
      why = $null
      whyPoints = $null
      wrongReasons = @()
    }
    # id
    $m = [regex]::Match($block, "id:\s*'([^']+)'")
    if ($m.Success) { $item.id = $m.Groups[1].Value }
    # question
    $qpos = $block.IndexOf('question:')
    if ($qpos -ge 0) {
      $r = Get-DartStrings -Text $block -Start ($qpos + 'question:'.Length)
      if ($r) { $item.question = $r.Value }
    }
    $cpos = $block.IndexOf('choices:')
    if ($cpos -ge 0) {
      $br = $block.IndexOf('[', $cpos)
      $lst = Get-StringList -Text $block -OpenBracket $br
      $item.choices = @($lst.Items)
    }
    $ci = [regex]::Match($block, 'correctIndex:\s*(\d+)')
    if ($ci.Success) { $item.correctIndex = [int]$ci.Groups[1].Value }
    $wpos = $block.IndexOf('why:')
    # distinguish whyPoints and why
    $wp = $block.IndexOf('whyPoints:')
    if ($wp -ge 0) {
      $r = Get-DartStrings -Text $block -Start ($wp + 'whyPoints:'.Length)
      if ($r) { $item.whyPoints = $r.Value }
    }
    # find standalone why: not whyPoints
    $searchFrom = 0
    while ($true) {
      $wpos = $block.IndexOf('why:', $searchFrom)
      if ($wpos -lt 0) { break }
      if ($wpos -ge 4 -and $block.Substring($wpos-6, 10) -eq 'whyPoints:') { $searchFrom = $wpos + 4; continue }
      $r = Get-DartStrings -Text $block -Start ($wpos + 'why:'.Length)
      if ($r) { $item.why = $r.Value }
      break
    }
    $wr = $block.IndexOf('wrongReasons:')
    if ($wr -ge 0) {
      $br = $block.IndexOf('[', $wr)
      $lst = Get-StringList -Text $block -OpenBracket $br
      $item.wrongReasons = @($lst.Items)
    }
    $results += [pscustomobject]$item
    $idx = $i + 1
  }
  return $results
}

$root = "C:\Users\janghwi\StudioProjects\morpheusmath\lib\features\history\data"
$practice = @(
  'history_practice_h1_111.dart','history_practice_h1_112.dart','history_practice_h1_113.dart','history_practice_h1_114.dart','history_practice_h1_121.dart',
  'history_practice_h2_111.dart','history_practice_h2_112.dart','history_practice_h2_121.dart','history_practice_h2_122.dart','history_practice_h2_131.dart',
  'history_practice_h2_211.dart','history_practice_h2_212.dart','history_practice_h2_221.dart','history_practice_h2_222.dart','history_practice_h2_231.dart'
)
$memory = @(
  'history_memory_h1_111.dart','history_memory_h1_112.dart','history_memory_h1_113.dart','history_memory_h1_114.dart','history_memory_h1_121.dart',
  'history_memory_h2_111.dart','history_memory_h2_112.dart','history_memory_h2_121.dart','history_memory_h2_122.dart','history_memory_h2_131.dart',
  'history_memory_h2_211.dart','history_memory_h2_212.dart','history_memory_h2_221.dart','history_memory_h2_222.dart','history_memory_h2_231.dart'
)
$all = @()
foreach ($f in $practice) { $all += Extract-File -Path (Join-Path $root $f) -Kind 'practice' }
foreach ($f in $memory) { $all += Extract-File -Path (Join-Path $root $f) -Kind 'memory' }

$outDir = "C:\Users\janghwi\StudioProjects\morpheusmath\_logs"
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
$jsonPath = Join-Path $outDir "hist_pre_goryeo_items_20261124.json"
$utf8 = New-Object System.Text.UTF8Encoding $false
[IO.File]::WriteAllText($jsonPath, ($all | ConvertTo-Json -Depth 6 -Compress:$false), $utf8)
Write-Host "items: $($all.Count)"
Write-Host "practice: $(($all | Where-Object kind -eq practice).Count)"
Write-Host "memory: $(($all | Where-Object kind -eq memory).Count)"
Write-Host "missing question: $(($all | Where-Object { -not $_.question }).Count)"
Write-Host "missing choices: $(($all | Where-Object { -not $_.choices -or $_.choices.Count -eq 0 }).Count)"
Write-Host "wrote $jsonPath"