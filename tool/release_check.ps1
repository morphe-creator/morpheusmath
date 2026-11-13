<#
.SYNOPSIS
  MorpheusMath pre-release safety check (read-only). Never prints secret values.
.PARAMETER Aab
  Optional path to a built .aab/.apk. Its signer certificate is inspected with keytool
  and the check FAILs if the signer is "Android Debug". Only the SHA-1 is printed.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tool\release_check.ps1
  powershell -ExecutionPolicy Bypass -File tool\release_check.ps1 -Aab build\app\outputs\bundle\release\app-release.aab
#>
param([string]$Aab = '')

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$script:fails = 0
$script:oks = 0

function Ok([string]$m)   { $script:oks++;   Write-Host "OK   $m" -ForegroundColor Green }
function Fail([string]$m) { $script:fails++; Write-Host "FAIL $m" -ForegroundColor Red }
function Info([string]$m) { Write-Host "     $m" -ForegroundColor DarkGray }
function Section([string]$m) { Write-Host ""; Write-Host "== $m ==" -ForegroundColor Cyan }
function ReadText([string]$p) { [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8) }

# ---------------------------------------------------------------- 1) Signing
Section '1) Signing (android/key.properties)'
$kpPath = Join-Path $root 'android\key.properties'
if (-not (Test-Path -LiteralPath $kpPath)) {
  Fail 'android/key.properties is missing -> release would be signed with the DEBUG key (updates impossible, reinstall = data loss)'
} else {
  Ok 'android/key.properties exists'
  $kp = @{}
  foreach ($line in (ReadText $kpPath) -split "`r?`n") {
    $t = $line.Trim()
    if ($t -eq '' -or $t.StartsWith('#')) { continue }
    $i = $t.IndexOf('=')
    if ($i -lt 1) { continue }
    $kp[$t.Substring(0, $i).Trim()] = $t.Substring($i + 1).Trim()
  }
  foreach ($k in 'keyAlias', 'storePassword', 'keyPassword', 'storeFile') {
    if ($kp.ContainsKey($k) -and $kp[$k] -ne '') { Ok "key.properties has '$k' (value not shown)" }
    else { Fail "key.properties is missing or empty: '$k'" }
  }
  if ($kp.ContainsKey('storeFile') -and $kp['storeFile'] -ne '') {
    # android/app/build.gradle.kts: storeFile = rootProject.file(it)  -> relative to android/
    $sf = $kp['storeFile']
    $abs = [System.IO.Path]::IsPathRooted($sf)
    $viaRoot = if ($abs) { $sf } else { Join-Path (Join-Path $root 'android') $sf }
    $viaApp  = if ($abs) { $sf } else { Join-Path (Join-Path $root 'android\app') $sf }
    if (Test-Path -LiteralPath $viaRoot -PathType Leaf) {
      $kind = if ($abs) { 'absolute path' } else { 'relative to android/ (how Gradle resolves it)' }
      Ok "storeFile resolves to an existing file: $kind"
    } elseif (Test-Path -LiteralPath $viaApp -PathType Leaf) {
      Fail 'storeFile exists only relative to android/app, but Gradle resolves it relative to android/ (rootProject.file) -> build would fail'
    } else {
      Fail 'storeFile does not resolve to an existing file (checked android/ like Gradle, and android/app)'
    }
  }
  $gradle = ReadText (Join-Path $root 'android\app\build.gradle.kts')
  if ($gradle -match 'rootProject\.file\(\s*it\s*\)') { Info 'build.gradle.kts resolves storeFile via rootProject.file(it) = relative to android/' }
  else { Fail 'build.gradle.kts no longer uses rootProject.file(it) for storeFile - re-verify path resolution' }
}

