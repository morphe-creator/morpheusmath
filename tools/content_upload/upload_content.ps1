<#
  개념정리 파일 업로드 래퍼.
  기본 DryRun.  실제 업로드:  .\tools\content_upload\upload_content.ps1 -Apply
  자격 증명: -KeyFile 또는 환경 변수 GOOGLE_APPLICATION_CREDENTIALS (저장소 밖 경로)
#>
param([switch]$Apply, [string]$KeyFile, [string]$Only)
$ErrorActionPreference = 'Stop'
if ($KeyFile) { $env:GOOGLE_APPLICATION_CREDENTIALS = (Resolve-Path $KeyFile).Path }
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if ($env:GOOGLE_APPLICATION_CREDENTIALS -and $env:GOOGLE_APPLICATION_CREDENTIALS.StartsWith($repo)) { throw '키 파일이 저장소 안에 있습니다. 저장소 밖으로 옮기세요.' }
$args2 = @((Join-Path $PSScriptRoot 'upload_content.mjs'))
if ($Apply) { $args2 += '--apply' }
if ($Only) { $args2 += @('--only', $Only) }
[Console]::OutputEncoding = [Text.Encoding]::UTF8
node @args2
if ($LASTEXITCODE -ne 0) { throw "업로드 도구 실패 (exit $LASTEXITCODE)" }
