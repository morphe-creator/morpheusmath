param(
    [string]$DocxDir = "docs\english_grammar\server_content\docx",
    [string]$PdfDir = "docs\english_grammar\server_content\pdf"
)

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path -Parent $PSScriptRoot
$sourceDir = [IO.Path]::GetFullPath((Join-Path $projectRoot $DocxDir))
$targetDir = [IO.Path]::GetFullPath((Join-Path $projectRoot $PdfDir))
$stamp = "20261101"

function Backup-ExistingFile([string]$path) {
    foreach ($code in [char[]](97..122)) {
        $candidate = "$path.bak_$stamp$code"
        if (-not (Test-Path -LiteralPath $candidate)) {
            Copy-Item -LiteralPath $path -Destination $candidate
            return $candidate
        }
    }
    throw "Backup suffix exhausted: $path"
}

$word = $null
$converted = 0
try {
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $word.DisplayAlerts = 0

    Get-ChildItem -LiteralPath $sourceDir -Filter "*.docx" | Sort-Object Name | ForEach-Object {
        $pdfPath = Join-Path $targetDir ($_.BaseName + ".pdf")
        if (Test-Path -LiteralPath $pdfPath) {
            Backup-ExistingFile $pdfPath | Out-Null
        }
        $document = $word.Documents.Open($_.FullName, $false, $true)
        try {
            # wdFormatPDF = 17
            $document.SaveAs2($pdfPath, 17)
            $converted++
        }
        finally {
            $document.Close($false)
            [Runtime.InteropServices.Marshal]::ReleaseComObject($document) | Out-Null
        }
    }
}
finally {
    if ($null -ne $word) {
        $word.Quit()
        [Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
    }
    [GC]::Collect()
    [GC]::WaitForPendingFinalizers()
}

Write-Output "converted=$converted source=$sourceDir target=$targetDir"
