# Galaxy Miner 1.9.4 — F6 hızlı ilerleme testi

Mac’te **GalaxyMiner-F6-Test.command** dosyasına çift tıkla. Windows’ta **GalaxyMiner-F6-Test.bat** dosyasını aç. Pencere başlığı **Galaxy Miner 1.9.4 — Akış Testi / F6** olur.

- **F6 / GEÇ:** kalan uçuşu tahmini ortalama maden ve gerçek ücretli tamir gerektiren aşınmayla tamamlar. Hangarda geliştirmeleri kendin satın alırsın. F6 kullanmadan normal oynayabilirsin.
- **F2:** yardım, yeni test seferi ve kayıt seçeneklerini açar. Mac işlev tuşu parlaklık değiştiriyorsa Fn+F6 kullan veya GEÇ düğmesine bas.
- **KEŞİF SİNYALİ:** ikinci hangarda yüzey, mağara veya kurtarma seçimi çıkınca KEŞFİ OYNA ile gerçek görev açıklamasına gir. F6 seçim ekranını atlamaz. ANA ROTADA KAL dersen aynı durakta KEŞİF menüsünden tekrar seçebilirsin.
- Galaksi sonundaki gemi seçimini oyuncu yapar. Yetersiz donanımla 180 saniyeyi aşan boss tahmininde otomatik zafer verilmez; gerçek savaşı oynayabilir veya kaydından farklı donanımla devam edebilirsin.
- Keşiflerde F6 hesabı görev süresine bağlı yeni maden düşüş olasılığını kullanır. Meteor kuşağının manevra zorluğunu görmek için kuşağı normal uçarak oyna.

Ölümsüzlük, bedava mineral, otomatik yükseltme veya ikinci bir test konsolu yoktur. Bu, refleksleri ölçen bir otopilot değildir. Tahmin varsayımları ve sınırları [1.5 notlarında](godot/REVISION_1_5_TR.md).

Ekonomiyi sıfırdan değerlendirmek için mevcut seferini bir kayıt yuvasına kaydet, sonra F2 üzerinden yeni sefer aç. Mevcut test kayıt alanı `user://galaxy_miner_flow13_test` olarak korunur; normal oyun kayıtlarından ayrıdır. **play-godot.command** normal oyunu açar. Test araçları mobil pakete dahil edilmez.

## Arkadaşın kendi bilgisayarında

GitHub’da `codex/solid-obstacles-1-9-4` dalını seçip **Code → Download ZIP** ile bütün projeyi indir ve ZIP’i aç. Depo özel olduğu için GitHub’a erişimi olan hesabınla giriş yap. Lyonbach’ın depoda yazma yetkisi mevcut.

Godot 4.7.2 kurulu olmalı. Mac’te Godot.app uygulamasını Applications, Desktop veya Downloads klasörüne koy ve **GalaxyMiner-F6-Test.command** dosyasını aç. Windows’ta resmi Godot çalıştırıcısını proje köküne **Godot.exe** adıyla koyup **GalaxyMiner-F6-Test.bat** dosyasını aç. Windows’ta Godot PATH üzerinde `godot` adıyla varsa ayrıca dosya kopyalamak gerekmez.

Diğer sistemlerde proje kökünden: `godot --path godot --script res://tools/flow_test_session.gd`. İlk kullanımda editörde `godot/project.godot` projesini içe aktar.

Pencere başlığında **Akış Testi / F6** yazmalıdır. Açılan yardım panelini **OYUNA DÖN / F2** düğmesiyle kapat. **YENİ SEFER** üzerinden gemini seçip teste başla. Test panelindeki yeni sefer ve kayıt seçenekleri ayrı test kaydını kullanır. Gezegen/mağaralarda F6 seçersen görev özetlenir; manevra zorluğunu görmek için normal oyna.

Açılış sinematiği test modunda da yeni seferin başında oynar. Menüdeki **HİKÂYE** seçeneğiyle mevcut seferi değiştirmeden tekrar izleyebilirsin. **F6** veya ekrandaki **ATLA** düğmesi videoyu geçer. **F2** yardım panelini açınca video duraklar, paneli kapatınca devam eder.

## Yeni zorlukları deneme

Yeni seferde zorluk satırının sağındaki oka basarak ikinci sayfaya geç. **Extreme, Insane, Hell, Impossible**, bu ayrı F6 penceresinde kampanyayı bitirmeden seçilebilir. Böyle başlatılan sefer deneme olarak işaretlenir; gerçek bitirme, puan ve başarım kazandırmaz. Normal oyunda bu dört seçenek, ilgili oyuncu 100 galaksiyi gerçekten tamamladığında açılır. Seçilen zorluk sefer sırasında değiştirilemez.

Özellikle en üst modlarda uygun gemi ve ücretli geliştirmeler gerekir. F6 bir boss beceri testi değildir; savaşları ve meteor kuşaklarını normal oynayarak değerlendir. [1.8.5 ölçümleri ve model sınırları](godot/REVISION_1_8_5_TR.md).

Oyuncu profillerini denemek için Mac’te **play-godot.command** dosyasını aç. Windows’ta Godot editöründe **godot/project.godot** projesini açıp **F5** ile çalıştır.

## 1.9.4 kontrol noktaları

Güdümlü füze takıp gerçek uçuşta kısa ateşleme sesini dinle; eski uzun hava tıslaması olmamalı. Yüzey keşfini F6 kullanmadan oyna: gökyüzü/gezegen sabit uzak katmanda kalır, dağlar önünde ayrı kayar. Mağara hareketi ve çarpışılabilir zemin korunur. F6 tahmini bir hızlandırıcıdır; gerçek maden toplama ve hayatta kalma ölçümü için normal uçuş gerekir. [144 senaryolu ekonomi incelemesi](godot/ECONOMY_1_9_2_TR.md) F6’dan bağımsızdır.

## 1.9.4 engel kontrolleri

Dev asteroid çiftlerinin açıklığından ateş edebilirsin; kayanın kendisine isabet eden ana/yan atışlar, delici lazerler ve güdümlü füzeler kayada durur. Düşman atışlarında da aynı kural geçerlidir. Mineraller ile düşmanlar açık koridora yönelir; mıknatıs kayanın içinden mineral çekmez. Yüzeyin çarpışılan zemini ve mağaranın zemini/tavanı da aynı fizik kuralını kullanır. Bunu görmek için ilgili uçuşu F6 ile atlamadan oyna. Telefon yazılarını bilgisayarda taklit etmek için normal başlatıcıya `-- --phone-preview` parametresi verilebilir.
