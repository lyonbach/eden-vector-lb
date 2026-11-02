# Galaxy Miner — Android denemesi

Güncel paket **1.0.1 / build11**, `com.setamod.galaxyminer`. Dosya: `godot/exports/android/GalaxyMiner-1.0.1-test.apk`. GitHub sürümünün APK eki üzerinden de paylaşılır. Android7.0+ (API24), OpenGL ES3.0 ve ARM64/ARMv7 cihaz gerekir. Boyut152.297.739bayt (yaklaşık152MB).

Altı dil JSON dosyası pakette doğrulandı; test/hile/üretilmiş çıktı kaynakları hariçtir. Kaynak dalı `codex/final-1-0`.

## Doğrulama ve sınır

APK geliştirme imzasıyla üretildi; v2/v3 imzaları, arşiv CRC’leri,16KB hizalama, iki ARM mimarisi ve manifest doğrulandı. Yalnızca normal `android.permission.VIBRATE` izni var; internet izni yok. Fiziksel Android testi henüz yapılmadı. Bu APK mağaza için imzalanmış yayın değildir. Titreşim/Derinlik duraklatma ekranından kapatılır; sistem titreşim ayarı da sonucu etkileyebilir.

SHA-256: `8db9cfaa59b410667bf27cf19c90b3e12c6aef09c12e72ab15f0c3b48c192bb4`.

## Bu Mac’te derleme

- Godot4.7.2.stable resmi `android_debug.apk` ve `android_release.apk` şablonları kurulu. Resmi TPZ arşivinden HTTPS ile alındılar; dış ZIP üyesi ve iç APK ZIP CRC’leri kontrol edildi.
- Eclipse Temurin OpenJDK17.0.21+9 ve Google ARM64 command-line tools indirildi; üretici SHA-256 değerleriyle karşılaştırıldı.
- Android SDK platform-tools ve build-tools35.0.1 kuruldu. Bu standart APK yolu için Gradle/NDK/sistem imajı kurulmadı. Derlenmiş Godot şablonu hedefAPI36 içerir.
- Araçlar proje kökündeki `artifacts/toolchain` altında, Git dışında. Godot Editor Settings içindeki Java SDK ve Android SDK yolları bu Mac için ayarlı.
- Geliştirme keystore’u aynı yerel klasördedir; kaynak depoya ve APK sürüm eklerine alınmaz. Sonraki güncellemelerde aynı yerel imza kullanılmalı; mağaza dağıtımı için ayrı yayın imzası gerekir.

Proje kökünden:

```sh
godot --headless --editor --path godot --import --quit
godot --headless --path godot --export-debug Android exports/android/GalaxyMiner-1.0.1-test.apk
```

`export_presets.cfg` Android ayarı titreşimi açar ve test/araç/üretilmiş çıktı dizinlerini dışarıda tutar. APK çıktısı Git'e normal kaynak dosyası olarak eklenmez; GitHub Release eki olarak paylaşılır.

Başka bilgisayarda kurulum için [Godot Android rehberi](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) ve [Google SDK araçları](https://developer.android.com/studio#command-tools). Android SDK lisansı kurulum sırasında hesap sahibi tarafından kabul edilmelidir.


1.0.1: normal, uyarlanabilir ve temalı simgeler yeni amblemi kullanır; Android sistem açılış simgesi de aynı ön katmanı devralır. Kaynak/amblem alfa sınırı264px güvenli daire içinde doğrulandı. Ana menü ve oyun açılışı yeni logoyu gösterir.849 ilgili kontrol geçti; fiziksel Android turu ayrıca yapılmalıdır.
