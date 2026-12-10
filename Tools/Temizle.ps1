# G6 - Eski derleme günlüklerini ve çıktıları temizler
# Kullanım:
#   powershell -ExecutionPolicy Bypass -File Tools\Temizle.ps1              # 7 günden eski derle_/logcat_ günlükleri
#   powershell -ExecutionPolicy Bypass -File Tools\Temizle.ps1 -Gun 0       # tüm derleme günlükleri
#   powershell -ExecutionPolicy Bypass -File Tools\Temizle.ps1 -Derlemeler  # Builds\ klasörü de silinir
#   powershell -ExecutionPolicy Bypass -File Tools\Temizle.ps1 -Deneme      # yalnızca listeler, silmez
# Library\ bilinçli olarak dokunulmaz: silinirse Unity tüm projeyi yeniden içe aktarır.

param(
    [int]$Gun = 7,
    [switch]$Derlemeler,
    [switch]$Deneme
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\Ortak.ps1"

$sinir = (Get-Date).AddDays(-$Gun)
$silinecek = @()

$logDir = Join-Path $ProjeKoku "Logs"
if (Test-Path $logDir) {
    $silinecek += Get-ChildItem $logDir -Filter "derle_*.log" | Where-Object { $_.LastWriteTime -lt $sinir }
    $silinecek += Get-ChildItem $logDir -Filter "logcat_*.log" |
        Where-Object { $_.LastWriteTime -lt $sinir }
}

$buildDir = Join-Path $ProjeKoku "Builds"
if ($Derlemeler -and (Test-Path $buildDir)) { $silinecek += Get-Item $buildDir }

if (-not $silinecek) { Write-Host "Temizlenecek bir şey yok." -ForegroundColor Green; return }

$toplam = 0
foreach ($o in $silinecek) {
    $boyut = if ($o.PSIsContainer) {
        (Get-ChildItem $o.FullName -Recurse -File | Measure-Object Length -Sum).Sum
    } else { $o.Length }
    $toplam += $boyut
    Write-Host ("  {0}  ({1:N1} MB)" -f $o.FullName.Substring($ProjeKoku.Length + 1), ($boyut / 1MB))
    if (-not $Deneme) { Remove-Item $o.FullName -Recurse -Force }
}

$fiil = if ($Deneme) { "silinecekti" } else { "silindi" }
Write-Host ("`n{0} öğe {1}, {2:N1} MB." -f $silinecek.Count, $fiil, ($toplam / 1MB)) -ForegroundColor Green
