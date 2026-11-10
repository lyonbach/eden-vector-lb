# Galaxy Miner 1.5.0 — keşif ve mobil düzenleme

Bu sürüm ayrı `codex/mission-mobile-1-5` dalındadır. 1.4.2 kaynakları önceki dalda ve yerel yedek ZIP'inde korunur. Gemi kimlikleri ve mevcut sefer kayıtları değişmez.

## Oynanış

- Yeni yüzey, mağara ve kurtarma teklifleri daha dirençli yaratıklar, daha sık dalgalar ve aralıklı çiftli saldırılar kullanır. Sefer ilerledikçe baskı yavaşça artar. Mağaraların geçitleri daralır; yüzey engelleri yükselir. Tarama noktaları farklı yüksekliklerdedir ve yaklaşmayı gerektirir. Beş numune hedefi, minimum uçuş süresi ve altı düşmanlık normal hurda sınırı korunur.
- Eski bir kayıtta hâlen devam eden keşfin duvarları oyuncunun üzerine taşınmaz: eski aktif görev kendi haritasını ve güç ayarını tamamlar. Yeni görevler yeni zorluk düzenini kullanır.
- Görev hedefi tamamlandığında saat artık bölüm sonuna sıçramaz. Görseller ve çarpışma haritası kesintisiz ilerler; yeni geliş durur, kalan tehditler temizlenince sonuç ekranı açılır. Gezegen/mağara sonundaki ani kayma bu zaman sıçramasından kaynaklanıyordu.
- 99 ateşsiz geçiş kuşağında her sonraki galaksi hızı ve geliş sıklığını artırır; ileride asteroid sayısı da yükselir. Güvenli koridor daralır. Aynı dalgadaki kayalar aynı yatay hızda ve dikey sürüklenme olmadan ilerleyerek koridoru kapatmaz. Manevra mesafesi en yavaş başlangıç gemisi ve zorluk seçenekleriyle denetlenir. Kuşakta çarpışma gerçek hasar verir ve gemiyi yok edebilir; tamir ve ateş kapalıdır.
- Dyson bölgeleri kaldırılmadı: **31–35, 61–65 ve 91–95. galaksilerdedir**. Kolektör küresi, özel devriyeler ve önceden uyarılı boss ışınları korunur.

## Gemi seçimi ve menüler

100 ödül gemisi artık uluslararası, ASCII karakterli ve her dilde aynı kalan özel adlar taşır. Başlangıç gemileri KESTREL / AEGIS / RAVAGER kalır. `relic_NNN` kayıt kimlikleri değişmez.

Yeni Sefer ekranı bütün açılmış hangarı üçlü sayfalarda gösterir. Oklarla sonraki gemilere geçilir; ilk görünen gemi seçilir, diğer gemiye dokunarak seçim değiştirilir. Seçilen ad ve değerler hemen altta görünür. Yeni gemiyle yeni sefere başlamak için ayrı Filo ekranına girmek gerekmez. Filo ekranı ayrıntılı inceleme için korunur. Yeni sefer seçimi devam eden kaydı ancak mevcut onay ekranından sonra değiştirir.

Sabit açıklamalar farklı dillerin satır yüksekliklerine göre sığdırılır. Hangardaki uzun silah/donanım açıklamaları kendi alanında kaydırılır; düğmelerin üzerine taşmaz. Telefonda kayıt düğmesindeki F5 ve rehberdeki bilgisayar tuşları kaldırıldı. Masaüstü kısayolları masaüstünde korunur.

## Müzik

**Hiçbir kayıt işlenmedi veya değiştirilmedi.** 13 orijinal WAV ve PCM içerikleri önceki sürümle aynı kalır. Tek müzik sesi, önceki menü teması ve SFX ayrımı korunur.

Normal uçuş listesine Digital Dojo, Sector 7 Glitch ve Hyperspace eklendi. İlk üç galakside yan görev yapmadan da üçünü duyabilirsin. Liste yaklaşık iki stagede bir değişir; görev ve Dyson temaları ayrıca korunur. Seslere katman, normalleştirme veya döngü düzenlemesi uygulanmaz.

## F6 ile hızlı bilgisayar testi

Kökteki **GalaxyMiner-F6-Test.command** (Mac) ve **GalaxyMiner-F6-Test.bat** (Windows) bu amaçla açıkça adlandırıldı. Ayrıntılar [F6 test rehberinde](../TEST_MODU_TR.md). F6 kalan kısmı tahmini ortalama kaynak ve aşınmayla tamamlar; gerçek hangarda yükseltmeleri oyuncu alır. F6 kullanılmadan normal oynanabilir. Keşif seçimi ve galaksi sonundaki gemi seçimi otomatik atlanmaz. F2 yardım/kayıt menüsüdür.

Test kaydı normal kampanyadan ayrıdır; önceki F6 seferleri korunur. Bu araç düşmanlardan kaçınmayı ve boss becerisini ölçmez. Gezegen/mağara zorluğunu değerlendirmek için görevi F6 kullanmadan oyna. Normal iPhone/Android paketlerinde bu araç ve masaüstü kısayolları bulunmaz.

## Doğrulama ve kapsam

Geçmiş kayıt/dokunmatik/ekonomi/hikâye kontrolleri, yeni görev sonu zaman sürekliliği, 103 geminin altı dilde ad korunumu, bütün kuşakların artan zorluğu ve kaçılabilir koridorları, erken müzik çeşitliliği ve doğrudan yeni gemi seçimi otomatik denetlenir. Masaüstü ve telefon oranlarında altı dilde menü görselleri ayrıca incelenir. Bu kontroller tam 100 galaksilik insan oynanışı veya uzun süreli fiziksel cihaz performans testi değildir.

Çalışma makinesindeki test kanıtları ve mobil derleme/kurulum sonucu `artifacts/revision15` altında tutulur. Cihaz kimlikleri, imzalama bilgileri, kişisel kayıt yedekleri ve üretilen Xcode dosyaları depoya alınmaz.

## Paket sonucu

22 regresyon paketinde **31.850 kontrol**, ayrıca orijinal müzik oynatımında **91 native kontrol** geçti. Altı dilde telefon ve masaüstü oranlarında toplam **134 görüntü** incelendi; sabit metin alanlarında taşma bulunmadı. Eski iPhone seferinin yeni paketle açılması ve kaynak/yükseltme/kredi korunumu doğrulandı.

**iPhone: 1.5.0/build21 kuruldu ve başlatıldı.** Önceki uygulama kayıtları korunur ve yerel yedeği vardır. Android APK derlendi ve imzası doğrulandı; fiziksel Android testi yapılmadı. Windows F6 başlatıcısı kaynakta hazırdır; bu makinede Windows üzerinde çalıştırılmadı. Masaüstü testi Godot 4.7.2 kurulumunu gerektirir.
