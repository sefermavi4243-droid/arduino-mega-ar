# G6 - Cihazdaki uygulamanın günlüğünü süzerek gösterir
# Kullanım:
#   powershell -ExecutionPolicy Bypass -File Tools\Logcat.ps1            # yalnızca uygulama süreci
#   powershell -ExecutionPolicy Bypass -File Tools\Logcat.ps1 -G6        # yalnızca [G6] satırları
#   powershell -ExecutionPolicy Bypass -File Tools\Logcat.ps1 -Kaydet    # Logs\ altına da yazar
# Çıkmak için Ctrl+C.

param(
    [switch]$G6,
    [switch]$Kaydet,
    [switch]$Temizle
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\Ortak.ps1"

$adb = Find-Adb
$seri = Assert-Cihaz $adb
if ($Temizle) { & $adb -s $seri logcat -c }

$procId = (& $adb -s $seri shell pidof $PaketAdi) -as [string]
$argumanlar = @("-s", $seri, "logcat", "-v", "time")
if ($procId) {
    $argumanlar += "--pid=$($procId.Trim())"
    Write-Host "Süreç $($procId.Trim()) izleniyor ($PaketAdi)" -ForegroundColor Cyan
}
else {
    $argumanlar += @("-s", "Unity:V", "Vuforia:V", "AndroidRuntime:E", "CRASH:E")
    Write-Host "Uygulama çalışmıyor; Unity/Vuforia etiketleri izleniyor" -ForegroundColor Yellow
}

$dosya = $null
if ($Kaydet) {
    New-Item -ItemType Directory -Force (Join-Path $ProjeKoku "Logs") | Out-Null
    $dosya = Join-Path $ProjeKoku ("Logs\logcat_{0:yyyyMMdd_HHmmss}.log" -f (Get-Date))
    Write-Host "Kayıt: $dosya"
}

& $adb @argumanlar | ForEach-Object {
    if ($G6 -and $_ -notmatch "\[G6\]") { return }
    if ($dosya) { Add-Content -Path $dosya -Value $_ -Encoding UTF8 }
    $renk = if ($_ -match "^\S+ \S+ [EF]/|Exception") { "Red" } elseif ($_ -match "^\S+ \S+ W/") { "Yellow" } elseif ($_ -match "\[G6\]") { "Green" } else { "Gray" }
    Write-Host $_ -ForegroundColor $renk
}
