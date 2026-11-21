# Galaxy Miner 1.9.0 · Uçuş hissi ve görsel bütünlük

22 Kasım 2026 · `codex/flight-depth-1-9-0` · 1.9.0 / build 35.

## Telefon kontrolü ve boss konuşmaları

Eski dokunmatik düzen, parmak kaydırmasını geminin ulaşacağı bir konuma çeviriyordu. Gemi bu noktaya ulaşınca duruyor, özellikle sağ tarafta başparmağa yeni hareket alanı gerektiriyordu. Artık ekranın iki yanındaki boş alanda kısa bir kaydırma yapıp basılı tutmak o yönde sürekli hareket ettirir. Parmağı kaldırmak gemiyi mevcut ivme/fren değerleriyle durdurur. Ekran kenarında biriken fazladan hareket temizlenir; ters yöne dönmek için uzun bir geri kaydırma gerekmez. Gemi sınıflarının hız ve ivme farkları korunur. Fareyle hassas konum takibi ve klavye kontrolü sürer. Nasıl oynanır açıklaması altı dilde güncellendi.

Boss yenildikten sonra son düşman/asteroidleri temizlemek için ateş kullanılabilir. Alan temizlenip boss konuşması başladığında ana silah, yan silah ve füze atışları durur; kalan dost mermileri/mayınları ve silah sesleri temizlenir. Müzik ve boss patlama sesleri kesilmez. Konuşma sırasında alınmış eski kayıtlar da aynı temizlikten geçer.

## Görseller ve ilerleme hissi

- Yakın katmanda 18 soluk, kısa uzay tozu izi ve kenarlarda sekiz küçük kaya parçası ileri hareketi daha görünür kılar. Bu öğeler oyun rastgelelik akışını kullanmaz; mineral veya düşman mermisi renklerini taklit etmez. Mevcut parallax ayarıyla kapanır.
- Altı normal düşman gövdesi ve üç Dyson düşman gövdesi, farklı siluet ve malzemelerle yenilendi. Önceki boyutlar ve düşman çarpışma yarıçapları korunur.
- Hızlı enkazlar artık ok biçimli üçgen yerine üç farklı ayrıntılı gövde/motor/kaya parçası kullanır. Uyarı, hız, hasar ve çarpışma davranışları korunur.
- Pulse/Laser/Plasma yan modülleri insan filosunun metal, bağlantı ve malzeme diline uyar. 103 geminin alfa maskesinden ayrı montaj noktaları çıkarıldı. Modülün namlusu ile gerçek mermi çıkışı aynı konumu kullanır; hasar/atış aralığı değiştirilmedi.
- Yeni dar geçitler metal çubuk yerine geniş, kırıklı ve yok edilemeyen kaya çıkıntılarıdır. Çizim ve çarpışma aynı poligondan üretilir; hızlı geçişlerde aradan atlama kontrolü yapılır. Açık koridorun eski genişlik/hareket düzeni korunur. Kayıtta zaten bulunan eski geçitler önceki çarpışma geometrileriyle tamamlanır. Uyarı ve bölge açıklaması altı dilde yenilendi.

28 yeni görsel, yerleşik **image_gen** ile ayrı ayrı üretildi: 9 düşman, 3 enkaz, 3 yan modül, 1 kaya malzemesi ve 12 gezegen panoraması. Çıktılara yalnızca teknik boyutlandırma, boş alfa payını kırpma ve WebP/JPEG kodlaması uygulandı. Yeni kaynak görsellerin toplamı yaklaşık 4,9 MB. İstemler, dosya ölçüleri ve SHA-256 değerleri: `assets/revision190/art_briefs_v1.json`.

## Yüzey görevleri ve ekonomi

Altı gezegen türünün her birinde eski manzaraya iki ayrı yeni panorama eklendi. Mekânsal bölümler farklı manzaralara yumuşak geçişle bağlanır; ayna varyasyonları kısa döngü hissini azaltır. Bu sistem sınırsız sayıda benzersiz resim üretmez. Ön plandaki mevcut, fiziksel zeminle örtüşen doku ağı korunur. Mağara geometrisi ve kayıtlı görev rotaları değiştirilmez.

Yeni panoramalar görev brifinginde hazırlanır. Aynı anda yalnızca etkin gezegenin iki yeni panoraması tutulur; düşman görsel önbelleği altı gövdeyle sınırlıdır.

