# Galaxy Miner 1.8.3 · Boss kimlikleri ve arayüz rötuşları

21 Kasım 2026 · `codex/visual-polish-1-8-3` · paket sürümü 1.8.3 / build 31.

## Dil uyumu

Boss aşamasındaki bölüm/hedef yazıları ve bakım menüsündeki numaralı küçük başlıklar, seçilen dili izler. Birleşik metinler çevrilirken sayı ve ayraçların yanlış sırada ayrılması düzeltildi. Konum/bakım sayacı, toplu geliştirme bedeli ve modül takma düğmesi için tam çeviri şablonları eklendi.

Aynı görünür arayüz, dil değişince önceki çeviriyi kaynak metin sanmadan yeniden çevrilir. Kurtarma, röle ve konvoy etiketleri ile oluşum öncüsü de dil sistemini kullanır. Gemi ve kaptan özel isimleri korunur.

## Yeni içerik işaretleri

- Yeni araştırma açılan bakım sekmelerinde yavaşça parlayan köşeler ve küçük bir ışık noktası görünür.
- Discovery Signal / Explore ve Earth / Voyage görevlerinin ayrı okunma durumları vardır.
- Sekme açıldığında işaret söner. Sonradan yeni bir kademe, görev veya keşif açılırsa tekrar görünür.
- Maden biriktirmek veya bilinen bir geliştirmeyi satın almak, aynı bildirimi tekrar oluşturmaz.
- Okunma bilgisi etkin sefer kaydına hemen yazılır. Arayüz yeniden kurulsa veya uygulama kapansa da korunur.
- İşaretler dokunma alanlarını engellemez; aynı kod telefon, bilgisayar ve F6 modunda kullanılır.

## Bosslar ve keşif canlıları

100 kaptanın her biri için ayrı bir alien portresi, her kaptana ait ayrı bir savaş gemisi üretildi. On görsel kültür; malzeme, gövde biçimi, donanım ve karakter anatomisiyle ayrışır. Aynı kültürdeki kaptanların da ayrı yüzleri ve gemileri vardır. Gemiyle pilotun renkleri ve malzeme dili eşleşir.

Yeni gemilerde eski çizimlerin bağımsız duran motor üçgenleri, düz ek taretleri ve Dyson panelleri kullanılmaz. Kalkan zırh işareti yeni gövdeye yakın çizilir. Mevcut saldırılar, boss ilerleyişi, hasar, ekonomi ve gemi geliştirme kuralları korunur.

Altı yüzey ve altı mağara ortamının kendine ait canlıları vardır: volkanik kabuklar, buz kanatları, mantar/spor dokuları, kum zırhları, fosil yapılar, gelgit canlıları; kristal, magma, buz, kök, arşiv ve manyetik mağara türleri. Yeni düşman kayıtları ortam kimliğini taşır; eski kayıtlar etkin görevden doğru türü çıkarır.

Son görseller JPEG ve alfa kanallı WebP biçimindedir. Bellek önbellekleri en fazla altı boss gemisi/portresi ve dört keşif canlısı tutar; oyun kapanırken temizlenir. Önceki SVG görseller yedek olarak korunur.

## Kaynak ve tasarım kayıtları

- Portreler: `assets/bosses/portraits/captain_###_v2.jpg`
- Gemiler: `assets/bosses/ships/boss_###_v2.webp`
- Ortam canlıları: `assets/enemies/biomes/*_v2.webp`
- Tasarım promptları: `assets/bosses/portrait_briefs_v2.json`, `assets/bosses/ship_briefs_v2.json`, `assets/enemies/biomes/creature_briefs_v2.json`.
- Son dosyaların SHA-256 doğrulamaları: `assets/bosses/art_manifest_v2.json`.

Her görsel ayrı bir built-in image_gen çağrısıyla üretildi. Sonradan yalnızca boyutlandırma, şeffaf boşluk ve dosya sıkıştırması uygulandı. Önceki sinematik/video çalışma klasörü bu revizyona dahil edilmedi.

## Doğrulama

- 212 son görselin boyut, şeffaf kenar, kimlik, hash, yükleme ve bellek sınırları: 1.075 başarılı, 0 başarısız. Sıkıştırılmış kaynak görseller toplam 20,81 MiB.
- Dil senkronizasyonu: 335 başarılı, 0 başarısız.
- Altı dilde menü, bakım, görev ve hikâye taraması: 16.554 görünen alan, 0 çözülmemiş Türkçe sızıntısı.
- Bildirimler ve kayda anında yazılmaları: 19 başarılı, 0 başarısız.
- Telefon arayüzü: 593 başarılı, 0 başarısız.
- Keşif arayüzü: 2.628 başarılı, 0 başarısız.
- Savaş efektleri: 41 başarılı, 0 başarısız.
- F6 ilerleme/kayıt regresyonları: 7.153 başarılı, 0 başarısız.
- Boss, bakım ve ortam görselleri gerçek OpenGL penceresinde 1280×720 ve 844×390 ölçülerinde incelendi.

Bu kontroller hedefli regresyon ve görsel denemelerdir; 100 galaksinin tamamının gerçek zamanlı oynandığı anlamına gelmez.

## Mobil paket doğrulaması

iPhone veri paketi 100 yeni gövdeyi, 100 portreyi, 12 canlıyı, altı dili ve açılış videosunu içerir; paket denetimi 0 başarısız sonuç verdi. İmzalı uygulama 1.8.3/build 31 olarak doğrulandı. İçindeki PCK, denetlenen kaynak paketle SHA-256 üzerinden aynıdır; uygulama imzası geçerlidir.

Android test APK'si 1.8.3/versionCode 31, `com.setamod.galaxyminer` kimliğiyle üretildi. APK v2/v3 imzası doğrulandı. Test/geliştirici betikleri mobil paketlerin dışındadır. Android fiziksel cihazda bu revizyon için denenmedi. APK yaklaşık 246 MiB, iPhone veri paketi yaklaşık 193 MiB'dir.

## Akıcılık örnekleri

Mac üzerinde gerçek OpenGL penceresinde, F6 paneli açıkken son boss ve ileri bir mağara görevi ayrı ayrı 20 saniye ölçüldü. İlk iki saniye ısınma olarak dışarıda tutuldu. Son boss örneğinde yüzde 99 kare aralığı 6,96 ms, en uzun aralık 20,11 ms; mağarada 6,96 ms ve 19,94 ms oldu. Tekrarlayan bir takılma saptanmadı. Bunlar kısa Mac ölçümleridir; gerçek telefonun uzun süreli performans ölçümü değildir.

## iPhone kurulumu ve kayıt koruması

1.8.3/build 31 aynı uygulama kimliğiyle iPhone'a kuruldu; kurulu sürüm cihazdan doğrulandı. Kurulumdan hemen önce alınan yedekle, kurulumdan sonra oyun açılmadan alınan kopya karşılaştırıldı: 10 profil/kayıt dosyasının tamamı SHA-256 üzerinden birebir aynı kaldı. Yedekler yerelde `artifacts/backups/iphone-before-1.8.3-2026-11-21` altında korunur.
