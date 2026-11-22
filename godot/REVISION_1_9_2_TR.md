# Galaxy Miner 1.9.2 — yüzey derinliği, füze ateşlemesi ve ekonomi incelemesi

## Yüzeylerde tutarlı katmanlar

Yüzey görevlerinde bütün fotoğrafı diğer fotoğrafa eritmek dağları saydamlaştırabiliyor ve arka plandaki gezegeni öne geliyormuş gibi gösterebiliyordu. Artık görev başında tohuma göre seçilen tek uzak manzara/gezegen korunur. Önünde altı biyom için ayrı, saydam gökyüzülü fakat arazi içi opak bir dağ katmanı kayar. Arazi parçaları aynı kenarda dönüşümlü aynalanarak birleşir; fotoğraflar arasında alfa eritme yoktur. Uzak manzarada yalnızca çok yavaş ve kesintisiz kadraj hareketi vardır.

Altı yeni katman uygulamanın yerleşik `image_gen` aracıyla üretildi; toplam kaynak WebP boyutu 2,69 MB. Görseller `assets/revision192/surfaces`, tam üretim istemleri ve SHA-256 değerleri `assets/revision192/art_briefs_v1.json` içindedir. Aynı yüzey biyomu farklı görevlerde mevcut üç uzak manzaradan birini seçebilir. Çarpışılabilir ön zemin ve mağara geometrisi değiştirilmedi. Etkin görev için yalnızca bir yeni arazi dokusu tutulur.

## Güdümlü füze sesi

Rahatsız eden fren/hava boşaltma hissinin kaynağı önceki fırlatma sesindeki uzun bantlı itki kuyruğuydu. Yeni iki mono ateşleme varyantı 0,18/0,19 saniye: kısa, alçalan tonlu ve hızlı sönümlenen darbe. Sürekli hava/gürültü katmanı yoktur. Kaynaklar WAV; pakette düşük gecikmeli QOA olarak sıkıştırılır. Mevcut füze isabet/patlamaları, ana silahlar ve müziklere müdahale edilmedi. Önceki dosyalar geri dönüş için korunur. Üretici `tools/build_missile_audio192.py`, gerçek mikser doğrulaması `tools/verify_missile192.gd`.

## Ekonomi ve güçlenme kararı

144 kesintisiz sentetik ekonomi senaryosu, 32.768 gerçek asteroid ve 3.072 düşman maden örneğiyle incelendi. Ayrı 48 gerçek motor karşılaşması ücretli kazanılmış donanımlarla çalıştırıldı. Normal/orta varsayımda altı düzen 100 galaksilik ekonomik rotayı tamamlayabiliyor ve 50. galakside araştırma tükenmiyor. Ancak düşüş/toplama/hasar varsayımı sonucu ciddi değiştiriyor; bunlar insan oyun testleri değildir. Boss denemelerinde oyuncu saldırı verimini ayırmak için ölümsüzdür. [Tam yöntem, sonuç tablosu, sentetik raporlar ve sınırlar](ECONOMY_1_9_2_TR.md).

Bu sürümde maden gelirleri, ücretli tamir, geliştirme fiyatları, düşman hasarı veya HP’si değiştirilmedi. Düşük toplama oranlarını daha da sıkıştıran toplu gelir kesintisi uygulanmadı. Yüksek toplama/düşük hasarda rezerv birikmesi izlenecek; evrensel kusursuz denge iddiası yoktur.

## Doğrulama

- Yeni derinlik/ses ve denetim raporu testi: 514 başarılı, 0 başarısız. Uzun raporlar olmadan varsayılan test 289 başarılıdır.
- Dokunmatik başlangıç, stage temizliği, keşif, ekipman, ekonomi/akış, ses, kayıt ve diller dahil 14 regresyon grubunda 44.593 kontrol başarılı, başarısız 0.
- Altı biyomda gerçek render kareleriyle arazi birleşiminden önce/sonra gökyüzü karşılaştırıldı. Ortalama gökyüzü farkı %0,012–%0,081; test eşiği %0,2. Tüm görüntü farkı %1,29–%2,49; ani bütün fotoğraf değişimi yoktur. `tools/verify_depth192.gd` ile tekrarlanabilir.
- Gerçek SFX mikserinde 8 kontrol başarılı; tepe seviyeleri 0,191/0,177, kırpılma yoktur. Tını beğenisi oyuncu dinlemesiyle değerlendirilir.
- Mac M1’de yoğun sahnede gerçek 5 saniye simülasyon ve 240 ısınmış kare: bilgisayar %95 kare süresi 13,31 ms; telefon görünümü 12,03 ms. Fizik/oyun işlemi %95 süresi sırasıyla 1,91/1,04 ms. Bunlar fiziksel telefon performans ölçümü değildir.
- Gerçek Android ve iPhone kaynak paketlerinin her birinde 871 kontrol başarılı, 0 başarısız. Altı yeni doku, QOA ateşleme dosyaları, eski gemi/boss görselleri, diller, müzikler ve sinematik yüklenir. Araçlar, ham müzikler ve sentetik raporlar oyun paketine girmez.
- Android 1.9.2/versionCode37 APK’si hazır; v2/v3 imzaları geçerli. Fiziksel Android cihazda denenmedi.
- iPhone 1.9.2/build37 derlemesi ve imzası doğrulandı. Uygulamadaki PCK kontrol edilen PCK ile SHA-256 bakımından aynı. Telefona kuruldu ve açıldı; uygulama açılmadan önce 16 profil/kayıt dosyasının tamamı kurulum öncesi yedekle SHA-256 düzeyinde aynı bulundu.

## Açma ve geri dönüş

Bilgisayarda normal oyun `play-godot.command`, ayrı deneme kayıtlı F6 modu `GalaxyMiner-F6-Test.command` ile açılır. Windows F6 başlatıcısı `GalaxyMiner-F6-Test.bat`. Normal, test ve mobil sürümler aynı oyun değişikliklerini kullanır. Test araçları mobilde bulunmaz. Android dosyası `exports/android/GalaxyMiner-1.9.2-test.apk`.

Yeni dal `codex/economy-transitions-1-9-2`. Önceki `codex/alien-hulls-1-9-1` dalı ve 1.9.1 paketleri korunur. Kayıt şeması değişmedi. iPhone kurulum öncesi/sonrası yedekleri yalnızca yerelde `artifacts/backups` altında saklanır.