# ---------------------------------------------------------------- 2) Version
Section '2) Version (pubspec vs AppLaunchConfig)'
$pub = ReadText (Join-Path $root 'pubspec.yaml')
$pv = [regex]::Match($pub, '(?m)^version:\s*([0-9][0-9A-Za-z\.\-]*)\+(\d+)\s*$')
$alc = ReadText (Join-Path $root 'lib\core\constants\app_launch_config.dart')
$av = [regex]::Match($alc, "(?m)static\s+const\s+appVersion\s*=\s*'([^']+)'")
$ab = [regex]::Match($alc, '(?m)static\s+const\s+buildNumber\s*=\s*(\d+)\s*;')
if (-not $pv.Success) { Fail 'could not read version from pubspec.yaml' }
elseif (-not ($av.Success -and $ab.Success)) { Fail 'could not read appVersion/buildNumber from app_launch_config.dart' }
else {
  $pName = $pv.Groups[1].Value; $pBuild = $pv.Groups[2].Value
  $cName = $av.Groups[1].Value; $cBuild = $ab.Groups[1].Value
  Info "pubspec.yaml            : $pName+$pBuild"
  Info "AppLaunchConfig         : $cName+$cBuild"
  if ($pName -eq $cName) { Ok "version name matches ($pName)" } else { Fail "version name differs: pubspec=$pName AppLaunchConfig=$cName" }
  if ($pBuild -eq $cBuild) { Ok "build number matches ($pBuild)" } else { Fail "build number differs: pubspec=$pBuild AppLaunchConfig=$cBuild" }
}

# ------------------------------------------------- 3) shared_preferences_android
Section '3) shared_preferences_android pin'
$lock = (ReadText (Join-Path $root 'pubspec.lock')) -split "`r?`n"
$ver = $null
for ($i = 0; $i -lt $lock.Count; $i++) {
  if ($lock[$i] -match '^  shared_preferences_android:\s*$') {
    for ($j = $i + 1; $j -lt [Math]::Min($i + 10, $lock.Count); $j++) {
      if ($lock[$j] -match '^\s+version:\s*"([^"]+)"') { $ver = $Matches[1]; break }
    }
    break
  }
}
if (-not $ver) { Fail 'shared_preferences_android not found in pubspec.lock' }
elseif ($ver -eq '2.4.28') { Ok 'pubspec.lock resolves shared_preferences_android 2.4.28' }
else { Fail "pubspec.lock resolves shared_preferences_android $ver (expected 2.4.28)" }

# ------------------------------------------------------------ 4) Login config
Section '4) Login / sign-in config'
$gradleText = ReadText (Join-Path $root 'android\app\build.gradle.kts')
$appId = [regex]::Match($gradleText, 'applicationId\s*=\s*"([^"]+)"')
$expected = 'com.morpheus_academy.app'
if ($appId.Success -and $appId.Groups[1].Value -eq $expected) { Ok "applicationId is $expected" }
else { Fail "applicationId in build.gradle.kts is not $expected" }

$gsPath = Join-Path $root 'android\app\google-services.json'
if (-not (Test-Path -LiteralPath $gsPath)) { Fail 'android/app/google-services.json is missing' }
else {
  $gs = (ReadText $gsPath) | ConvertFrom-Json
  $client = @($gs.client | Where-Object { $_.client_info.android_client_info.package_name -eq $expected })
  if ($client.Count -ge 1) { Ok "google-services.json has a client for package $expected" }
  else { Fail "google-services.json has no client for package $expected" }
  if ($client.Count -ge 1) {
    $hashes = @($client[0].oauth_client | Where-Object { $_.android_info -and $_.android_info.certificate_hash })
    $n = $hashes.Count
    if ($n -ge 3) { Ok "google-services.json oauth certificate_hash entries: $n (>= 3)" }
    else { Fail "google-services.json oauth certificate_hash entries: $n (need >= 3: debug/upload/Play app signing)" }
  }
}

