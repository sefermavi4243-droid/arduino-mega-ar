# G6 - Telefondan ekran görüntüsü alıp Docs\Ekranlar altına kaydeder
# Kullanım:
#   powershell -ExecutionPolicy Bypass -File Tools\EkranGoruntusu.ps1
#   powershell -ExecutionPolicy Bypass -File Tools\EkranGoruntusu.ps1 -Ad 10_yeni_ozellik
#   powershell -ExecutionPolicy Bypass -File Tools\EkranGoruntusu.ps1 -Adet 5 -Aralik 3

param(
    [string]$Ad,
    [int]$Adet = 1,
    [int]$Aralik = 2,
    [string]$Klasor
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\Ortak.ps1"

if (-not $Klasor) { $Klasor = Join-Path $ProjeKoku "Docs\Ekranlar" }
New-Item -ItemType Directory -Force $Klasor | Out-Null

$adb = Find-Adb
$seri = Assert-Cihaz $adb

for ($i = 1; $i -le $Adet; $i++) {
    $temel = if ($Ad) { $Ad } else { "telefon_{0:yyyyMMdd_HHmmss}" -f (Get-Date) }
    if ($Adet -gt 1) { $temel = "{0}_{1:D2}" -f $temel, $i }
    $hedef = Join-Path $Klasor "$temel.png"
    if (Test-Path $hedef) { throw "Dosya zaten var: $hedef" }

    # exec-out ikili veriyi bozmadan aktarır; PowerShell borusu yerine cmd ile doğrudan dosyaya yazılır
    cmd /c "`"$adb`" -s $seri exec-out screencap -p > `"$hedef`""
    $boyut = (Get-Item $hedef).Length
    if ($boyut -lt 1KB) { Remove-Item $hedef; throw "Ekran görüntüsü alınamadı (ekran kilitli olabilir)." }
    Write-Host ("Kaydedildi: {0}  ({1:N0} KB)" -f $hedef, ($boyut / 1KB)) -ForegroundColor Green

    if ($i -lt $Adet) { Start-Sleep -Seconds $Aralik }
}
