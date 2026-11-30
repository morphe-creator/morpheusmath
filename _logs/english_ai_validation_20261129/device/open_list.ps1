param([int]$Swipes = 0, [string]$Name = "list")
$adb = "C:\Users\janghwi\AppData\Local\Android\Sdk\platform-tools\adb.exe"; $s="R3CW10NYYET"
& $adb -s $s shell input tap 755 673; Start-Sleep -Seconds 4
& $adb -s $s shell input tap 1850 610; Start-Sleep -Seconds 2
& $adb -s $s shell input tap 1475 798; Start-Sleep -Seconds 2
for ($i=0; $i -lt $Swipes; $i++) { & $adb -s $s shell input swipe 1158 700 1158 330 500; Start-Sleep -Milliseconds 700 }
Start-Sleep -Seconds 1
& powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\snap.ps1" -Name $Name