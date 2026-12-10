# G6 - Tools altındaki betikleri ve kullanım satırlarını listeler
# Kullanım:
#   powershell -ExecutionPolicy Bypass -File Tools\Yardim.ps1
#   powershell -ExecutionPolicy Bypass -File Tools\Yardim.ps1 -Betik Derle

param(
    [string]$Betik
)

$ErrorActionPreference = "Stop"

$betikler = Get-ChildItem $PSScriptRoot -Filter *.ps1 |
    Where-Object { $_.BaseName -ne "Ortak" } | Sort-Object Name
if ($Betik) {
    $betikler = $betikler | Where-Object { $_.BaseName -like "*$Betik*" }
    if (-not $betikler) { throw "Eşleşen betik yok: $Betik" }
}

foreach ($b in $betikler) {
    # Baştaki yorum bloğu: ilk satır açıklama, kalanlar kullanım örnekleri
    $yorumlar = @()
    foreach ($satir in Get-Content $b.FullName -Encoding UTF8) {
        $satir = $satir.TrimStart([char]0xFEFF)
        if ($satir -notmatch "^\s*#") { break }
        $yorumlar += $satir -replace "^\s*#\s?", ""
    }
    $aciklama = ($yorumlar | Select-Object -First 1) -replace "^G6\s*-\s*", ""

    Write-Host $b.Name -ForegroundColor Cyan -NoNewline
    Write-Host "  $aciklama"
    if ($Betik) {
        $yorumlar | Select-Object -Skip 1 | ForEach-Object { Write-Host "    $_" }
        Write-Host ""
    }
}

if (-not $Betik) { Write-Host "`nAyrıntı için: Tools\Yardim.ps1 -Betik <ad>" -ForegroundColor DarkGray }
