# Regenerate only specified 적분 promo PDFs. Never opens 미분 files.
param()
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$script = "C:\Users\janghwi\StudioProjects\morpheusmath\docs\pdf_release\20261113\export_promo_pdf.ps1"
$names = @(
  "01. 부정적분의 뜻.docx",
  "07. 정적분의 뜻.docx",
  "09. 미적분학의 기본정리.docx",
  "25. 적분 통합 모의 (기본 20문항).docx",
  "26. 적분 통합 모의 [심화 15문항].docx"
)
& $script -Only $names
exit $LASTEXITCODE
