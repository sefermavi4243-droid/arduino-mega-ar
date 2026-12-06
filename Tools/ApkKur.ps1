# G6 - APK'yı bağlı Android cihaza kurup uygulamayı başlatır
# Kullanım:
#   powershell -ExecutionPolicy Bypass -File Tools\ApkKur.ps1
#   powershell -ExecutionPolicy Bypass -File Tools\ApkKur.ps1 -Temiz      # önce eski sürümü kaldırır
#   powershell -ExecutionPolicy Bypass -File Tools\ApkKur.ps1 -Apk yol\diger.apk

param(
    [string]$Apk,
    [switch]$Temiz,
    [switch]$Baslatma
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\Ortak.ps1"

if (-not $Apk) { $Apk = Join-Path $ProjeKoku "Builds\Android\G6_NesneTakibi.apk" }
if (-not (Test-Path $Apk)) { throw "APK yok: $Apk`nÖnce: Tools\Derle.ps1 -Hedef Android" }

$adb = Find-Adb
$seri = Assert-Cihaz $adb
$model = (& $adb -s $seri shell getprop ro.product.model).Trim()
$abi = (& $adb -s $seri shell getprop ro.product.cpu.abi).Trim()
$sdk = (& $adb -s $seri shell getprop ro.build.version.sdk).Trim()
$apkBilgi = Get-Item $Apk
Write-Host ("Cihaz: {0} ({1}, API {2}, {3})" -f $model, $seri, $sdk, $abi)
Write-Host ("APK  : {0}  ({1:N1} MB, {2:dd.MM.yyyy HH:mm})" -f $apkBilgi.Name, ($apkBilgi.Length / 1MB), $apkBilgi.LastWriteTime)

if ($abi -ne "arm64-v8a") { Write-Host "Uyarı: proje ARM64 için derleniyor, cihaz $abi." -ForegroundColor Yellow }
if ([int]$sdk -lt 29) { Write-Host "Uyarı: en düşük hedef API 29 (Android 10)." -ForegroundColor Yellow }

if ($Temiz) {
    Write-Host "Eski sürüm kaldırılıyor..."
    & $adb -s $seri uninstall $PaketAdi | Out-Null
}

Write-Host "Kuruluyor..."
& $adb -s $seri install -r -g $Apk
if ($LASTEXITCODE -ne 0) { throw "Kurulum başarısız. İmza çakışmasında -Temiz ile tekrar deneyin." }

if (-not $Baslatma) {
    & $adb -s $seri shell monkey -p $PaketAdi -c android.intent.category.LAUNCHER 1 | Out-Null
    Write-Host "Uygulama başlatıldı. Günlük için: Tools\Logcat.ps1" -ForegroundColor Green
}
