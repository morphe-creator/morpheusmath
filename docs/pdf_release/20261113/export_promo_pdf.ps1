# Promo PDF export for morpheusmath calculus Word files.
# Edits only copies under docs\pdf_release\20261113\_docx. Never touches originals.
# Requires Microsoft Word (COM). Run: powershell -NoProfile -ExecutionPolicy Bypass -File this.ps1 [-Trial]
param(
  [switch]$Trial,
  [string[]]$Only = @()
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$base = "C:\Users\janghwi\StudioProjects\morpheusmath"
$root = Join-Path $base "docs\pdf_release\20261113"
$logPath = Join-Path $root "convert_log.txt"
$origDer = Join-Path $base "docs\math_operations\levels\고등\미분"
$origInt = Join-Path $base "docs\math_operations\levels\고등\적분"

$line1 = "이 자료는 모페스쿨 학습 자료입니다."
$line2 = "스토어(Google Play)에서 「모페스쿨」을 검색하면 앱에서 더 많은 개념 설명과 문제를 받을 수 있어요."
$line3 = "© 모페스쿨"

$wdHeaderFooterPrimary = 1
$wdAlignParagraphCenter = 1
$wdCollapseEnd = 0
$wdFieldPage = 33
$wdCharacter = 1
$wdStatisticPages = 2
$wdDoNotSaveChanges = 0
$wdExportFormatPDF = 17
$wdExportOptimizeForPrint = 0
$wdExportAllDocument = 0
$wdExportDocumentContent = 0
$wdExportCreateHeadingBookmarks = 1
$wdLineSpaceSingle = 0
$wdAlertNone = 0
$wdOpenFormatAuto = 0
$gray = 8947848  # #888888 (R=G=B, so RGB==BGR)

function Write-Log([string]$msg) {
  $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
  $line = "$ts  $msg"
  Add-Content -LiteralPath $logPath -Value $line -Encoding UTF8
  Write-Host $line
}

function Get-PdfFileName([string]$baseName, [string]$subject) {
  if ($baseName -match "^(\d+)\.\s*(.+)$") {
    $num = [int]$Matches[1]
    $title = $Matches[2]
    return ("{0}{1:D2}_{2}.pdf" -f $subject, $num, $title)
  }
  throw "Unexpected source name: $baseName"
}

function Style-Gray9($range, [double]$size) {
  $range.Font.Name = "Malgun Gothic"
  $range.Font.NameFarEast = "맑은 고딕"
  $range.Font.Size = $size
  $range.Font.Color = $gray
  $range.Font.Bold = $false
}

function Get-ExistingFooterUnit($doc) {
  $footer = $doc.Sections.Item(1).Footers.Item($wdHeaderFooterPrimary)
  $t = $footer.Range.Text
  if ($null -eq $t) { return $null }
  $t = $t -replace "[\r\a\u0007]", ""
  if ($t -match "\|") {
    $unit = ($t -split "\|", 2)[0].Trim()
    $unit = $unit -replace "^모페스쿨\s*·\s*", ""
    if ([string]::IsNullOrWhiteSpace($unit)) { return $null }
    if ($unit -match "^\d+$") { return $null }
    return $unit
  }
  return $null
}

function Set-PromoFooter($doc) {
  $unit = Get-ExistingFooterUnit $doc
  if ([string]::IsNullOrWhiteSpace($unit)) {
    $prefix = "모페스쿨 · "
  } else {
    $prefix = "모페스쿨 · $unit   |   "
  }

  $footer = $doc.Sections.Item(1).Footers.Item($wdHeaderFooterPrimary)
  try { $footer.LinkToPrevious = $false } catch {}
  $rng = $footer.Range
  $rng.Delete() | Out-Null
  $rng = $footer.Range
  $rng.ParagraphFormat.Alignment = $wdAlignParagraphCenter
  $rng.ParagraphFormat.SpaceBefore = 0
  $rng.ParagraphFormat.SpaceAfter = 0

  $insert = $footer.Range
  $insert.MoveEnd($wdCharacter, -1) | Out-Null
  $insert.Text = $prefix
  Style-Gray9 $insert 9

  $after = $footer.Range
  $after.MoveEnd($wdCharacter, -1) | Out-Null
  $after.Collapse($wdCollapseEnd)
  $null = $doc.Fields.Add($after, $wdFieldPage)
  Style-Gray9 $after 9
  # Style the whole footer once more so the PAGE field inherits gray 9pt
  Style-Gray9 $footer.Range 9
  $footer.Range.ParagraphFormat.Alignment = $wdAlignParagraphCenter
  return $prefix
}

function Set-PromoEnding($doc) {
  $n = $doc.Paragraphs.Count
  $toDelete = New-Object System.Collections.Generic.List[int]
  $seenBrand = $false
  for ($i = $n; $i -ge [Math]::Max(1, $n - 10); $i--) {
    $t = $doc.Paragraphs.Item($i).Range.Text
    if ($null -eq $t) { $t = "" }
    $t = ($t -replace "[\r\a\u0007]", "").Trim()
    if ($t -match "모페스쿨") {
      $toDelete.Add($i)
      $seenBrand = $true
    } elseif ($seenBrand -and $t.Length -eq 0) {
      $toDelete.Add($i)
      break
    } elseif ($seenBrand -and $t.Length -gt 0) {
      break
    }
  }
  foreach ($i in ($toDelete | Sort-Object -Descending)) {
    $doc.Paragraphs.Item($i).Range.Delete() | Out-Null
  }

  $specs = @(
    @{ Text = $line1; Size = 9; Before = 18; After = 2 },
    @{ Text = $line2; Size = 9; Before = 0; After = 2 },
    @{ Text = $line3; Size = 8; Before = 0; After = 0 }
  )
  foreach ($spec in $specs) {
    $end = $doc.Content
    $end.Collapse($wdCollapseEnd)
    $end.InsertParagraphAfter() | Out-Null
    $p = $doc.Paragraphs.Last
    $p.Alignment = $wdAlignParagraphCenter
    $p.Range.ParagraphFormat.SpaceBefore = $spec.Before
    $p.Range.ParagraphFormat.SpaceAfter = $spec.After
    $p.Range.ParagraphFormat.LineSpacingRule = $wdLineSpaceSingle
    $inner = $p.Range
    $inner.MoveEnd($wdCharacter, -1) | Out-Null
    $inner.Text = $spec.Text
    Style-Gray9 $inner $spec.Size
    # Keep the three promo lines together so they do not split across pages.
    try { $p.Range.ParagraphFormat.KeepTogether = $true } catch {}
    try { $p.Range.ParagraphFormat.KeepWithNext = $true } catch {}
  }
  # last promo line should not force a following empty page
  try { $doc.Paragraphs.Last.Range.ParagraphFormat.KeepWithNext = $false } catch {}
  return $toDelete.Count
}

function Convert-One($word, $copyPath, $pdfPath) {
  $doc = $null
  try {
    Write-Log "  open $copyPath"
    $doc = $word.Documents.Open($copyPath, $false, $false, $false)
    Write-Log "  footer"
    $prefix = Set-PromoFooter $doc
    Write-Log "  ending"
    $deleted = Set-PromoEnding $doc
    Write-Log "  fields"
    $doc.Fields.Update() | Out-Null
    Write-Log "  save docx"
    $doc.Save() | Out-Null
    if (Test-Path -LiteralPath $pdfPath) {
      Remove-Item -LiteralPath $pdfPath -Force
    }
    Write-Log "  export pdf"
    $doc.ExportAsFixedFormat(
      $pdfPath,
      $wdExportFormatPDF,
      $false,
      $wdExportOptimizeForPrint,
      $wdExportAllDocument,
      0,
      0,
      $wdExportDocumentContent,
      $true,
      $true,
      $wdExportCreateHeadingBookmarks,
      $true,
      $true,
      $false
    )
    $pages = $doc.ComputeStatistics($wdStatisticPages)
    $doc.Close($wdDoNotSaveChanges) | Out-Null
    $doc = $null
    return [pscustomobject]@{ Ok = $true; Pages = $pages; Prefix = $prefix; Deleted = $deleted; Error = $null }
  } catch {
    if ($doc -ne $null) {
      try { $doc.Close($wdDoNotSaveChanges) } catch {}
    }
    return [pscustomobject]@{ Ok = $false; Pages = 0; Prefix = $null; Deleted = 0; Error = $_.Exception.Message }
  }
}

# Jobs
$jobs = @()
$derFiles = Get-ChildItem -LiteralPath (Join-Path $root "_docx\미분") -Filter "*.docx" |
  Sort-Object { [int]($_.BaseName -replace "^(\d+).*", '$1') }
$intFiles = Get-ChildItem -LiteralPath (Join-Path $root "_docx\적분") -Filter "*.docx" |
  Sort-Object { [int]($_.BaseName -replace "^(\d+).*", '$1') }

foreach ($f in $derFiles) {
  $jobs += [pscustomobject]@{
    Copy = $f.FullName
    Pdf  = Join-Path (Join-Path $root "미분") (Get-PdfFileName $f.BaseName "미분")
    Subject = "미분"
    Orig = Join-Path $origDer $f.Name
  }
}
foreach ($f in $intFiles) {
  $jobs += [pscustomobject]@{
    Copy = $f.FullName
    Pdf  = Join-Path (Join-Path $root "적분") (Get-PdfFileName $f.BaseName "적분")
    Subject = "적분"
    Orig = Join-Path $origInt $f.Name
  }
}

if ($Trial) {
  $jobs = @(
    $jobs | Where-Object { $_.Copy -like "*\1. 미분계수의 뜻.docx" }
    $jobs | Where-Object { $_.Copy -like "*\01. 부정적분의 뜻.docx" }
    $jobs | Where-Object { $_.Copy -like "*\04. 도함수로 함수 구하기.docx" }
  )
}

if ($Only -and $Only.Count -gt 0) {
  $jobs = @($jobs | Where-Object {
    $name = [IO.Path]::GetFileName($_.Copy)
    $pdf  = [IO.Path]::GetFileName($_.Pdf)
    $ok = $false
    foreach ($item in $Only) {
      if ($name -like $item -or $pdf -like $item -or $name -eq $item -or $pdf -eq $item) { $ok = $true }
    }
    $ok
  })
  if ($jobs.Count -eq 0) { throw "No jobs matched -Only" }
}

# Safety: copies must exist, originals must remain and not be in the write path
foreach ($j in $jobs) {
  if (-not (Test-Path -LiteralPath $j.Copy)) { throw "Missing copy: $($j.Copy)" }
  if (-not (Test-Path -LiteralPath $j.Orig)) { throw "Missing original: $($j.Orig)" }
  if ($j.Copy -eq $j.Orig) { throw "Refusing to edit original: $($j.Orig)" }
  $resolvedCopy = [IO.Path]::GetFullPath($j.Copy)
  $resolvedOrig = [IO.Path]::GetFullPath($j.Orig)
  if ($resolvedCopy -eq $resolvedOrig) { throw "Copy path equals original: $resolvedOrig" }
  if ($resolvedCopy -notlike "*\pdf_release\20261113\_docx\*") {
    throw "Copy is not in the work folder: $resolvedCopy"
  }
}

Write-Log "START jobs=$($jobs.Count) trial=$Trial"
$word = $null
$okCount = 0
$failCount = 0
$manifest = New-Object System.Collections.Generic.List[string]
$manifest.Add("file`tpages`tsize`tprefix`tstatus")
try {
  $word = New-Object -ComObject Word.Application
  $word.Visible = $false
  $word.DisplayAlerts = $wdAlertNone
  try { $word.ScreenUpdating = $false } catch {}
  Write-Log ("Word version=" + $word.Version)
  foreach ($j in $jobs) {
    $name = [IO.Path]::GetFileName($j.Pdf)
    Write-Log "CONVERT $name"
    $r = Convert-One $word $j.Copy $j.Pdf
    if ($r.Ok -and (Test-Path -LiteralPath $j.Pdf)) {
      $okCount++
      $len = (Get-Item -LiteralPath $j.Pdf).Length
      $manifest.Add("$name`t$($r.Pages)`t$len`t$($r.Prefix)`tOK deleted=$($r.Deleted)")
      Write-Log "OK $name pages=$($r.Pages) size=$len prefix=[$($r.Prefix)] deleted=$($r.Deleted)"
    } else {
      $failCount++
      $manifest.Add("$name`t0`t0`t`tFAIL $($r.Error)")
      Write-Log "FAIL $name $($r.Error)"
    }
  }
} finally {
  if ($word -ne $null) {
    try { $word.Quit() } catch {}
    try { [System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null } catch {}
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
  }
}

$manPath = Join-Path $root "manifest.tsv"
$manifest | Set-Content -LiteralPath $manPath -Encoding UTF8
Write-Log "DONE ok=$okCount fail=$failCount manifest=$manPath"
if ($failCount -gt 0) { exit 1 } else { exit 0 }
