param([Parameter(Mandatory=$true)][string]$Zip)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = (Resolve-Path -LiteralPath $Zip).Path
$target = Join-Path $root 'docs/science_concepts/sci2_final'
$manifest = Join-Path $root 'pubspec.yaml'
$sourceManifest = [IO.File]::ReadAllText($manifest)
$anchor = '    - docs/science_concepts/sci1_final/'
$entry = '    - docs/science_concepts/sci2_final/'
if (Test-Path -LiteralPath $target) { throw 'A revised directory exists; will not overwrite it.' }
if (-not $sourceManifest.Contains($anchor) -or $sourceManifest.Contains($entry)) { throw 'Unexpected Flutter asset manifest.' }
$nl = [regex]::Match($sourceManifest,"\r?\n").Value
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('mopeschool-sci2-' + [Guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $tmp
$staged = Join-Path $tmp 'staged'
$null = New-Item -ItemType Directory -Path $staged
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($source)
try {
    foreach ($i in (1..19)) {
        $id = 'SCI2-{0:00}' -f $i
        $items = @{
            "개념개정/$id.txt" = "$id.txt"
            "개념개정/${id}_핵심정리.txt" = "${id}_summary.txt"
            "평가신규/${id}_평가제안.json" = "${id}_assessment.json"
            "인포그래픽/${id}_summary.webp" = "${id}_summary.webp"
        }
        foreach ($key in $items.Keys) {
            $item = $archive.GetEntry($key)
            if ($null -eq $item -or $item.Length -le 12 -or $item.Length -gt 1000000) {
                throw "Missing or unexpected archive entry: $key"
            }
            $dst = Join-Path $staged $items[$key]
            [IO.Compression.ZipFileExtensions]::ExtractToFile($item,$dst,$false)
            if ($dst.EndsWith('_assessment.json')) {
                $q = Get-Content -LiteralPath $dst -Raw -Encoding UTF8 | ConvertFrom-Json
                if ($q.unit -cne $id -or $q.ox.Count -ne 6 -or $q.questions.Count -ne 12) {
                    throw "Assessment pack mismatch: $id"
                }
            } elseif ($dst.EndsWith('.webp')) {
                $b = [IO.File]::ReadAllBytes($dst)
                if ([Text.Encoding]::ASCII.GetString($b,0,4) -cne 'RIFF' -or [Text.Encoding]::ASCII.GetString($b,8,4) -cne 'WEBP') {
                    throw "Image format mismatch: $id"
                }
            } elseif ($key -eq "개념개정/$id.txt") {
                $raw = [IO.File]::ReadAllText($dst)
                if ($raw -notmatch ('(?m)^@unit '+$id+'\s*$')) { throw "Manuscript unit mismatch: $id" }
            }
        }
    }
} finally {
    $archive.Dispose()
}
$null = New-Item -ItemType Directory -Path $target
Copy-Item -LiteralPath @(Get-ChildItem -LiteralPath $staged -File | ForEach-Object FullName) -Destination $target
[IO.File]::WriteAllText($manifest,$sourceManifest.Replace($anchor,$anchor+$nl+$entry),[Text.UTF8Encoding]::new($false))
Write-Output 'Imported 19 manuscripts, 19 summaries, 19 assessments and 19 WebP assets into separate SCI2 revision directory.'
