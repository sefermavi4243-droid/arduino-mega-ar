# Sorun Giderme

Kurulum ve sahada deneme sırasında en sık karşılaşılan sorunlar ve çözümleri.

| Belirti | Olası neden | Çözüm |
|---|---|---|
| Unity açılışta `com.ptc.vuforia.engine` bulunamadı hatası veriyor | Vuforia paketi `Packages/` içinde yok | `com.ptc.vuforia.engine-11.4.4.tgz` dosyasını `Packages/` klasörüne koyup projeyi yeniden açın. |
| Kamera açılıyor ama hiçbir şey algılanmıyor | Lisans anahtarı girilmemiş | **Window › Vuforia Configuration › App License Key** alanını doldurun. |
| Uygulama açılıyor, ekran siyah kalıyor | Kamera izni reddedilmiş | **Ayarlar › Uygulamalar › G6 Nesne Takibi › İzinler** bölümünden kamera iznini verin, uygulamayı yeniden başlatın. |
| Kart bulunuyor, model titriyor | Ortam ışığı yetersiz ya da kart parlıyor | Dağınık ışık kullanın, kartı doğrudan lamba altından uzaklaştırın. |
| Kart hiç bulunmuyor | Farklı bir klon kart kullanılıyor | Kendi kartınızın üstten fotoğrafını `Assets/StreamingAssets/Vuforia/arduino_ust.jpg` olarak koyun. |
| Ekranda "Premium Trial Feature" filigranı | Ücretsiz lisansla Model Target | Beklenen davranış. Dağıtım için ücretli lisans gerekir. |
| Komut satırı derlemesi lisans hatası (198) veriyor | Unity Hub kapalı | Unity Hub'ı açık bırakıp `-batchmode` komutunu yeniden çalıştırın. |
| `adb devices` telefonu listelemiyor | USB hata ayıklama kapalı ya da izin verilmemiş | Geliştirici seçeneklerinden **USB hata ayıklama**yı açın, telefondaki izin penceresini onaylayın, kabloyu veri kablosu olarak değiştirin. |
| Git Bash'te `adb push ... /sdcard/...` yolu bozuluyor | MSYS yol dönüştürmesi | Komutun başına `MSYS_NO_PATHCONV=1` ekleyin. |
| APK kurulumu `INSTALL_FAILED_NO_MATCHING_ABIS` ile duruyor | Telefon 32 bit (ARMv7) | Uygulama yalnızca ARM64 derlenir. ARM64 bir Android 10+ cihaz kullanın. |
| `-batchmode -quit` ile `.unitypackage` içe aktarma bitmiyor | `AssetDatabase.ImportPackage` eşzamansız çalışır | Paketi Editor açıkken içe aktarın ya da `.unitypackage` arşivini elle açıp dosyaları `Assets/` altına kopyalayın. |
| `Tools\*.ps1` çalışmıyor, "running scripts is disabled" hatası | PowerShell yürütme ilkesi betikleri engelliyor | Betiği `powershell -ExecutionPolicy Bypass -File Tools\Betik.ps1` biçiminde çalıştırın. Sistem ayarını değiştirmek gerekmez. |
| `Paketle.ps1` zip dosyasında son değişiklikler yok | Betik `git archive HEAD` kullanır, commit edilmemiş dosyaları almaz | Değişiklikleri önce commit edin, sonra `Tools\Paketle.ps1` betiğini yeniden çalıştırın. |
| Sahne bozuldu ya da nesneler kayboldu | Elle yapılan değişiklikler | **G6 › Sahneyi Kur** menüsüyle sahneyi sıfırdan kurun. |

Sorun listede yoksa önce Unity Console'daki ilk hatayı, sonra telefonda `adb logcat -s Unity` çıktısını kontrol edin.
