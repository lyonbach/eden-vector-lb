# Galaxy Miner 1.9.5 — ganimet toplama, canlılar ve kenar toleransı

## Bölüm sonundaki mineraller

Son düşman, mermi ve rota tehlikesi temizlendikten sonra ekranda görünür mineral kalmışsa mesafe/gemi hızına göre 4–10 saniyelik toplama aralığı açılır. Yeni saldırı gelmez; oyuncu gemiyi normal kontrol eder. Minerallerin yaşlanması durur, doğal sürüklenmeleri yavaşlar. Keşif arazisi bu kısa sürede sabit kalır. Mıknatıs ve normal mineral değerleri korunur; kayaların içinden çekim yapılmaz.

Bütün görünür mineraller toplanınca hemen geçilir. **DEVAM** erken bitirir; süre dolunca da rota ilerler. Geride kalan mineral otomatik verilmez. Mineral yoksa bekleme eklenmez. Ana/yan atışlar susar, gereksiz Nova tüketimi kapatılır. Normal hangar geçişleri, boss öncesi son dalga ve boss zaferi bu akışı kullanır. Atışsız meteor kuşağına boş bekleme eklenmez. Son stage bossunun 2,8 saniyelik parçalanması yine tamamlanır.

Kalan süre alan kaydında saklanır. Eski kayıtlarda bu alan yoksa varsayılan değerle devam edilir; profil/kayıt şeması değiştirilmedi. F6 toplama aralığını beklemeden geçebilir ve gerideki minerali bedava kazandırmaz. Mevcut F6 ortalama gelir hesabı korunur.

## Dev asteroid geçitlerinin dağılımı

Geçitler yalnız öğretici galakside değildi: enkaz bölgesi her altı galakside tekrarlanır. Böylece **1, 7, 13…97. galaksilerde** bulunur. İlk galakside 3. stage’den itibaren, sonraki enkaz galaksilerinde ilk stage’den itibaren uygun normal rotalarda oluşabilir. Boss ve özel keşif bölümlerine zorla eklenmedi. Mevcut dağılım korunup 100 galaksinin tamamında doğrulandı; diğer bölgelerin pulsar/sürü/koloni kimlikleri değiştirilmedi.

## Uzaydaki biyolojik yaratıklar

Basit çizgilerle çizilen **manta** ve **leech** ayrıntılı organik kabuk, zar/kemik dokusu ve kontrollü ışıklı damarlarla yenilendi. İnsan gemilerine veya mekanik alien savaş gemilerine benzemezler. Başları oyuncuya, sola bakar. Hafif zar/kuyruk hareketi kodla verilir; yeni bir video oynatıcı veya pahalı animasyon sistemi yoktur. Can/hasar/düşüş oranları değişmedi.

İki görsel yerleşik **image_gen** aracıyla üretildi. Oyun için saydamlığı koruyan 768×512 WebP dosyaları kullanılır:

- `assets/revision195/creatures/manta_v1.webp`
- `assets/revision195/creatures/leech_v1.webp`

Tam istemler, dosya boyutları ve SHA-256 değerleri `assets/revision195/prompts.json` içindedir. Gezegen ve mağara canlıları mevcut ortama özel görsellerini kullanır. İki yeni uzay dokusu önbellekte tutulur.

## Toplu kalibrasyon

Bu düğme ayrı bir güçlendirme veya indirim değildi. O anda açık bütün güç/hız kademelerini normal toplam maliyetleriyle satın alan bir kısayoldan ibaretti. Anlamı belirsiz olduğu için oyuncu arayüzünden ve satın alma komutlarından kaldırıldı. Güç ve atış hızı kendi düğmelerinden tek tek yükseltilir. ATIŞ sayfasındaki statik kılavuz ikisini açıklar; bütün yeni metinler altı dilde vardır. Eski geliştirme araçlarının kullandığı iç API, uyumluluk için korunur. Maliyetler değişmedi.

## Çok küçük isabet toleransı

103 oyuncu gemisinin görseli ve ham kontur verisi aynı. Çarpışma sınırına yaklaşık %3 iç pay eklendi; çoğu gövdede bu yaklaşık 1–3 oyun birimidir. Amaç kenar sıyırmalarını biraz affetmek. Mermi/asteroid sorgusu hem yeni hem eski kontura bakar; eski güvenli boşluk yeni bir isabete dönüşemez. Bank açısı, hızlı hareket taraması, gövde boşlukları ve gerçek gövde isabetleri korunur. Büyük kaya ve keşif zemini tepkilerinde de eski güvenli konumlar korunur. Düşmanların vurulma alanı küçültülmedi.

## Doğrulama

- Ganimet süresi, gerçek dokunmatik hareket, otomatik/erken geçiş, bedava ödül olmaması, Nova koruması, kayıt/yükleme, boss öncesi/sonrası akış, 100 galakside geçit dağılımı ve 103 gövdenin sınırları: 332 başarılı, 0 başarısız.
- Ham görsellere karşı kontur incelemesi ve gerçek gövde/tehlike/zemin kontrolleri: 1.315 başarılı, 0 başarısız. Ham geometri kontrolüyle küçük oyun toleransı ayrı doğrulanır.
- Akış, ekonomi, keşif, menüler, dokunmatik, kayıt ve dil dahil 13 grupta toplam 42.360 kontrol başarılı, başarısız 0.
- Bilgisayar ve telefon oranında gerçek render ile yeni canlılar, hareketleri, ganimet sayacı/DEVAM düğmesi ve ATIŞ kılavuzu altı dilde incelendi. `tools/verify_salvage195.gd` bunları kendi test kaydıyla üretir.
- Mobil içerik kontrolü `tools/verify_pack195.gd` ile yapılır. Geliştirme/test araçları mobil pakete dahil edilmez.

## Sürümler ve geri dönüş

Normal ve F6 aynı 1.9.5 kodunu kullanır. Yeni dal `codex/salvage-aliens-1-9-5`. Önceki `codex/solid-obstacles-1-9-4` dalı ve Android paketi korunur. Yeni Android dosyası `exports/android/GalaxyMiner-1.9.5-test.apk` (versionCode40); iPhone sürümü 1.9.5/build40.

Android ve iPhone kaynak paketlerinin her birinde 879 başarılı, 0 başarısız içerik kontrolü tamamlandı. Yeni saydam canlılar yüklenir ve kalibrasyon düğmesi paket arayüzünde yoktur. Android v2/v3 imzaları geçerli; fiziksel Android cihazda test edilmedi. iPhone imzası ve uygulama içindeki PCK’nin doğrulanan paketle SHA-256 eşliği kontrol edildi.

iPhone’a 1.9.5/build40 kuruldu ve uygulama başlatıldı. İlk açılıştan önce 15 profil/ayar/kayıt dosyasının tamamı kurulum öncesi yedekle SHA-256 düzeyinde aynı bulundu. Yerel yedekler `artifacts/backups` altında saklanır.
