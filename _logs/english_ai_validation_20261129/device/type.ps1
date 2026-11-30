param([string]$Text, [int]$Chunk = 60)
$adb = "C:\Users\janghwi\AppData\Local\Android\Sdk\platform-tools\adb.exe"
$t = $Text
for ($i = 0; $i -lt $t.Length; $i += $Chunk) {
  $c = $t.Substring($i, [Math]::Min($Chunk, $t.Length - $i))
  $c = $c.Replace(' ', '%s').Replace("'", "'\''")
  & $adb -s R3CW10NYYET shell "input text '$c'"
}