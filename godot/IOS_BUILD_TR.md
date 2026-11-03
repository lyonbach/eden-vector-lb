# Galaxy Miner — iPhone hazırlığı

Güncel sürüm **1.0.4 / build 14**. 3 Kasım 2026'da uygulama fiziksel **iPhone Air / iOS 26.6.2** için derlendi, imzalandı, USB ile kuruldu. Telefonun kilidi açıldıktan sonra Galaxy Miner simgesinden çalıştırılabilir. Menü görünümü, dokunmatik his ve yoğun çatışma performansı oyuncunun cihaz turuyla değerlendirilecek; kurulum başarısı tüm oynanışın doğrulandığı anlamına gelmez.

## Mac'te hemen dene

Proje kökündeki `preview-iphone.command` dosyasına çift tıkla. Telefon oranında bir pencere, örnek madenler ve ilk hangar açılır. Yan silahı takıp **Rotaya Devam** ile test edebilirsin. Önizleme kendi kayıtlarını `godot/tests/.tmp/phone-preview` içinde tutar; asıl sefer kayıtlarını değiştirmez. Ekrandaki çentik payı bir önizlemedir; gerçek cihazda sistemin bildirdiği güvenli alan kullanılır.

Asıl oyunu `play-godot.command` açar. Önizlemeyi menüden başlatmak için:

```sh
./play-godot.command --script res://tools/preview_phone.gd -- --phone-preview
```

## iOS dışa aktarma

`export_presets.cfg` içindeki **iOS** ayarı Xcode proje dosyası üretmek için hazırlandı; otomatik arşiv/IPA üretimi kapalı. Kimlik bilgisi veya imzalama sertifikası içermez. `com.setamod.galaxyminer` geliştirme tanımlayıcısıdır; imzalamada kendi hesabının kullanabildiği benzersiz tanımlayıcıyla eşleştirilmelidir.

Bu Mac'te **Xcode 27.1 / iOS SDK 27.1** kullanıldı. Resmi Godot **4.7.2.stable** paketinin iOS şablonu kuruldu; dış ZIP üyesi ve iç ZIP dosyalarının CRC kontrolleri geçti. iOS şablonunun SHA-256 değeri: `fd3280d10dc75356dded006f6f8813f40a5aebd32d128592b781256d8ffbdff4`. Kaynak: [Godot 4.7.2 resmi sürümü](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable).

Mobil dışa aktarma için `rendering/textures/vram_compression/import_etc2_astc=true` eklendi. Bu ayar olmadan Godot 4.7.2 iOS dışa aktarma doğrulaması açıklamasız başarısız oluyordu.

Yerel proje: `godot/exports/iphone-signature/GalaxyMiner.xcodeproj`. Yerel uygulama: `godot/exports/iphone-signature/DerivedData/Build/Products/Debug-iphoneos/GalaxyMiner.app` . `xcodebuild` Debug derlemesi ve `codesign --verify --deep --strict` geçti. Apple takım kodu yalnızca dışa aktarma sırasında kullanıldı; depodaki preset boş kalır. Sertifika, profil, cihaz kimliği ve üretilen Xcode dosyaları Git'e alınmaz.

1. Godot'un **Manage Export Templates / Dışa Aktarma Şablonlarını Yönet** ekranından motorla aynı sürümün şablonlarını yükle.
2. **Project → Export → iOS** altında kendi Apple **Team ID** değerini seç/gir ve Bundle Identifier'ı eşleştir. Team ID ve imzalama seçimi bu dosyada boş bırakıldı.
3. **Export Project** ile `godot/exports/ios` altına `GalaxyMiner` adıyla Xcode projesini üret. Dosya adında boşluk kullanma. Dışa aktarma klasörü Git dışında tutulur.
4. Xcode'da üretilen `.xcodeproj` dosyasını aç. **Signing & Capabilities** altında hesabına uygun Team'i seç; bağlı iPhone'u hedefle ve çalıştır. Apple hesabına giriş veya sözleşme kabulü gerekiyorsa bu adımları hesap sahibi tamamlar.

