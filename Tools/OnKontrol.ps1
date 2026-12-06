# G6 - Klonladıktan sonra derlemeden önce ortamı denetler
# Kullanım: powershell -ExecutionPolicy Bypass -File Tools\OnKontrol.ps1
# Her satır TAMAM / UYARI / EKSIK olarak işaretlenir; EKSIK varsa çıkış kodu 1 olur.

. "$PSScriptRoot\Ortak.ps1"

$script:eksik = 0
function Yaz([string]$Durum, [string]$Metin, [string]$Ipucu) {
    $renk = @{ TAMAM = "Green"; UYARI = "Yellow"; EKSIK = "Red" }[$Durum]
    Write-Host ("[{0,-5}] {1}" -f $Durum, $Metin) -ForegroundColor $renk
    if ($Ipucu) { Write-Host "        $Ipucu" -ForegroundColor DarkGray }
    if ($Durum -eq "EKSIK") { $script:eksik++ }
}

$surum = Get-UnitySurumu
try {
    $unity = Find-Unity
    Yaz TAMAM "Unity $surum" $unity
    $android = Join-Path (Split-Path $unity -Parent) "Data\PlaybackEngines\AndroidPlayer"
    if (Test-Path $android) { Yaz TAMAM "Android Build Support" }
    else { Yaz EKSIK "Android Build Support" "Unity Hub > Installs > $surum > Add modules" }
}
catch { Yaz EKSIK "Unity $surum" "Unity Hub üzerinden tam olarak bu sürümü kurun." }

if (Get-Process "Unity Hub" -ErrorAction SilentlyContinue) { Yaz TAMAM "Unity Hub çalışıyor" }
else { Yaz UYARI "Unity Hub çalışmıyor" "Tools\Derle.ps1 için açık olmalı (lisans hatası 198)." }

$tgz = Get-ChildItem (Join-Path $ProjeKoku "Packages") -Filter "com.ptc.vuforia.engine-*.tgz" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($tgz) {
    Yaz TAMAM "Vuforia paketi" $tgz.Name
    $manifest = Get-Content (Join-Path $ProjeKoku "Packages\manifest.json") -Raw
    if ($manifest -notmatch [regex]::Escape($tgz.Name)) { Yaz UYARI "manifest.json farklı bir Vuforia sürümüne işaret ediyor" "Beklenen dosya: $($tgz.Name)" }
}
else { Yaz EKSIK "Vuforia paketi" "developer.vuforia.com'dan indirip Packages\ klasörüne koyun." }

# Anahtarın kendisi okunmaz, yalnızca dosyanın varlığına bakılır
$cfg = Join-Path $ProjeKoku "Assets\Resources\VuforiaConfiguration.asset"
if (Test-Path $cfg) { Yaz TAMAM "VuforiaConfiguration.asset mevcut" }
else { Yaz UYARI "VuforiaConfiguration.asset yok" "Projeyi açıp Window > Vuforia Configuration > App License Key girin (dosya depoya girmez)." }

try {
    $adb = Find-Adb
    Yaz TAMAM "adb" $adb
    $cihaz = & $adb devices | Select-Object -Skip 1 | Where-Object { $_ -match "\t(device|unauthorized)$" } | Select-Object -First 1
    if ($cihaz -match "unauthorized") { Yaz UYARI "Cihaz yetkisiz" "Telefonda USB hata ayıklama iznini onaylayın." }
    elseif ($cihaz) { Yaz TAMAM "Bağlı cihaz" $cihaz.Split("`t")[0] }
    else { Yaz UYARI "Bağlı cihaz yok" "Yalnızca APK kurarken gerekli." }
}
catch { Yaz UYARI "adb bulunamadı" "Android Build Support ile gelir." }

$apk = Join-Path $ProjeKoku "Builds\Android\G6_NesneTakibi.apk"
if (Test-Path $apk) { Yaz TAMAM "APK mevcut" ("{0:dd.MM.yyyy HH:mm}" -f (Get-Item $apk).LastWriteTime) }
else { Yaz UYARI "APK henüz yok" "Tools\Derle.ps1 -Hedef Android" }

Write-Host ""
if ($script:eksik -gt 0) { Write-Host "$($script:eksik) eksik var." -ForegroundColor Red; exit 1 }
Write-Host "Ortam hazır." -ForegroundColor Green
