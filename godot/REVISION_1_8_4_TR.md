# Galaxy Miner 1.8.4 · İnsan filosu ve savaş geri bildirimleri

21 Kasım 2026 · `codex/human-fleet-1-8-4` · 1.8.4 / build 32.

## İnsan filosu

Üç başlangıç gemisi, galaksi ödülü olan 100 gemi ve üç görev gemisi için 106 ayrı görsel üretildi. İnsan yapımı gövdelerde kokpit, bağlantı parçaları, motor nozulları, mekanik donanım ve aşınmış metal yüzeyler var. Renkler ve gövde biçimleri değişir; ilerleyen teknoloji kuşaklarında daha gelişmiş malzeme ve güç sistemleri görünür. Alien bossların biçim dili kullanılmaz.

Başlangıç gemilerinin hız, kalkan ve silah uzmanlıkları korunur. Yeni görseller oyun ve hangarda kullanılır; çarpışma alanları ve gemilerin fiziksel ölçekleri değişmez. Hareketli egzozlar her geminin kendi nozullarına bağlanır. Kurtarma nakliyesi, kaynak probu ve konvoy gemisi de yeni insan tasarımlarıyla çizilir.

Her görsel ayrı bir built-in image_gen çağrısıyla üretildi. İki görselin istenmeyen arka planı yine image_gen ile temizlendi. Son dosyalarda yalnızca teknik boyutlandırma, saydam boşluk ve WebP sıkıştırması uygulandı. 106 son kaynak görsel toplam 8,40 MiB tutar. Oyuncu gemisi önbelleği en fazla 12, görev gemisi önbelleği üç görsel saklar.

- Görseller: `assets/ships/*_v2.webp`
- 106 ayrı tasarım promptu: `assets/ships/human_briefs_v2.json`
- Dosya kimlikleri ve SHA-256 doğrulamaları: `assets/ships/human_manifest_v2.json`
- Motor bağlantıları: `data/human_pose_v2.tres`

## Füze ve boss etkileri

Güdümlü füzelerde daha dolgun iki fırlatma ve iki isabet sesi, daha belirgin iz ve çift çekirdekli kısa bir isabet patlaması var. Hedef yok olmasa da isabet geri bildirimi oluşur. Efekt sayısı mevcut parçacık sınırlarını kullanır.

10. stage sonunda boss gövdesi yaklaşık 2,8 saniyelik reaktör arızası boyunca görünür. İkincil patlamalar, ayrı kopma sesleri, son büyük patlama ve gövdenin kaybolması sırayla gerçekleşir. Bölüm, hem bu sahne hem sahadaki kalan tehditler bitince ilerler. İlk dokuz stage'de bossun kaçışı sürer. Yarım kalan parçalanma kaydedilip yüklenebilir; aynı zafer/ödül iki kere oluşmaz. F6, başlamış olan parçalanmayı tamamlar ve ikinci bir boss oluşturmaz.

Yeni sesler onaylanmış mevcut efektlerin katmanlarından oluşturuldu. Müziklerin içeriği ve müzik çalma düzeni bu revizyonda değiştirilmedi. SFX sınırlayıcısından alınan gerçek altı saniyelik miks kaydında tepe 0,5012, dijital kırpılma sayısı sıfırdır.

## Görev sonuçları

Kurtarılan kaptan teşekkür eder; kaynak probunun teslimi Dünya kontrolünden onay alır; yüzey/mağara görevleri bilimsel bir sonuç bildirir. Mesajın altında yalnızca gerçekten kazanılan maden, Xenite, kredi, puan ve yeni donanım gösterilir. Bilinen donanım için yeni özellik sözü verilmez. Kurtarılan yolcunun götürüleceği galaksi/stage ve varıştaki ayrı teşekkür/ödül de belirtilir.

Türkçe, İngilizce, İtalyanca, Almanca, İspanyolca ve Rusça desteklenir. Sonuç ekranı açıkken dil değişirse metin yeniden üretilir. Ödülün anlamsal verileri kayıt/yükleme sırasında korunur. Normal keşiflerde maden toplamaktan gelen puan da gerçek puan farkına dahildir; probe tesliminde verilmeyen bir maden ödülü yazılmaz.

## Güdümlü özel silah dengesi

Güdümlü avcı çekirdeğinin otomatik hedef seçimi, erken safhalarda benzer silahlardan fazla ekran temizleme avantajı sağlıyordu. Bu çekirdeğin hasar çarpanı ilk güç seviyesinde 0,70'tir; araştırma ilerledikçe artıp güç 60'ta 0,92'ye ulaşır. Yardımcı füze yuvası, diğer silahlar, satın alınmış kademeler, maden gelirleri ve fiyatlar bu değişiklikten etkilenmez.

