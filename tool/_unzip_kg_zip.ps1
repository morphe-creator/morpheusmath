param(
  [Parameter(Mandatory = $true)][string]$ZipPath,
  [Parameter(Mandatory = $true)][string]$DestDir
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
if (-not (Test-Path -LiteralPath $DestDir)) {
  New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
}
$utf8 = [System.Text.Encoding]::UTF8
$archive = [System.IO.Compression.ZipFile]::Open($ZipPath, 'Read', $utf8)
try {
  foreach ($entry in $archive.Entries) {
    if ([string]::IsNullOrWhiteSpace($entry.Name)) { continue }
    if ($entry.Name.StartsWith('~$')) { continue }
    $dest = Join-Path $DestDir $entry.Name
    $stream = $entry.Open()
    try {
      $out = [System.IO.File]::Create($dest)
      try { $stream.CopyTo($out) } finally { $out.Dispose() }
    } finally { $stream.Dispose() }
  }
} finally {
  $archive.Dispose()
}
