$ErrorActionPreference = "Stop"
$utf8 = New-Object System.Text.UTF8Encoding $false
$srcDir = "C:\Users\janghwi\StudioProjects\morpheusmath\lib\features\history\data"
$jsonPath = "C:\Users\janghwi\StudioProjects\morpheusmath\_logs\types234_fix2.json"
$payload = Get-Content $jsonPath -Encoding UTF8 -Raw | ConvertFrom-Json
function Get-DartStringEnd([string]$Text, [int]$OpenQuote) {
  $i = $OpenQuote + 1
  $len = $Text.Length
  while ($i -lt $len) {
    if ($Text[$i] -eq [char]92 -and ($i+1) -lt $len) { $i += 2; continue }
    if ($Text[$i] -eq [char]39) { return $i }
    $i++
  }
  return -1
}
function Find-ChoicesSpan([string]$Text, [string]$Id) {
  $p = $Text.IndexOf("id: '$Id'")
  $nextItem = $Text.IndexOf("SciencePredictItem(", $p)
  $limit = if ($nextItem -ge 0) { $nextItem } else { $Text.Length }
  $cpos = $Text.IndexOf("choices:", $p)
  $br = $Text.IndexOf("[", $cpos)
  $i = $br + 1
  $depth = 1
  $len = $Text.Length
  while ($i -lt $len -and $depth -gt 0) {
    $ch = $Text[$i]
    if ($ch -eq [char]39) { $i = (Get-DartStringEnd $Text $i) + 1; continue }
    if ($ch -eq [char]91) { $depth++; $i++; continue }
    if ($ch -eq [char]93) { $depth--; if ($depth -eq 0) { break }; $i++; continue }
    $i++
  }
  return @{ Start = $br; End = $i }
}
function Format-ChoicesBlock([string]$OriginalFull, [int]$BrStart, [int]$BrEnd, [string[]]$NewChoices) {
  $old = $OriginalFull.Substring($BrStart, $BrEnd - $BrStart + 1)
  $isMulti = $old.Contains("`n")
  $hasCRLF = $old.Contains("`r`n")
  $eol = if ($hasCRLF) { "`r`n" } else { "`n" }
  $hasTrailingComma = $old -match ",\s*\]"
  $m = [regex]::Match($old, "\[[ \t]*\r?\n([ \t]+)")
  $indent = if ($m.Success) { $m.Groups[1].Value } else { "        " }
  $m2 = [regex]::Match($old, "\r?\n([ \t]+)\]")
  $closeIndent = if ($m2.Success) { $m2.Groups[1].Value } else { "      " }
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.Append("[" + $eol)
  for ($i=0; $i -lt $NewChoices.Count; $i++) {
    $comma = ","
    if ($i -eq $NewChoices.Count - 1 -and -not $hasTrailingComma) { $comma = "" }
    [void]$sb.Append($indent + "'" + $NewChoices[$i] + "'" + $comma + $eol)
  }
  [void]$sb.Append($closeIndent + "]")
  return $sb.ToString()
}
foreach ($row in $payload.choices) {
  $path = Join-Path $srcDir $row.file
  $text = [IO.File]::ReadAllText($path, $utf8)
  $span = Find-ChoicesSpan $text $row.id
  $newBlock = Format-ChoicesBlock $text $span.Start $span.End @($row.choices)
  $text2 = $text.Remove($span.Start, $span.End - $span.Start + 1).Insert($span.Start, $newBlock)
  [IO.File]::WriteAllText($path, $text2, $utf8)
  $lens = @($row.choices | ForEach-Object { $_.Length })
  Write-Host ("OK {0} lens={1}" -f $row.id, ($lens -join ","))
}