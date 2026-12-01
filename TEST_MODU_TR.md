# Galaxy Miner 1.9.21 — F6 hızlı ilerleme testi

GitHub’da `codex/cinematics-1-9-20` dalını seç, **Code → Download ZIP** ile projeyi indir ve ZIP’i aç. Özel depoya erişebilen bir GitHub hesabı ve Godot 4.7.2 gerekir.

- Mac: kökteki **GalaxyMiner-F6-Test.command** dosyasına çift tıkla. Godot.app Applications, Desktop veya Downloads klasöründe olabilir.
- Windows: **GalaxyMiner-F6-Test.bat** dosyasını aç. Godot çalıştırıcısını proje köküne **Godot.exe** adıyla koy veya PATH üzerinde `godot` olarak bulundur.
- Diğer sistemler: proje kökünden `godot --path godot --script res://tools/flow_test_session.gd`.

Pencere başlığında **Galaxy Miner 1.9.21 — Akış Testi / F6** görünmeli. İlk kullanımda gerekirse Godot editöründe `godot/project.godot` projesini içe aktar.

## Kontroller

**F6 / GEÇ:** kalan uçuşu tahmini ortalama maden ve ücretli tamir gerektiren aşınmayla tamamlar. Hangarda yükseltmeleri kendin satın alırsın. Mac işlev tuşu parlaklığı değiştiriyorsa Fn+F6 veya ekrandaki GEÇ düğmesini kullan.

**F2:** yardım, yeni test seferi ve test kaydı seçeneklerini açar. Paneli OYUNA DÖN / F2 ile kapat. F6 kullanmadan normal oynayabilirsin. Bu bir refleks otopilotu değildir; ölümsüzlük, bedava mineral veya otomatik yükseltme sağlamaz.

İkinci hangarda **KEŞİF SİNYALİ** çıkınca KEŞFİ OYNA ile yüzey/mağara/kurtarma görevine gir. F6 seçim ekranını atlamaz. ANA ROTADA KAL dersen aynı durakta KEŞİF menüsünden tekrar seçebilirsin. Gerçek manevra zorluğunu görmek için bu görevleri ve meteor kuşağını normal uçarak oyna.

Galaksi sonundaki gemi seçimini oyuncu yapar. Donanım yetersiz olduğu için boss süresi tahmini 180 saniyeyi aşıyorsa otomatik zafer verilmez; gerçek savaşı oynayabilir veya önceki kaydından farklı donanımla devam edebilirsin.

## 1.9.5’te neyi denemeli?

Son tehdit temizlenince görünür mineral kalmışsa 4–10 saniyelik toplama aralığı açılır. Süre mesafe ve gemi hızına bağlıdır. Mineraller bu sırada kaybolmaz; hepsi toplanınca geçilir. **DEVAM** erken bitirir. Bu aralıkta F6’ya basmak kalan mineralleri otomatik kazandırmadan geçişi tamamlar.

Dev asteroid geçitleri **1, 7, 13…97. galaksilerin** enkaz bölgelerinde tekrarlanır. İlk galakside 3. stage’den itibaren başlar. Kayalar, gerçek zemin ve mağara tavanı atışları durdurur. Düşmanlar ve mineraller açık koridorda kalır; mıknatıs kayadan geçerek çekmez.

Yeni ayrıntılı **manta/leech** canlıları özellikle **3, 9, 15… galaksilerin** canlı bulutsu bölgelerinde görülür; diğer bölgelerin düşman havuzunda da bulunabilir. Gezegen/mağara canlıları kendi ortam görsellerini kullanır.

Toplu kalibrasyon düğmesi kaldırıldı; güç ve atış hızı ayrı geliştirilir. ATIŞ sayfasındaki kılavuz iki geliştirmeyi açıklar. Oyuncu gemisine %3 kenar toleransı eklendi; çizim değişmedi, gerçek gövde isabetleri hâlâ hasar verir.

## Kayıtlar ve normal oyun

F6 kayıt alanı `user://galaxy_miner_flow13_test` olarak korunur ve normal oyun kayıtlarından ayrıdır. Ekonomiyi sıfırdan denemek için önce mevcut test seferini bir yuvaya kaydet, sonra F2 üzerinden yeni sefer aç.

Mac’te **play-godot.command**, Windows’ta **GalaxyMiner-Windows.bat** normal oyunu açar. Normal ve F6 aynı oyun düzeltmelerini kullanır. F6 testi bilgisayarda çalışır.

G010, G020, G030, G040 ve G050’nin son boss karşılaşmasından sonra bölüm sinematiği oynar. Film bittiğinde veya atlandığında kişisel yardım raporuna dönülür.

Açılış sinematiği test modunda yeni sefer başında da oynar. HİKÂYE menüsünden tekrar izleyebilirsin. İlk galakside 3., 6. ve 10. bölümler başlamadan önce birer sinematik daha oynar. İkinci galakside Orvex’in İşareti Kayıp Kapsül’ün sonunda, Uzakta Bir Koloni Atlas Konvoyu’nun sonunda ve Karantina Kodu son Haberleşme Rölesi’nin sonunda oynar. Orvex yenilince galaksi tamamlama ekranında koloninin telsiz cevabı duyulur. Asteroid kuşağı bitince Canlı Bulutsu oynar ve G003 hangarı açılır. G004’te 2. bölümü bitirince Damarın Bedeli oynar, ardından ilk Maden Karteli görevi başlar. G005’te 2. bölüm tamamlandığında, Haberleşme Rölesi görevinden önce Koloninin Işıkları oynar. F6/ATLA videoyu geçer. F2 paneli videoyu duraklatır.

G010 ile G070 arasındaki her onuncu galaksinin finalinde bölüm sinematiği oynar. Arşivin İlk Kilidi G060’ta, Yörüngeden Gelen Yanıt G070’te açılır.

## Kilitli ileri zorluklar

Yeni seferde zorluk satırının sağındaki okla ikinci sayfaya geç. F6 penceresinde **Extreme, Insane, Hell, Impossible** kampanyayı bitirmeden seçilebilir. Bu seferler deneme olarak işaretlenir; gerçek bitirme, puan ve başarım kazandırmaz. Normal oyunda dört mod, ilgili profil 100 galaksiyi gerçekten tamamlayınca açılır. Seçilen zorluk sefer sırasında değiştirilemez.

[Test ve sürüm notları](godot/REVISION_1_9_5_TR.md). Önceki 1.9.4 dalı `codex/solid-obstacles-1-9-4` geri dönüş için korunur.

1.9.6 canlılarını görmek için canlı bulutsu bölgesinde (3, 9, 15… galaksiler) bir uçuşu normal oyna. Yüzey keşfinin başı ile sonu arasında ufuk, arazi ve rüzgâr ayrı hızlarda kayar. F6 bu süreyi atlar.

1.9.7 yakın uzay katmanını görmek için bir uçuşu atlamadan oyna. Gemiye yakın toz, küçük yıldızlar ve siluetler kenarlarda daha hızlı kayar. Katmanı Ayarlar’daki parallax seçeneğiyle açıp kapatabilirsin.
