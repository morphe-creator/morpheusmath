$symbols = @('①', '②', '③', '④', '⑤')
$rows = @()
foreach ($path in Get-ChildItem 'lib/features/social/data/social_integrated_unit*.dart' | Sort-Object Name) {
  $text = Get-Content $path -Raw
  foreach ($block in [regex]::Matches($text, '(?s)SocialQuestion\(.*?(?=\n\s*SocialQuestion\(|\n\s*\],\s*\n\s*practiceQuestions:)')) {
    $value = $block.Value
    $idMatch = [regex]::Match($value, "id:\s*'''([^']*MC-[^']*)'''")
    if (-not $idMatch.Success) { continue }
    $answerMatch = [regex]::Match($value, 'answerIndex:\s*(\d+)')
    $choicesMatch = [regex]::Match($value, '(?s)choices:\s*const\s*\[(.*?)\]')
    if (-not $answerMatch.Success -or -not $choicesMatch.Success) { continue }
    $choices = @([regex]::Matches($choicesMatch.Groups[1].Value, "'''(.*?)'''", 'Singleline') | ForEach-Object { $_.Groups[1].Value })
    if ($choices.Count -ne 5) { continue }
    $lengths = @($choices | ForEach-Object { ([regex]::Replace($_, '\s', '')).Length })
    $max = ($lengths | Measure-Object -Maximum).Maximum
    $answerIndex = [int]$answerMatch.Groups[1].Value
    $rows += [pscustomobject]@{
      file = $path.Name
      id = $idMatch.Groups[1].Value
      answer = $symbols[$answerIndex]
      lengths = ($lengths -join ',')
      longest = ($lengths[$answerIndex] -eq $max)
      ties = (@($lengths | Where-Object { $_ -eq $max }).Count -gt 1)
    }
  }
}
$rows | ConvertTo-Json -Depth 3
Write-Output "TOTAL=$($rows.Count)"
Write-Output "LONGEST=$(@($rows | Where-Object { $_.longest }).Count)"
