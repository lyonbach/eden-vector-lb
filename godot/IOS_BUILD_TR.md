# Galaxy Miner — iPhone hazırlığı

## Sürüm durumu

Bu geliştirme dalı **1.2.0 / build 16** bilgisayar denemesidir. Yeni sürümün iPhone kurulumu ve fiziksel cihaz oynanış testi henüz yapılmadı. Son mobil test sürümü **1.0.4 / build 14** olarak korunur. Bilgisayar denemesinin başarılı olması mobil performansın doğrulandığı anlamına gelmez.

## Bilgisayarda dene

Proje kökündeki `kesif-deneme.command` dosyası ayrı kayıt kullanan 1.2 denemesini açar. **F2** menüsünden gezegen, mağara, kurtarma ve kaynak gönderme görevleri seçilebilir. Gerçek ekonomiyle başlamak için **Yeni Sefer** kullanılmalıdır.

`preview-iphone.command` telefon oranında arayüz önizlemesi açar. Gerçek cihazda işletim sisteminin bildirdiği güvenli alan kullanılır. Asıl oyunu `play-godot.command` başlatır.

## iOS dışa aktarma

Projede Godot **4.7.2.stable** kullanılır. Motorla aynı sürümün resmi iOS dışa aktarma şablonları ve uyumlu Xcode/iOS SDK gerekir. Resmi kaynak: [Godot 4.7.2 sürümü](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable).

`export_presets.cfg` içindeki **iOS** ayarı Xcode projesi üretmek içindir; otomatik arşiv/IPA üretimi kapalıdır. Kimlik bilgisi veya imzalama sertifikası içermez. `com.setamod.galaxyminer` geliştirme tanımlayıcısı, imzalamada hesabın kullanabildiği benzersiz tanımlayıcıyla eşleştirilmelidir. Mobil dışa aktarım için ETC2/ASTC içe aktarma ayarı etkin tutulmalıdır.

1. Godot'un **Manage Export Templates / Dışa Aktarma Şablonlarını Yönet** ekranından motorla aynı sürümün şablonlarını yükle.
2. **Project → Export → iOS** altında kendi Apple **Team ID** değerini seç ve Bundle Identifier'ı eşleştir. Depodaki Team ID ve imzalama seçimi boş bırakılır.
3. **Export Project** ile Git dışında tutulan bir çıktı klasörüne `GalaxyMiner` adıyla Xcode projesi üret. Dosya adında boşluk kullanma.
4. Xcode'da üretilen `.xcodeproj` dosyasını aç. **Signing & Capabilities** altında uygun Team'i seç; bağlı iPhone'u hedefle ve çalıştır. Apple hesabına giriş veya sözleşme kabulünü hesap sahibi tamamlar.

Sertifikalar, profiller, cihaz kimlikleri ve üretilen Xcode dosyaları Git'e alınmamalıdır. Güncellemeden önce mevcut uygulama kayıtlarını yedekle. Paket içeriğinde masaüstü test ve hile araçlarının bulunmadığını kontrol et.

Ayarlar Godot'un [iOS dışa aktarma rehberine](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html) ve [iOS dışa aktarma seçeneklerine](https://docs.godotengine.org/en/stable/classes/class_editorexportplatformios.html) göre hazırlanır. App Store veya TestFlight dağıtımı bu dalın bilgisayar denemesine dahil değildir.

## Fiziksel cihaz turu

- İki yatay yönde metinlerin ve düğmelerin güvenli alanda kalmasını kontrol et.
- İki taraftan sürüklemeyi, Nova/tamir düğmelerini, ilk dokunuşu ve uygulama arka plana geçince hareketin durmasını dene.
- Dört isimli kayıt yuvasını, sanal klavyeyi, kaydet/yükle işlemlerini ve önceki sürümden kayıt taşımayı kontrol et.
- Gezegen, mağara, kurtarma ve kaynak gönderme görevlerinde dokunmatik hissi, ses gecikmesini, titreşimi ve yoğun çatışma performansını değerlendir.
- Menü/rehber/filo kaydırmasını altı dilde kontrol et; özel silahların gemi değişiminden sonra korunduğunu doğrula.

Masaüstü otomatik kontrollerinin kapsamı ve sınırlamaları `REVISION_1_2_TR.md` ile `BALANCE_1_1_TR.md` dosyalarında açıklanır. Fiziksel iPhone oynanışı ve uzun süreli performans ayrıca doğrulanmalıdır.
