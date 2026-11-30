# 사용법: powershell -File pull_state.ps1 [-Tag after_gen]
# 폰의 영어 지문 저장소(english_saved_passages)와 내보낸 Word, 화면을 이 폴더로 가져온다.
param([string]$Tag = (Get-Date -Format 'HHmmss'))
$adb = "C:\Users\janghwi\AppData\Local\Android\Sdk\platform-tools\adb.exe"
$s = "R3CW10NYYET"; $pkg = "com.morpheus_academy.app"
$out = Join-Path $PSScriptRoot $Tag
New-Item -ItemType Directory -Force -Path $out | Out-Null
# 1) 화면
cmd /c "`"$adb`" -s $s exec-out screencap -p > `"$out\screen.png`""
# 2) 지문 저장소 JSON (english_saved_passages 키만 추출, 다른 설정·토큰은 저장하지 않음)
$xml = & $adb -s $s exec-out run-as $pkg cat shared_prefs/FlutterSharedPreferences.xml
[xml]$doc = ($xml -join "`n")
$node = $doc.map.string | Where-Object { $_.name -eq 'flutter.english_saved_passages' }
if ($node) { [System.IO.File]::WriteAllText("$out\english_saved_passages.json", $node.'#text', (New-Object System.Text.UTF8Encoding($false))) }
# 3) 내보낸 Word (app_flutter 아래 *.docx)
$names = & $adb -s $s shell "run-as $pkg ls app_flutter"
foreach ($n in $names) { if ($n -like '*.docx') { cmd /c "`"$adb`" -s $s exec-out run-as $pkg cat `"app_flutter/$n`" > `"$out\$n`"" } }
# 4) logcat 덤프(flutter 로그만)
& $adb -s $s logcat -d -s flutter:V | Out-File "$out\logcat_flutter.txt" -Encoding utf8
Get-ChildItem $out | Format-Table Name, Length