20 saniyelik kontrollü hareketli dalga örneklerinde aynı güdümlü çekirdeğin yok ettiği hedefler galaksi 1'de 24'ten 18'e, galaksi 5'te 24'ten 17'ye, galaksi 20'de 22'den 17'ye ve galaksi 50'de 9'dan 8'e düştü. İlk güç seviyesindeki tek hedef çıktısı yaklaşık 55,3'ten 38,7 hasar/saniyeye indi. Yeni sefer, açılan gemilerle başlansa da önceki profilin maden bankasını taşımaz; mevcut yeni sefer kuralı doğrulandı.

## Ses dosyası boyutu

Kısa efektlerin WAV kaynakları geliştirme için korunur; Godot bunları mobil paketlerde QOA sıkıştırmasıyla kullanır. 52 kısa efektin kaynak toplamı 4.625.022 bayt, içe aktarılmış toplamı 955.240 bayttır: yaklaşık %79,3 azalma. Uzun WAV müzik masterları mobil dışa aktarımdan hariçtir; oyundaki müzikler OGG kullanır. Sık tekrarlanan kısa efektler için bu seçim Godot'un [resmî ses içe aktarma rehberiyle](https://docs.godotengine.org/en/4.4/tutorials/assets_pipeline/importing_audio_samples.html) uyumludur.

## Doğrulama

İşlev/içerik regresyonlarında toplam **11.630 başarılı, 0 başarısız** kontrol:

| Kontrol | Başarılı |
| --- | ---: |
| Yeni füze, boss parçalanması, görev sonuçları ve kayıt/dil davranışı | 98 |
| 106 insan görselinin hash, saydam kenar, yükleme, motor ve bellek kontrolleri | 530 |
| Telefon arayüzü | 593 |
| Keşif arayüzü | 2.628 |
| Gemiye özel silahın tekrar seçilmesi | 509 |
| Bölüm sonunda alan temizliği | 23 |
| Kampanya ve teorik boss dengesi | 53 |
| Savaş geri bildirimleri | 41 |
| F6 akış/kayıt regresyonları | 7.155 |

Ek olarak 100 özel silah çekirdeği iki mesafede toplam 200 canlı atış örneğinde denendi; ateş etmeyen çekirdek yoktur, en yüksek eşzamanlı mermi sayısı 127'dir. Güdümlü denge karşılaştırması, değişiklikten önce ve sonra 80'er kontrollü örnek kullanır. 1.000 nominal kampanya düzeninin teorik boss yok etme aralığı 17,2–39,7 saniyedir.

Bu ölçümler kontrollü regresyon ve hedefli savaş örnekleridir. Denge örneklerinde düşman karşı ateşi yoktur; 100 galaksinin tamamının bir insan tarafından gerçek zamanlı oynandığı veya uzun süreli telefon performansının ölçüldüğü iddia edilmez.

106 görselin tamamı temas sayfalarında gözden geçirildi. Başlangıç seçimi, ileri gemi, kurtarma/probe, dört dilde görev sonucu ve boss parçalanmasının beş anı gerçek OpenGL penceresinde 1280×720 ve 844×390 ölçülerinde incelendi.

## Paketler ve kurulum

iPhone ve Android paketlerinde ayrı ayrı **451 başarılı, 0 başarısız** içerik kontrolü alındı: 103 oyuncu gövdesi, üç görev gemisi, 100 boss gemisi/portresi, yeni QOA efektleri, müzikler, diller, sinematik, ana sahnenin yüklenmesi ve son boss hedef yazısı doğrulandı. Geliştirici/test betikleri mobil paketlerin dışında tutulur. Android APK kaynakları arşivden çıkarılarak aynı Godot kaynak yükleyicisiyle denetlendi; bu denetim fiziksel Android denemesi değildir.

Android test APK'si `exports/android/GalaxyMiner-1.8.4-test.apk`, yaklaşık 268,6 MiB'dir. Kimlik `com.setamod.galaxyminer`, versionCode 32; APK v2/v3 imzaları geçerlidir. Fiziksel Android cihazda bu revizyon denenmedi.

iPhone uygulaması 1.8.4/build 32 olarak derlendi, Apple imzası doğrulandı. İçindeki yaklaşık 215,4 MiB PCK, denetlenen paketle SHA-256 üzerinden aynıdır. iPhone'a kuruldu ve başlatıldı; kurulu sürüm cihazdan doğrulandı. Kurulumdan önce ve oyun açılmadan hemen sonra alınan kopyalardaki 10 profil/kayıt dosyasının tümü SHA-256 üzerinden birebir aynıdır. Yedekler yerel `artifacts/backups` klasöründe korunur.

Normal oyun: proje kökündeki `play-godot.command`. Ayrı kayıt kullanan hızlı ilerleme testi: `GalaxyMiner-F6-Test.command` / `GalaxyMiner-F6-Test.bat`; F6 uçuşu tamamlar, F2 yardım/kayıt panelini açar. Sinematik çalışma klasörleri bu revizyona dahil edilmedi.
