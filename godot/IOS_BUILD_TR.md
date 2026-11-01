# Galaxy Miner — iPhone hazırlığı

İlk hedef iPhone. Güncel sürüm 0.9.0. Telefon altyapısı 0.4 sürümünde yatay kullanım, çentik/home göstergesi için güvenli alan, telefon arayüzü ve iki parmak kontrolü eklendi. Bunlar masaüstü Godot penceresinde ve girdi testlerinde doğrulandı; fiziksel iPhone'da çalıştırılmış bir paket henüz yok.

## Mac'te hemen dene

Proje kökündeki `preview-iphone.command` dosyasına çift tıkla. Telefon oranında bir pencere, örnek madenler ve ilk hangar açılır. Yan silahı takıp **Rotaya Devam** ile test edebilirsin. Önizleme kendi kayıtlarını `godot/tests/.tmp/phone-preview` içinde tutar; asıl sefer kayıtlarını değiştirmez. Ekrandaki çentik payı bir önizlemedir; gerçek cihazda sistemin bildirdiği güvenli alan kullanılır.

Asıl oyunu `play-godot.command` açar. Önizlemeyi menüden başlatmak için:

```sh
./play-godot.command --script res://tools/preview_phone.gd -- --phone-preview
```

## iOS dışa aktarma

`export_presets.cfg` içindeki **iOS** ayarı Xcode proje dosyası üretmek için hazırlandı; otomatik arşiv/IPA üretimi kapalı. Kimlik bilgisi veya imzalama sertifikası içermez. `com.setamod.galaxyminer` geliştirme tanımlayıcısıdır; imzalamada kendi hesabının kullanabildiği benzersiz tanımlayıcıyla eşleştirilmelidir.

2 Kasım 2026'da bu Mac'te **Xcode 27.1**, iOS SDK ve Simulator SDK görüldü. Godot **4.7.2** dışa aktarma şablonları kurulu değil; ilk imzalı iOS/Xcode dışa aktarma henüz doğrulanmadı. SDK27.1 görüldü; preset içindeki Team ID boş.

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

Bu geri bildirimler alınmadan iPhone kontrolünün veya performansının tamamlandığı varsayılmaz.

0.9 kaynakları iOS ayarıyla PCK veri paketine aktarıldı; paketten 200 yeni boss görseli ve son galaksi sahnesi yüklendi. Test/hile araçları pakete girmedi. Bu veri paketi doğrulaması bir iPhone uygulaması derlemesi değildir; imzalı iOS/Xcode dışa aktarma ve gerçek cihaz testi hâlâ bekliyor.
