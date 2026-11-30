param([int]$X = 1158, [int]$Y = 429, [int]$Wait = 40, [string]$Name = "gen")
$adb = "C:\Users\janghwi\AppData\Local\Android\Sdk\platform-tools\adb.exe"; $s="R3CW10NYYET"
& $adb -s $s shell input tap $X $Y; Start-Sleep -Seconds 2
& $adb -s $s shell input tap 1484 738; Start-Sleep -Seconds 3
& $adb -s $s shell input tap 1531 888; Start-Sleep -Seconds $Wait
& powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\snap.ps1" -Name $Name