# G6 - Ders teslimi için kaynak kodu zip olarak paketler (git archive)
# Kullanım:
#   powershell -ExecutionPolicy Bypass -File Tools\Paketle.ps1
#   powershell -ExecutionPolicy Bypass -File Tools\Paketle.ps1 -Apk     # derlenmiş APK'yı da ekler
#   powershell -ExecutionPolicy Bypass -File Tools\Paketle.ps1 -Cikti C:\Teslim
# Yalnızca depodaki dosyalar girer: Library, Vuforia paketi ve lisans anahtarı dışarıda kalır.

param(
    [switch]$Apk,
    [string]$Cikti
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\Ortak.ps1"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw "git bulunamadı." }
if (-not $Cikti) { $Cikti = Join-Path $ProjeKoku "Builds\Teslim" }
New-Item -ItemType Directory -Force $Cikti | Out-Null

Push-Location $ProjeKoku
try {
    $kirli = git status --porcelain
    if ($kirli) { Write-Host "Uyarı: işlenmemiş değişiklikler pakete girmez (yalnızca HEAD)." -ForegroundColor Yellow }
    $kisa = (git rev-parse --short HEAD).Trim()
    $zip = Join-Path $Cikti ("G6_NesneTakibi_{0:yyyyMMdd}_{1}.zip" -f (Get-Date), $kisa)
    git archive --format=zip --prefix=G6_NesneTakibi/ -o $zip HEAD
    if ($LASTEXITCODE -ne 0) { throw "git archive başarısız." }
}
finally { Pop-Location }

if ($Apk) {
    $apkYol = Join-Path $ProjeKoku "Builds\Android\G6_NesneTakibi.apk"
    if (-not (Test-Path $apkYol)) { throw "APK yok: $apkYol`nÖnce: Tools\Derle.ps1 -Hedef Android" }
    Copy-Item $apkYol $Cikti -Force
    Write-Host "APK kopyalandı: $(Join-Path $Cikti 'G6_NesneTakibi.apk')"
}

Write-Host ("Paket hazır: {0}  ({1:N1} MB)" -f $zip, ((Get-Item $zip).Length / 1MB)) -ForegroundColor Green
