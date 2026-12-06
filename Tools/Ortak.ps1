# G6 - Tools betiklerinin ortak yardımcıları (doğrudan çalıştırılmaz)
# Kullanım: . "$PSScriptRoot\Ortak.ps1"

$script:ProjeKoku = Split-Path $PSScriptRoot -Parent
$script:PaketAdi = "com.g6.nesnetakibi"

function Get-UnitySurumu {
    $satir = Get-Content (Join-Path $script:ProjeKoku "ProjectSettings\ProjectVersion.txt") |
        Where-Object { $_ -like "m_EditorVersion:*" } | Select-Object -First 1
    return ($satir -replace "m_EditorVersion:\s*", "").Trim()
}

function Find-Unity {
    param([string]$Yol)
    if ($Yol) { if (Test-Path $Yol) { return $Yol } else { throw "Unity bulunamadı: $Yol" } }
    $surum = Get-UnitySurumu
    $adaylar = @(
        "$env:ProgramFiles\Unity\Hub\Editor\$surum\Editor\Unity.exe",
        "$env:ProgramFiles\Unity $surum\Editor\Unity.exe"
    )
    foreach ($a in $adaylar) { if (Test-Path $a) { return $a } }
    throw "Unity $surum bulunamadı. Unity Hub'dan kurun veya -Unity parametresiyle yol verin."
}

function Find-Adb {
    $komut = Get-Command adb -ErrorAction SilentlyContinue
    if ($komut) { return $komut.Source }
    $adaylar = @()
    if ($env:ANDROID_HOME) { $adaylar += Join-Path $env:ANDROID_HOME "platform-tools\adb.exe" }
    if ($env:ANDROID_SDK_ROOT) { $adaylar += Join-Path $env:ANDROID_SDK_ROOT "platform-tools\adb.exe" }
    $adaylar += "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
    try {
        $editor = Split-Path (Find-Unity) -Parent
        $adaylar += Join-Path $editor "Data\PlaybackEngines\AndroidPlayer\SDK\platform-tools\adb.exe"
    } catch { }
    foreach ($a in $adaylar) { if (Test-Path $a) { return $a } }
    throw "adb bulunamadı. Unity Android Build Support kurulu mu? Ya da ANDROID_HOME ayarlayın."
}

function Assert-Cihaz {
    param([string]$Adb)
    $cihazlar = & $Adb devices | Select-Object -Skip 1 | Where-Object { $_ -match "\tdevice$" }
    if (-not $cihazlar) {
        throw "Bağlı Android cihaz yok. USB hata ayıklamayı açıp cihazda izni onaylayın (adb devices)."
    }
    return @($cihazlar)[0].Split("`t")[0]
}