$pg = ReadText (Join-Path $root 'android\app\proguard-rules.pro')
$pgLines = @($pg -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' -and -not $_.StartsWith('#') })
$required = @(
  '-keep class io.flutter.plugins.** { *; }',
  '-keep class io.flutter.plugins.sharedpreferences.** { *; }',
  '-keep class dev.flutter.pigeon.** { *; }',
  '-keep class io.flutter.embedding.** { *; }',
  '-keep class androidx.datastore.** { *; }',
  # GMS narrowed 2026-10-31 (step 1): public gms.* packages only; gms.internal.** intentionally NOT kept.
  '-keep class com.google.android.gms.actions.** { *; }',
  '-keep class com.google.android.gms.ads.** { *; }',
  '-keep class com.google.android.gms.ads_identifier.** { *; }',
  '-keep class com.google.android.gms.appset.** { *; }',
  '-keep class com.google.android.gms.auth.** { *; }',
  '-keep class com.google.android.gms.base.** { *; }',
  '-keep class com.google.android.gms.cloudmessaging.** { *; }',
  '-keep class com.google.android.gms.common.** { *; }',
  '-keep class com.google.android.gms.dynamic.** { *; }',
  '-keep class com.google.android.gms.dynamite.** { *; }',
  '-keep class com.google.android.gms.fido.** { *; }',
  '-keep class com.google.android.gms.location.** { *; }',
  '-keep class com.google.android.gms.measurement.** { *; }',
  '-keep class com.google.android.gms.measurement_base.** { *; }',
  '-keep class com.google.android.gms.security.** { *; }',
  '-keep class com.google.android.gms.signin.** { *; }',
  '-keep class com.google.android.gms.stats.** { *; }',
  '-keep class com.google.android.gms.tasks.** { *; }',
  '-keep class com.google.firebase.** { *; }'
)
foreach ($r in $required) {
  if ($pgLines -contains $r) { Ok "proguard keeps: $($r -replace '^-keep class ','' -replace ' \{ \*; \}$','')" }
  else { Fail "proguard-rules.pro is missing: $r" }
}

# ------------------------------------------------------------ 5) AAB signature
Section '5) AAB/APK signer (-Aab)'
if ($Aab -eq '') {
  Info 'skipped (pass -Aab <path> to verify the built bundle is not debug-signed)'
} else {
  $aabPath = if ([System.IO.Path]::IsPathRooted($Aab)) { $Aab } else { Join-Path (Get-Location).Path $Aab }
  if (-not (Test-Path -LiteralPath $aabPath -PathType Leaf)) { Fail "AAB/APK not found: $Aab" }
  else {
    $keytool = $null
    if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME 'bin\keytool.exe'))) { $keytool = Join-Path $env:JAVA_HOME 'bin\keytool.exe' }
    if (-not $keytool) {
      foreach ($c in @('C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe',
                       (Join-Path $env:LOCALAPPDATA 'Programs\Android Studio\jbr\bin\keytool.exe'))) {
        if (Test-Path $c) { $keytool = $c; break }
      }
    }
    if (-not $keytool) { $cmd = Get-Command keytool -ErrorAction SilentlyContinue; if ($cmd) { $keytool = $cmd.Source } }
    if (-not $keytool) { Fail 'keytool not found (set JAVA_HOME or install Android Studio)' }
    else {
      $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
      $out = & $keytool '-J-Duser.language=en' -printcert -jarfile $aabPath 2>&1 | ForEach-Object { "$_" }
      $ErrorActionPreference = $prev
      $text = $out -join "`n"
      $owner = [regex]::Match($text, '(?m)^\s*Owner:\s*(.+)$')
      $sha1 = [regex]::Match($text, '(?m)^\s*SHA1:\s*([0-9A-Fa-f:]+)')
      if (-not $owner.Success) { Fail 'no signer found (unsigned or unreadable bundle)' }
      else {
        if ($sha1.Success) { Info "signer SHA-1: $($sha1.Groups[1].Value)" }
        if ($owner.Groups[1].Value -match 'CN=Android Debug') { Fail 'bundle is signed with the Android DEBUG key' }
        else { Ok 'bundle signer is not "Android Debug"' }
      }
    }
  }
}

# ---------------------------------------------------------------- summary
Write-Host ""
if ($script:fails -gt 0) {
  Write-Host "RESULT: $($script:fails) FAIL, $($script:oks) OK" -ForegroundColor Red
  exit 1
}
Write-Host "RESULT: all checks passed ($($script:oks) OK)" -ForegroundColor Green
exit 0