# G6 - Unity'yi açmadan komut satırından derleme
# Kullanım:
#   powershell -ExecutionPolicy Bypass -File Tools\Derle.ps1               # Android APK
#   powershell -ExecutionPolicy Bypass -File Tools\Derle.ps1 -Hedef Windows
#   powershell -ExecutionPolicy Bypass -File Tools\Derle.ps1 -Hedef Windows -SahneyiKur
# Not: Unity Hub açık olmalı (aksi halde lisans hatası 198 alınır).
# Proje Unity editöründe açıkken batchmode çalışmaz; önce editörü kapatın.

param(
    [ValidateSet("Android", "Windows")]
    [string]$Hedef = "Android",
    [switch]$SahneyiKur,
    [string]$Unity
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\Ortak.ps1"

$exe = Find-Unity $Unity
$yontem = switch ($Hedef) {
    "Android" { "G6.EditorTools.DevBuild.BuildAndroid" }
    "Windows" { if ($SahneyiKur) { "G6.EditorTools.DevBuild.RebuildSceneAndWindows" } else { "G6.EditorTools.DevBuild.BuildWindows" } }
}
if ($SahneyiKur -and $Hedef -eq "Android") { Write-Host "-SahneyiKur yalnızca Windows hedefinde geçerli, yok sayıldı." -ForegroundColor Yellow }

if (-not (Get-Process "Unity Hub" -ErrorAction SilentlyContinue)) {
    Write-Host "Uyarı: Unity Hub çalışmıyor; lisans hatası alabilirsiniz." -ForegroundColor Yellow
}

$logDir = Join-Path $ProjeKoku "Logs"
New-Item -ItemType Directory -Force $logDir | Out-Null
$log = Join-Path $logDir ("derle_{0}_{1:yyyyMMdd_HHmmss}.log" -f $Hedef.ToLower(), (Get-Date))

Write-Host "Unity : $exe"
Write-Host "Hedef : $Hedef ($yontem)"
Write-Host "Günlük: $log"
$sure = [Diagnostics.Stopwatch]::StartNew()
$p = Start-Process -FilePath $exe -Wait -PassThru -NoNewWindow -ArgumentList @(
    "-batchmode", "-quit", "-projectPath", "`"$ProjeKoku`"",
    "-buildTarget", $(if ($Hedef -eq "Android") { "Android" } else { "Win64" }),
    "-executeMethod", $yontem, "-logFile", "`"$log`""
)
$sure.Stop()

Get-Content $log | Where-Object { $_ -match "\[G6\]|error CS|Build Finished|Exiting batchmode" } | ForEach-Object { Write-Host "  $_" }
if ($p.ExitCode -eq 0) {
    $cikti = if ($Hedef -eq "Android") { "Builds\Android\G6_NesneTakibi.apk" } else { "Builds\Windows\G6_NesneTakibi.exe" }
    $dosya = Get-Item (Join-Path $ProjeKoku $cikti)
    Write-Host ("`nDerleme tamam ({0:mm\:ss}): {1}  ({2:N1} MB)" -f $sure.Elapsed, $dosya.FullName, ($dosya.Length / 1MB)) -ForegroundColor Green
}
else {
    Write-Host "`nDerleme başarısız (çıkış kodu $($p.ExitCode)). Ayrıntı: $log" -ForegroundColor Red
}
exit $p.ExitCode
