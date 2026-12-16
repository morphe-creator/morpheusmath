param([switch]$StageUnreleased)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$source = Join-Path $repo 'docs/tech_home_pilot'
$dest = Join-Path $repo 'assets/tech_home'
$catalog = [ordered]@{ THM = @(); THH = @() }
$enc = [Text.UTF8Encoding]::new($false)
$paths = @{}
foreach ($f in (Get-ChildItem -LiteralPath $source -File -Recurse -Filter '*.txt')) {
  if ($f.BaseName -notmatch '^TH[MH]-[0-9]{2}$') { continue }
  if ($paths.ContainsKey($f.BaseName)) { throw "Duplicate lesson ID: $($f.BaseName)" }
  $paths[$f.BaseName] = $f
}
$staged = @{}
foreach ($limit in @(@{ prefix='THM'; count=31 }, @{ prefix='THH'; count=17 })) {
  for ($i=1; $i -le $limit.count; $i++) {
    $id = '{0}-{1:00}' -f $limit.prefix,$i
    if (-not $paths.ContainsKey($id)) { throw "Lesson is missing: $id" }
    $f = $paths[$id]
    $raw = [IO.File]::ReadAllText($f.FullName)
    $title = [regex]::Match($raw,'(?m)^@title\s+([^\r\n]+)').Groups[1].Value.Trim()
    if ($title -eq '') { throw "Missing title: $id" }
    $practice = Join-Path $f.DirectoryName ($id+'.practice.txt')
    if ($f.Directory.Name -eq 'batch_03_high') {
      $practice = Join-Path $f.DirectoryName ('practice_v2/'+$id+'.practice.txt')
    }
    if (-not (Test-Path -LiteralPath $practice)) { throw "Practice is missing: $id" }
    $recap = [regex]::Match($raw,'(?m)^정리그림:\s*(assets/tech_home/[^ |]+) ').Groups[1].Value
    # Only stage this unit's designated, checked recap file.
    if ($recap -ne ('assets/tech_home/'+$id+'_F99.png') -and
        $recap -ne ('assets/tech_home/'+$id+'_F99.webp')) { throw "Unexpected recap image: $id" }
    if (-not (Test-Path -LiteralPath (Join-Path $repo $recap))) { throw "Missing recap image: $id" }
    $catalog[$limit.prefix] += [ordered]@{id=$id; title=$title}
    $staged[$id+'.txt'] = $f.FullName
    $staged[$id+'.practice.txt'] = $practice
  }
}
if ($paths.Count -ne ($catalog.THM.Count+$catalog.THH.Count)) {
  throw 'Unexpected source IDs outside planned catalogs'
}
"Preflight: middle={0}; high={1}; sources={2}" -f $catalog.THM.Count,$catalog.THH.Count,$staged.Count
if (-not $StageUnreleased) { return }
$json = ($catalog | ConvertTo-Json -Depth 7) + [Environment]::NewLine
# Check every output before writing any of them. Existing differences are
# preserved rather than overwritten during a later run.
foreach ($name in $staged.Keys) {
  $p = Join-Path $dest $name
  if ((Test-Path -LiteralPath $p) -and
      ((Get-FileHash -LiteralPath $p).Hash -ne (Get-FileHash -LiteralPath $staged[$name]).Hash)) {
    throw "Unstaged edits exist; not overwriting $name"
  }
}
$catalogTarget = Join-Path $dest 'catalog.json'
if ((Test-Path -LiteralPath $catalogTarget) -and [IO.File]::ReadAllText($catalogTarget) -ne $json) {
  throw 'Unstaged edits exist; not overwriting catalog.json'
}
foreach ($name in $staged.Keys) {
  $p = Join-Path $dest $name
  if (-not (Test-Path -LiteralPath $p)) { [IO.File]::Copy($staged[$name],$p) }
}
if (-not (Test-Path -LiteralPath $catalogTarget)) {
  [IO.File]::WriteAllText($catalogTarget,$json,$enc)
}
'Staged files only. No asset manifest change, classroom exposure, or release.'
