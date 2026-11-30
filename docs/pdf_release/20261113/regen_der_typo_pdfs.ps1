# Regenerate typo-fixed 미분 promo PDFs only. Does not edit official Word files.
param()
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$script = "C:\Users\janghwi\StudioProjects\morpheusmath\docs\pdf_release\20261113\export_promo_pdf.ps1"
$names = @(
  "1. 미분계수의 뜻.docx",
  "2. 도함수.docx",
  "3. 미분가능과 연속.docx",
  "4. 그래프에서 극한·연속·미분가능 판정.docx",
  "14. 그래프와 실근의 개수.docx",
  "15. 최대·최소와 방정식·부등식 활용.docx"
)
& $script -Only $names
exit $LASTEXITCODE
