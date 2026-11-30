$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$symbols = @('①', '②', '③', '④', '⑤')
$rows = @()

function Get-DocText([string]$path) {
  $zip = [IO.Compression.ZipFile]::OpenRead((Resolve-Path $path))
  try {
    $entry = $zip.GetEntry('word/document.xml')
    $reader = New-Object IO.StreamReader($entry.Open())
    try { $xml = $reader.ReadToEnd() } finally { $reader.Close() }
  } finally { $zip.Dispose() }
  $text = [regex]::Replace($xml, '<w:tab[^>]*/>', ' ')
  $text = [regex]::Replace($text, '</w:p>', "`n")
  $text = [regex]::Replace($text, '<[^>]+>', '')
  return [System.Net.WebUtility]::HtmlDecode($text)
}

for ($i = 1; $i -le 16; $i++) {
  $unit = $i.ToString('00')
  $path = "assets/social/int2/INT2-$unit`_문제은행.docx"
  $text = Get-DocText $path
  $title = ([regex]::Match($text, "INT2-$unit[^`n]*")).Value.Trim()

  $start = $text.IndexOf('대표 연결 객관식')
  if ($start -lt 0) { $start = $text.LastIndexOf('대표 객관식') }
  if ($start -lt 0) { continue }

  $endCandidates = @()
  foreach ($marker in @('문제은행 정답', '대표 객관식 정답', '대표 객관식 해설', '대표 연결 객관식 해설', '정답 및 해설', '정답과 핵심 해설')) {
    $position = $text.IndexOf($marker, $start + 5)
    if ($position -ge 0) { $endCandidates += $position }
  }
  $end = if ($endCandidates.Count -gt 0) { ($endCandidates | Measure-Object -Minimum).Minimum } else { $text.Length }
  $section = $text.Substring($start, $end - $start)
  $answerText = $text.Substring($end)

  $answers = @{}
  $answerMatch = [regex]::Match($answerText, '대표 객관식 정답:\s*([①②③④⑤0-9,\s]+)')
  if ($answerMatch.Success) {
    $answerTokens = $answerMatch.Groups[1].Value -split '[,\s]+' | Where-Object { $_ }
    for ($q = 0; $q -lt $answerTokens.Count; $q++) {
      $token = $answerTokens[$q]
      $answers[$q + 1] = if ($token -match '^[1-5]$') { $symbols[[int]$token - 1] } else { $token }
    }
  }
  foreach ($match in [regex]::Matches($answerText, '(?:객관식|대표 연결 객관식 해설)\s*(\d+)\s*[:.]\s*([①②③④⑤])')) {
    $answers[[int]$match.Groups[1].Value] = $match.Groups[2].Value
  }
  foreach ($match in [regex]::Matches($answerText, '(?m)^(\d+)\.\s*([①②③④⑤])')) {
    $answers[[int]$match.Groups[1].Value] = $match.Groups[2].Value
  }

  foreach ($question in [regex]::Matches($section, '(?ms)(?:^|\n)(\d+)\.\s+(.*?)(?=(?:\n\d+\.\s+)|\z)')) {
    $number = [int]$question.Groups[1].Value
    $body = $question.Groups[2].Value
    $options = @()
    for ($k = 0; $k -lt 5; $k++) {
      $pattern = if ($k -lt 4) {
        [regex]::Escape($symbols[$k]) + '\s*(.*?)\s*' + [regex]::Escape($symbols[$k + 1])
      } else {
        [regex]::Escape($symbols[$k]) + '\s*(.*)$'
      }
      $option = [regex]::Match($body, $pattern, 'Singleline')
      $options += if ($option.Success) { $option.Groups[1].Value.Trim() } else { '' }
    }
    if (@($options | Where-Object { $_ -ne '' }).Count -ne 5) { continue }

    $lengths = @($options | ForEach-Object { ([regex]::Replace($_, '\s', '')).Length })
    $maximum = ($lengths | Measure-Object -Maximum).Maximum
    $longest = @()
    for ($k = 0; $k -lt 5; $k++) {
      if ($lengths[$k] -eq $maximum) { $longest += $symbols[$k] }
    }
    $answer = $answers[$number]
    $rows += [pscustomobject]@{
      unit = $unit
      title = $title
      question = $number
      answer = $answer
      longest = ($longest -join ',')
      tie = ($longest.Count -gt 1)
      isLongest = ($longest -contains $answer)
    }
  }
}

$summary = $rows | Group-Object unit | ForEach-Object {
  $group = $_.Group
  $hit = @($group | Where-Object { $_.isLongest }).Count
  [pscustomobject]@{
    unit = $_.Name
    title = $group[0].title
    questions = $group.Count
    longestAnswer = $hit
    rate = [math]::Round(100 * $hit / $group.Count, 1)
    ties = @($group | Where-Object { $_.tie }).Count
  }
}

$summary | ConvertTo-Json -Depth 3
Write-Output "TOTAL_QUESTIONS=$($rows.Count)"
Write-Output "TOTAL_LONGEST_ANSWER=$(@($rows | Where-Object { $_.isLongest }).Count)"
Write-Output "TOTAL_UNIQUE_MAX_QUESTIONS=$(@($rows | Where-Object { -not $_.tie }).Count)"
Write-Output "TOTAL_UNIQUE_MAX_HITS=$(@($rows | Where-Object { (-not $_.tie) -and $_.isLongest }).Count)"
