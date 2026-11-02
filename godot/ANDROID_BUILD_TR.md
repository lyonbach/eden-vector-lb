# Galaxy Miner — Android denemesi

Güncel paket **1.0.0 / build10**, `com.setamod.galaxyminer`. Dosya: `godot/exports/android/GalaxyMiner-1.0.0-test.apk`. GitHub sürümünün APK eki üzerinden de paylaşılır. Android7.0+ (API24), OpenGL ES3.0 ve ARM64/ARMv7 cihaz gerekir. Boyut147.106.344bayt (yaklaşık147MB).

Altı dil JSON dosyası pakette doğrulandı; test/hile/üretilmiş çıktı kaynakları hariçtir. Kaynak dalı `codex/final-1-0`.

## Doğrulama ve sınır

APK geliştirme imzasıyla üretildi; v2/v3 imzaları, arşiv CRC’leri,16KB hizalama, iki ARM mimarisi ve manifest doğrulandı. Yalnızca normal `android.permission.VIBRATE` izni var; internet izni yok. Fiziksel Android testi henüz yapılmadı. Bu APK mağaza için imzalanmış yayın değildir. Titreşim/Derinlik duraklatma ekranından kapatılır; sistem titreşim ayarı da sonucu etkileyebilir.

SHA-256: `0ed7d706631db972f725dd9766504e85c43ca1d643496d2efb3f1dec2f4163d5`.

## Bu Mac’te derleme

- Godot4.7.2.stable resmi `android_debug.apk` ve `android_release.apk` şablonları kurulu. Resmi TPZ arşivinden HTTPS ile alındılar; dış ZIP üyesi ve iç APK ZIP CRC’leri kontrol edildi.
- Eclipse Temurin OpenJDK17.0.21+9 ve Google ARM64 command-line tools indirildi; üretici SHA-256 değerleriyle karşılaştırıldı.
- Android SDK platform-tools ve build-tools35.0.1 kuruldu. Bu standart APK yolu için Gradle/NDK/sistem imajı kurulmadı. Derlenmiş Godot şablonu hedefAPI36 içerir.
- Araçlar proje kökündeki `artifacts/toolchain` altında, Git dışında. Godot Editor Settings içindeki Java SDK ve Android SDK yolları bu Mac için ayarlı.
- Geliştirme keystore’u aynı yerel klasördedir; kaynak depoya ve APK sürüm eklerine alınmaz. Sonraki güncellemelerde aynı yerel imza kullanılmalı; mağaza dağıtımı için ayrı yayın imzası gerekir.

Proje kökünden:

```sh
godot --headless --editor --path godot --import --quit
godot --headless --path godot --export-debug Android exports/android/GalaxyMiner-1.0.0-test.apk
```

`export_presets.cfg` Android ayarı titreşimi açar ve test/araç/üretilmiş çıktı dizinlerini dışarıda tutar. APK çıktısı Git'e normal kaynak dosyası olarak eklenmez; GitHub Release eki olarak paylaşılır.

Başka bilgisayarda kurulum için [Godot Android rehberi](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) ve [Google SDK araçları](https://developer.android.com/studio#command-tools). Android SDK lisansı kurulum sırasında hesap sahibi tarafından kabul edilmelidir.
