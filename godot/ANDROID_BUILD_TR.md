Bu daldaki deneysel kaynak 1.2.0/build16; önce bilgisayarda test edilir. Aşağıda doğrulanmış son telefon paketi 1.0.4 bilgisi vardır. Yeni Android çıktısı ayrı `GalaxyMiner-1.2.0-test.apk` adına alınmalıdır.

# Galaxy Miner — Android denemesi

Güncel paket **1.0.4 / build14**, `com.setamod.galaxyminer`. Dosya: `godot/exports/android/GalaxyMiner-1.0.4-test.apk`. GitHub sürümünün APK eki üzerinden de paylaşılır. Android7.0+ (API24), OpenGL ES3.0 ve ARM64/ARMv7 cihaz gerekir. Boyut152.302.002bayt (yaklaşık152MB).

Altı dil JSON dosyası pakette doğrulandı; test/hile/üretilmiş çıktı kaynakları hariçtir. Kaynak dalı `codex/final-1-0`.

## Doğrulama ve sınır

APK geliştirme imzasıyla üretildi; v2/v3 imzaları, arşiv CRC’leri,16KB hizalama, iki ARM mimarisi ve manifest doğrulandı. Yalnızca normal `android.permission.VIBRATE` izni var; internet izni yok. Fiziksel Android testi henüz yapılmadı. Bu APK mağaza için imzalanmış yayın değildir. Titreşim/Derinlik duraklatma ekranından kapatılır; sistem titreşim ayarı da sonucu etkileyebilir.

SHA-256: `0b4a4e3379892ca398f25216a4c8045d247189dbdf397faa7f8de84ed1052032`.

## Bu Mac’te derleme

- Godot4.7.2.stable resmi `android_debug.apk` ve `android_release.apk` şablonları kurulu. Resmi TPZ arşivinden HTTPS ile alındılar; dış ZIP üyesi ve iç APK ZIP CRC’leri kontrol edildi.
- Eclipse Temurin OpenJDK17.0.21+9 ve Google ARM64 command-line tools indirildi; üretici SHA-256 değerleriyle karşılaştırıldı.
- Android SDK platform-tools ve build-tools35.0.1 kuruldu. Bu standart APK yolu için Gradle/NDK/sistem imajı kurulmadı. Derlenmiş Godot şablonu hedefAPI36 içerir.
- Araçlar proje kökündeki `artifacts/toolchain` altında, Git dışında. Godot Editor Settings içindeki Java SDK ve Android SDK yolları bu Mac için ayarlı.
- Geliştirme keystore’u aynı yerel klasördedir; kaynak depoya ve APK sürüm eklerine alınmaz. Sonraki güncellemelerde aynı yerel imza kullanılmalı; mağaza dağıtımı için ayrı yayın imzası gerekir.

Proje kökünden:

```sh
godot --headless --editor --path godot --import --quit
godot --headless --path godot --export-debug Android exports/android/GalaxyMiner-1.2.0-test.apk
```

`export_presets.cfg` Android ayarı titreşimi açar ve test/araç/üretilmiş çıktı dizinlerini dışarıda tutar. APK çıktısı Git'e normal kaynak dosyası olarak eklenmez; GitHub Release eki olarak paylaşılır.

Başka bilgisayarda kurulum için [Godot Android rehberi](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) ve [Google SDK araçları](https://developer.android.com/studio#command-tools). Android SDK lisansı kurulum sırasında hesap sahibi tarafından kabul edilmelidir.


1.0.1: normal, uyarlanabilir ve temalı simgeler yeni amblemi kullanır; Android sistem açılış simgesi de aynı ön katmanı devralır. Kaynak/amblem alfa sınırı264px güvenli daire içinde doğrulandı. Ana menü ve oyun açılışı yeni logoyu gösterir.849 ilgili kontrol geçti; fiziksel Android turu ayrıca yapılmalıdır.


1.0.2 kaydırma: rehber/sicil/hikâye/modül yerel dokunma ve üst panel isabet testi düzeltildi.1695oyun+4PCM kontrol geçti. Arkadaşlara paylaşım için köktekiTEST_PAYLASIM_TR.md dosyasına bak.


1.0.3: yedek gemi dokunmatik filo seçimi, GUI bırakma ve ilk hareket toparlama düzeltildi.1849 oyun+4PCM testi geçti. Ayrıntılar: [revizyon notu](REVISION_1_0_3_TR.md).


1.0.4: gemi değişiminde gövdeye ait özel silah yeniden takılır; kayıtlı güç/hız/çekirdek/modül yatırımı korunur.2358 oyun+4PCM kontrolü geçti. [Revizyon notu](REVISION_1_0_4_TR.md).
