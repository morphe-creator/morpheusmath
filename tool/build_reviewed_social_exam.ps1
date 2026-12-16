param(
  [Parameter(Mandatory=$true)][string]$Source,
  [Parameter(Mandatory=$true)][string]$Unit,
  [Parameter(Mandatory=$true)][string]$OutputPath
)
$ErrorActionPreference='Stop'
if($Unit -notmatch '^INT(?:1-\d{2}|2-(?:\d{2}|07B))$'){throw 'Invalid unit'}
$s=(Get-Content -LiteralPath $Source -Encoding utf8 -Raw) -replace '\r\n',"`n"
$s=[regex]::Replace($s,'(?m)^\[실전([12])-(\d+)\]','[R$1-$2]')
$key='①②③④⑤'
$parts=$s -split '(?m)^## 교사용[^\n]*\n',2
$inline=($parts.Count -eq 1)
$answers=@{}
if(!$inline){
  foreach($a in [regex]::Matches($parts[1],'(?ms)^\[(R[12]-\d+)\] ([①②③④⑤])([^\n]*)\n(.*?)(?=^\[|^##|\z)')){
    $why=[regex]::Match($a.Groups[4].Value,'(?m)^해설: (.+)$').Groups[1].Value.Trim()
    if(!$why){$why=$a.Groups[3].Value.Trim(' ','|')}
    if(!$why -or $answers.ContainsKey($a.Groups[1].Value)){throw "Invalid answer appendix: $($a.Groups[1].Value)"}
    $answers[$a.Groups[1].Value]=@($key.IndexOf($a.Groups[2].Value),$why)
  }
}
$sets=[ordered]@{schoolExam=@();csatStyle=@()}
$seen=@{}
$shared=@{}
foreach($b in [regex]::Matches($parts[0],'(?ms)^\[(?:INT[12]-\d{2}B?-)?(R[12]-\d+)\]([^\n]*)\n(.*?)(?=^\[(?:INT[12]-\d{2}B?-)?R[12]-|^##|\z)')){
  $q=$b.Groups[1].Value
  $body=$b.Groups[3].Value.Trim()
  $opts=@([regex]::Matches($body,'(?m)^([①②③④⑤]) (.+)$'))
  if($opts.Count -ne 5 -or ((-join @($opts|ForEach-Object {$_.Groups[1].Value})) -ne $key) -or $seen.ContainsKey($q)){throw "Invalid or duplicate choices: $q"}
  $choices=@($opts | ForEach-Object {$_.Groups[2].Value.Trim()})
  if(@($choices|Select-Object -Unique).Count -ne 5){throw "Identical choices: $q"}
  $seen[$q]=$true
  $prefix=$body.Substring(0,$opts[0].Index).Trim()
  $prompt=$b.Groups[2].Value.Trim()
  if($inline){
    $prompt=[regex]::Match($prefix,'(?m)^문제:[ \t]*(.+)$').Groups[1].Value.Trim()
    $start=[regex]::Match($prefix,'(?m)^자료:[ \t]*')
    if($start.Success){
      $prefix=($prefix.Substring($start.Index) -split '(?m)^문제:',2)[0].Trim()
      $prefix=$prefix -replace '(?m)^자료:[ \t]*',''
    }else{$prefix=''}
    $a=[regex]::Match($body,'(?m)^정답:[ \t]*([①②③④⑤])')
    if(!$a.Success){throw "Missing answer: $q"}
    $index=$key.IndexOf($a.Groups[1].Value)
    $why=[regex]::Match($body,'(?m)^해설:[ \t]*(.+)$').Groups[1].Value.Trim()
  }else{
    if($prompt.StartsWith('[가]') -and $prefix){
      if($prefix -match '(?s)^(.*?\n)?([^\n]+[?？])$'){
        $bodyMaterial=([string]$Matches[1]).Trim()
        $questionLine=$Matches[2]
        $prefix=(@($prompt,$bodyMaterial) | Where-Object {$_}) -join "`n"
        $prompt=$questionLine
      }else{throw "Cannot separate material from stem: $q"}
    }
    if(!$answers.ContainsKey($q)){throw "Missing answer: $q"}
    $index=$answers[$q][0];$why=$answers[$q][1]
    $a=[regex]::Match($prefix,'(?ms)^\[공통 자료 (F\d+)( 계속)?\][ \t]*(.+)$')
    if($a.Success){
      $group=$a.Groups[1].Value
      if($a.Groups[2].Success){
        if(!$shared.ContainsKey($group)){throw "Missing shared stimulus: $q"}
        $supplement=$a.Groups[3].Value.Trim()
        $prefix=$shared[$group]
        if($supplement -notmatch '^앞의 .*이용하세요\.$'){$prefix+="`n`n"+$supplement}
      }else{$shared[$group]=$prefix}
    }
  }
  if(!$why -or !$prompt -or $index -lt 0){throw "Empty stem/answer: $q"}
  $row=[ordered]@{id="$Unit-$q";source=$prefix;prompt=$prompt;choices=$choices;correctIndex=$index;why=$why}
  $feedback=@([regex]::Matches($body,'(?m)^오답(?: 반응)?[ \t]*([①②③④⑤])[:：]?[ \t]+(.+)$'))
  if($feedback.Count){
    if($feedback.Count -ne 4){throw "Incomplete distractor feedback: $q"}
    $reasons=@('','','','','')
    foreach($w in $feedback){$i=$key.IndexOf($w.Groups[1].Value);if($i -eq $index -or $reasons[$i]){throw "Feedback mismatch: $q"};$reasons[$i]=$w.Groups[2].Value.Trim()}
    $row.wrongReasons=$reasons
  }elseif($inline){throw "Missing distractor feedback: $q"}
  if($q.StartsWith('R1')){$sets.schoolExam+=@($row)}else{
    if(!$prefix){throw "No separate material in fresh set: $q"}
    $sets.csatStyle+=@($row)
  }
}
if($sets.schoolExam.Count -ne 10 -or $sets.csatStyle.Count -ne 10){throw "Expected 10+10 in $Unit"}
foreach($phase in $sets.Keys){
  $stats=@(0,0,0,0,0)
  foreach($q in $sets[$phase]){$stats[$q.correctIndex]++}
  if(@($stats|Where-Object {$_ -ne 2}).Count){throw "Unbalanced keys: $Unit $phase"}
}
Set-Content -LiteralPath $OutputPath -Encoding utf8NoBOM -Value (ConvertTo-Json -InputObject $sets -Depth 8)
"$Unit : 10+10, 5 choices, unique keys, material present in 10 fresh questions";

