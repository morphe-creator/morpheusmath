# Fix obvious typos in official Word files (project + OneDrive).
# Backs up first as .bak_20261113typo. Does not change math or ambiguous phrasing.
param()
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$projDer = "C:\Users\janghwi\StudioProjects\morpheusmath\docs\math_operations\levels\고등\미분"
$projInt = "C:\Users\janghwi\StudioProjects\morpheusmath\docs\math_operations\levels\고등\적분"
$odDer = "C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\Word_20261110\미분_23단원"
$odInt = "C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\Word_20261110\적분_26단원"
$logPath = "C:\Users\janghwi\StudioProjects\morpheusmath\docs\pdf_release\20261113\typo_fix_log.txt"

$wdFindContinue = 1
$wdReplaceAll = 2
$wdDoNotSaveChanges = 0
$wdAlertNone = 0
$wdCharacter = 1
$wdAlignParagraphCenter = 1
$wdCollapseEnd = 0
$wdLineSpaceSingle = 0

$replacements = @(
  @{ Find = "평균변화율는"; Replace = "평균변화율은" },
  @{ Find = "평균변화율를"; Replace = "평균변화율을" },
  @{ Find = "평균변화율와"; Replace = "평균변화율과" },
  @{ Find = "값는"; Replace = "값은" },
  @{ Find = "값를"; Replace = "값을" },
  @{ Find = "이라고 불러."; Replace = "이라고 불러요." },
  @{ Find = "뭐라고 불러?"; Replace = "뭐라고 불러요?" },
  @{ Find = "27를"; Replace = "27을" },
  @{ Find = "8와"; Replace = "8과" }
)

$targets = @(
  (Join-Path $projDer "1. 미분계수의 뜻.docx"),
  (Join-Path $projDer "2. 도함수.docx"),
  (Join-Path $projDer "3. 미분가능과 연속.docx"),
  (Join-Path $projDer "4. 그래프에서 극한·연속·미분가능 판정.docx"),
  (Join-Path $projDer "14. 그래프와 실근의 개수.docx"),
  (Join-Path $projDer "15. 최대·최소와 방정식·부등식 활용.docx"),
  (Join-Path $projInt "01. 부정적분의 뜻.docx"),
  (Join-Path $projInt "07. 정적분의 뜻.docx"),
  (Join-Path $projInt "25. 적분 통합 모의 (기본 20문항).docx"),
  (Join-Path $projInt "26. 적분 통합 모의 [심화 15문항].docx"),
  (Join-Path $odDer "1. 미분계수의 뜻.docx"),
  (Join-Path $odDer "2. 도함수.docx"),
  (Join-Path $odDer "3. 미분가능과 연속.docx"),
  (Join-Path $odDer "4. 그래프에서 극한·연속·미분가능 판정.docx"),
  (Join-Path $odDer "14. 그래프와 실근의 개수.docx"),
  (Join-Path $odDer "15. 최대·최소와 방정식·부등식 활용.docx"),
  (Join-Path $odInt "01. 부정적분의 뜻.docx"),
  (Join-Path $odInt "07. 정적분의 뜻.docx"),
  (Join-Path $odInt "25. 적분 통합 모의 (기본 20문항).docx"),
  (Join-Path $odInt "26. 적분 통합 모의 [심화 15문항].docx")
)

function Write-Log([string]$msg) {
  $line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $msg"
  Add-Content -LiteralPath $logPath -Value $line -Encoding UTF8
  Write-Host $line
}

function Backup-File([string]$path) {
  $bak = $path + ".bak_20261113typo"
  if (-not (Test-Path -LiteralPath $bak)) {
    Copy-Item -LiteralPath $path -Destination $bak
    Write-Log "BACKUP $bak"
  } else {
    Write-Log "BACKUP exists $bak"
  }
}

function Replace-InDoc($doc, $findText, $replText) {
  $rng = $doc.Content
  $f = $rng.Find
  $f.ClearFormatting() | Out-Null
  $f.Replacement.ClearFormatting() | Out-Null
  $f.Text = $findText
  $f.Replacement.Text = $replText
  $f.Forward = $true
  $f.Wrap = $wdFindContinue
  $f.Format = $false
  $f.MatchCase = $true
  $f.MatchWholeWord = $false
  $f.MatchWildcards = $false
  $f.MatchSoundsLike = $false
  $f.MatchAllWordForms = $false
  $null = $f.Execute($findText, $true, $false, $false, $false, $false, $true, $wdFindContinue, $false, $replText, $wdReplaceAll)
  # Count remaining / estimate: use another find without replace to count leftover
}

function Count-InDoc($doc, $findText) {
  $cnt = 0
  $rng = $doc.Content
  $f = $rng.Find
  $f.ClearFormatting() | Out-Null
  $f.Text = $findText
  $f.Forward = $true
  $f.Wrap = 0  # wdFindStop
  $f.Format = $false
  $f.MatchCase = $true
  $f.MatchWholeWord = $false
  $f.MatchWildcards = $false
  $found = $f.Execute()
  while ($found) {
    $cnt++
    $found = $f.Execute()
  }
  return $cnt
}

if (Test-Path -LiteralPath $logPath) { Remove-Item -LiteralPath $logPath -Force }

foreach ($p in $targets) {
  if (-not (Test-Path -LiteralPath $p)) { throw "Missing target: $p" }
}

# Backup all first
foreach ($p in $targets) { Backup-File $p }

$word = $null
try {
  $word = New-Object -ComObject Word.Application
  $word.Visible = $false
  $word.DisplayAlerts = $wdAlertNone
  try { $word.ScreenUpdating = $false } catch {}
  Write-Log ("Word version=" + $word.Version)

  foreach ($path in $targets) {
    Write-Log "EDIT $path"
    $doc = $word.Documents.Open($path, $false, $false, $false)
    $any = $false
    foreach ($rep in $replacements) {
      $before = Count-InDoc $doc $rep.Find
      if ($before -gt 0) {
        # reset selection to start
        $doc.Content.Select() | Out-Null
        $word.Selection.HomeKey(6) | Out-Null  # wdStory=6
        Replace-InDoc $doc $rep.Find $rep.Replace
        $after = Count-InDoc $doc $rep.Find
        $afterNew = Count-InDoc $doc $rep.Replace
        Write-Log ("  '{0}' -> '{1}'  before={2} leftover_old={3} new_count={4}" -f $rep.Find, $rep.Replace, $before, $after, $afterNew)
        if ($after -ne 0) { throw "Replacement leftover in $path : $($rep.Find)" }
        $any = $true
      }
    }
    if ($any) {
      $doc.Save() | Out-Null
      Write-Log "  SAVED"
    } else {
      Write-Log "  no matches (unexpected)"
    }
    $doc.Close($wdDoNotSaveChanges) | Out-Null
  }
} finally {
  if ($word -ne $null) {
    try { $word.Quit() } catch {}
    try { [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null } catch {}
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
  }
}
Write-Log "DONE typo fixes"
