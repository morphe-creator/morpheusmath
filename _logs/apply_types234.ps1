$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding $false
$srcDir = "C:\Users\janghwi\StudioProjects\morpheusmath\lib\features\history\data"
$jsonPath = "C:\Users\janghwi\StudioProjects\morpheusmath\_logs\types234_replacements.json"
$payload = Get-Content $jsonPath -Encoding UTF8 -Raw | ConvertFrom-Json

function Get-DartStringEnd([string]$Text, [int]$OpenQuote) {
  $i = $OpenQuote + 1
  $len = $Text.Length
  while ($i -lt $len) {
    if ($Text[$i] -eq '\' -and ($i+1) -lt $len) { $i += 2; continue }
    if ($Text[$i] -eq "'") { return $i }
    $i++
  }
  return -1
}

function Find-ChoicesSpan([string]$Text, [string]$Id) {
  $idTok = "id: '$Id'"
  $p = $Text.IndexOf($idTok)
  if ($p -lt 0) { throw "ID not found: $Id" }
  $nextItem = $Text.IndexOf("SciencePredictItem(", $p)
  $limit = if ($nextItem -ge 0) { $nextItem } else { $Text.Length }
  $cpos = $Text.IndexOf("choices:", $p)
  if ($cpos -lt 0 -or $cpos -ge $limit) { throw "choices: not found for $Id" }
  $br = $Text.IndexOf('[', $cpos)
  if ($br -lt 0 -or $br -ge $limit) { throw "choices [ not found for $Id" }
  $i = $br + 1
  $depth = 1
  $len = $Text.Length
  while ($i -lt $len -and $depth -gt 0) {
    $ch = $Text[$i]
    if ($ch -eq "'") {
      $end = Get-DartStringEnd $Text $i
      if ($end -lt 0) { throw "unterminated string in $Id" }
      $i = $end + 1
      continue
    }
    if ($ch -eq '[') { $depth++; $i++; continue }
    if ($ch -eq ']') { $depth--; if ($depth -eq 0) { break }; $i++; continue }
    $i++
  }
  if ($depth -ne 0) { throw "unterminated choices for $Id" }
  return @{ Start = $br; End = $i }  # End is index of closing ]
}

function Format-ChoicesBlock([string]$OriginalFull, [int]$BrStart, [int]$BrEnd, [string[]]$NewChoices) {
  $old = $OriginalFull.Substring($BrStart, $BrEnd - $BrStart + 1)
  $isMulti = $old.Contains("`n")
  $hasCRLF = $old.Contains("`r`n")
  $eol = if ($hasCRLF) { "`r`n" } else { "`n" }
  $hasTrailingComma = $old -match ",\s*\]"
  if (-not $isMulti) {
    $inner = ($NewChoices | ForEach-Object { "'$_'" }) -join ', '
    return '[' + $inner + ']'
  }
  # detect indent of first choice line
  $m = [regex]::Match($old, '\[[ \t]*\r?\n([ \t]+)')
  $indent = if ($m.Success) { $m.Groups[1].Value } else { '        ' }
  # closing bracket indent: line with ]
  $m2 = [regex]::Match($old, '\r?\n([ \t]+)\]')
  $closeIndent = if ($m2.Success) { $m2.Groups[1].Value } else { '      ' }
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.Append('[' + $eol)
  for ($i=0; $i -lt $NewChoices.Count; $i++) {
    $comma = ','
    if ($i -eq $NewChoices.Count - 1 -and -not $hasTrailingComma) { $comma = '' }
    [void]$sb.Append($indent + "'" + $NewChoices[$i] + "'" + $comma + $eol)
  }
  [void]$sb.Append($closeIndent + ']')
  return $sb.ToString()
}

$choiceOk = 0
foreach ($row in $payload.choices) {
  $path = Join-Path $srcDir $row.file
  $text = [IO.File]::ReadAllText($path, $utf8)
  $span = Find-ChoicesSpan $text $row.id
  $newBlock = Format-ChoicesBlock $text $span.Start $span.End @($row.choices)
  $text2 = $text.Remove($span.Start, $span.End - $span.Start + 1).Insert($span.Start, $newBlock)
  [IO.File]::WriteAllText($path, $text2, $utf8)
  $choiceOk++
  Write-Host ("CHOICE OK {0} in {1}" -f $row.id, $row.file)
}

$litOk = 0
foreach ($row in $payload.literals) {
  $path = Join-Path $srcDir $row.file
  $text = [IO.File]::ReadAllText($path, $utf8)
  $count = ([regex]::Matches($text, [regex]::Escape($row.old))).Count
  if ($count -ne 1) {
    throw "Literal count=$count in $($row.file) for: $($row.old)"
  }
  $text2 = $text.Replace($row.old, $row.new)
  [IO.File]::WriteAllText($path, $text2, $utf8)
  $litOk++
  Write-Host ("LIT OK {0}: {1}" -f $row.file, $row.old)
}

Write-Host "DONE choices=$choiceOk literals=$litOk"