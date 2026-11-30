# Regen promo PDFs after 숫자+예요 typo pass. Does not touch originals.
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath 'C:\Users\janghwi\StudioProjects\morpheusmath\docs\pdf_release\20261113'
& 'C:\Users\janghwi\StudioProjects\morpheusmath\docs\pdf_release\20261113\export_promo_pdf.ps1' -Only @(
  '미분12_*',
  '미분13_*',
  '적분20_*',
  '적분25_*',
  '적분26_*'
)