Ayarlar Godot'un [iOS dışa aktarma rehberine](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) ve [iOS dışa aktarma seçeneklerine](https://docs.godotengine.org/en/stable/classes/class_editorexportplatformios.html) göre hazırlandı. Uygulama henüz App Store veya TestFlight'a yüklenmedi.

## İlk cihaz turu

- Telefonu iki yatay yönde tut; metinler/düğmeler çentiğin ve home göstergesinin altında kalmamalı.
- Sol parmakla sürüklerken sağ parmakla Nova ve tamiri kullan. Hareketi bıraktığında veya uygulama arka plana geçtiğinde gemi hareketi takılı kalmamalı.
- İlk hangarda maden bedellerini, yan silah değişiminde kaydedilen seviyeleri ve Laser kilitlerini incele.
- Kaydet/devam, müziğin arka planda durması, ses gecikmesi ve yoğun çatışma performansını cihazda değerlendir.

Bu geri bildirimler alınmadan iPhone kontrolünün veya performansının tamamlandığı varsayılmaz. Kurulu uygulama **normal kampanya modudur**; masaüstündeki F2/hile araçları bu pakete dahil değildir. Telefonda kayıtlar Mac seferinden bağımsızdır. Ana ekrandaki **Galaxy Miner** simgesiyle tekrar açılabilir.

Önceki PCK veri paketi denetiminde 200 boss görseli ve son galaksi sahnesi yüklenmiş, test/hile araçlarının dışarıda kaldığı doğrulanmıştı. Artık imzalı uygulama da fiziksel cihaza kuruldu. Telefon arayüzü/girdi testleri son mobil ayarla yeniden çalıştırıldı: **127 geçti, 0 hata**. Fiziksel oynanış ve performans turu ayrı takip edilir. App Store/TestFlight yayını yapılmadı.


1.0 güncellemesi mevcut uygulamanın üzerine kuruldu; sefer silinmedi. Altı dil, üç yeni sefer zorluğu, sicil/başarımlar ve sahne ilerlemesi dahildir. 1.542 oyun kontrolü +4 PCM testi; 300 boss ve60 yoğun atış denetimi geçti. PCK denetimi200 boss görselini, son galaksi sahnesini, beş yabancı dil JSON’unu ve test araçlarının dışarıda kaldığını doğruladı. Kayıt şeması7 eski seferi Standart olarak taşır. Kaynak dalı `codex/final-1-0`. Fiziksel cihazda açılış kontrolü yapıldı; uzun oynanış/FPS turu kullanıcı geri bildirimiyle sürecek.


1.0.1 marka güncellemesi: kare/opak1024 simge ve1600×900 yatay açılış, Xcode dışa aktarımında doğrulanır. Ana menü logosu ve uçuş amblemi PNG olarak paketlenir.849 ilgili kontrol yeniden geçti; telefon/masaüstü menüleri altı dilde render edildi. iPhone üzerine güncelleme mevcut kayıt biçimini değiştirmez.


1.0.3/build13 kaydırma güncellemesi: yerel dokunma ve modal isabet testi düzeltmesi. Seferler korunur.1695oyun+4PCM testi, altı dilde native rehber sonuna erişim ve paket kaynak kontrolü geçti. Arkadaşlara iPhone dağıtımı için TestFlight henüz kurulmadı; kökteTEST_PAYLASIM_TR.md seçenekleri anlatır.


1.0.3/build13: yedek gemi seçimi ve ilk dokunuş düzeltmesi.1849 oyun+4PCM kontrolü, gerçek Godot penceresinde filo seçimi/geri dönüş ve paket kaynak denetimi geçti. Sefer kayıtları korunarak güncellenir.


1.0.4/build14: ödül gemisine dönüşte kendi özel silahı ve satın alınmış geliştirmeleri geri yüklenir.2358 oyun+4PCM kontrolü geçti.509 yeni kontrol, gerçek iOS PCK kaynakları üzerinde de geçti.