Yüzey görevlerinde her üç dalganın ikisinde iki canlı gelir: ortalama yoğunluk yaklaşık %25 artar. Mağara/kurtarma/probe dalga sayısı korunur. Maden şansı yeni planlanan düşman sayısına bölünür; tam temizlenen normal zorluktaki görevde hedef ortalama altı standart yağma ödülüdür. İlk ödüllerden sonra çalışan kesin bir kapatma kotası yoktur. F6 ekonomik ilerleme hesabı da aynı dalga boyutu işlevini kullanır. Standart savaşın hasar, geliştirme maliyeti ve mineral değerleri değişmez.

## Doğrulama

- Yeni uçuş/görsel regresyonu: hem telefon önizlemesinde hem bilgisayarda **2.682 başarılı, 0 başarısız**. Kısa kaydırmayı tutma, iki yönde kenardan dönüş, bırakınca fren, fare davranışı, boss sonrası ateş, 103 gövdede sağlam montaj/gerçek namlu çıkışı, kaya geçidi çarpışması, kesintisiz panorama kapsamı ve görsel bellek sınırları kontrol edildi.
- Keşif, arayüz, akış/ekonomi modeli, kayıt/zorluk, savaş, mobil ve ilk dokunuşu içeren 12 regresyon grubu: başarısız sıfır. Son ses/yerleşim kontrolü 1.119; dil eşleme kontrolü 335 başarılı.
- Dokuz görev süresi/ilerleme örneğinde 512'şer rastgele yağma denemesi: ortalama **5,9–6,2** standart ödül. Görevin başı/ortası/sonunda ödül gelmeye devam eder; 18 dağılım kontrolü başarılı.
- Altı yüzeyin üç ayrı ilerleme noktasında, telefon ve bilgisayar görünümünde sahneler incelendi. Düşmanlar, enkazlar, kaya geçidi ve örnek yan silah montajları gerçek grafik penceresinde kontrol edildi.
- Bu Mac'in yerel grafik penceresinde 240 ısınmış karelik yoğun sahne örneği: bilgisayarda medyan 9,1 ms / %95 12,1 ms; telefon önizlemesinde medyan 8,9 ms / %95 12,7 ms. Bu, fiziksel iPhone veya Android performans ölçümü değildir; tüm 100 galaksinin elle oynandığı anlamına gelmez.
- iPhone PCK ve Android APK içeriğinde ayrı ayrı **723 başarılı, 0 başarısız** kontrol. Yeni görseller, montaj verisi, dil dosyaları, mevcut sinematik/müzikler ve eski kayıt geçişleri yüklenir. Geliştirme/test araçları mobil paketlerde bulunmaz.
- iPhone uygulaması 1.9.0/build35 olarak derlendi; imzası ve uygulama içindeki PCK'nin kontrol edilen paketle SHA-256 eşliği doğrulandı. Android APK 1.9.0/versionCode35 olarak hazırlandı; v2/v3 imzaları geçerli. Fiziksel Android denemesi yapılmadı.

## Çalıştırma ve geri dönüş

Bilgisayarda `play-godot.command`, F6 hızlı ilerleme için `GalaxyMiner-F6-Test.command` kullanılır. İkisi de aynı güncel oynanış kodunu çalıştırır. Android test paketi: `exports/android/GalaxyMiner-1.9.0-test.apk`.

Önceki 1.8.6 kaynak dalı `codex/audio-layout-1-8-6` ve eski paketler korunur. Telefonun kurulum öncesi kayıt yedekleri yerel `artifacts/backups` altındadır. Kayıt şeması değiştirilmedi. iPhone güncellendi ve yeni uygulama başlatıldı. Kurulum öncesi ve uygulama açılmadan sonraki 16 profil/kayıt dosyası SHA-256 üzerinden birebir aynıdır.

Tekrar çalıştırılabilir kontroller: `tests/test_flight_depth190.gd`, `tests/test_salvage182.gd`. Grafik penceresi incelemesi için `--script res://tools/verify_flight190.gd --audio-driver Dummy`; telefon görünümü için `-- --phone-preview` eklenir. Paket içeriği kontrolü `tools/verify_pack190.gd` ile gerçek PCK veya APK içinden çıkarılmış kaynak paketi üzerinde çalıştırılır. Bu araçlar normal oyuncu kayıtlarını kullanmaz ve mobil paketlerin dışında kalır.
