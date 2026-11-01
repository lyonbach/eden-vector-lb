# 0.7 — Yeni Yurt

Bu tur 100 galaksiyi uzatmak yerine ilk iki galaksiyi örnek görev dizilimiyle zenginleştirir. Kampanyanın 100 × 10 yapısı sürer; sonraki 98 galaksi kural tabanlı görev, çevre ve boss aileleri kullanır. Tamamı ayrı tasarlanmış 1.000 hikâye bölümü değildir.

## Çevre ve savaş

- Dört özgün kozmik resim: Dünya çevresinde enkaz, pulsar, süpernova kalıntısı ve bulutsu. Buz/karanlık renkleriyle altı bölge görünümü; uzak katmanda hafif sürüklenme, önde hızlı yıldız paralaksı. Stage ilerledikçe kadraj yavaş kayar. PNG’ler `assets/backgrounds`; üretim istemleri aynı klasördeki `GENERATED_ASSETS.md` içinde.
- Altı detaylı makine gövdesi: dron, önleyici, taşıyıcı, maden toplayıcı, kalkanlı muhafız, keskin nişancı. İki organik yaratığın çizimi de ayrışır. Toplayıcı yakın madenleri çalar; yok edilirse geri düşürür. Muhafızın etkin ön kalkanı çoğu silahın hasarını azaltır; lazer/dalga onu aşar.
- Beş ayrı boss silueti: ağır hurda mavnası, yarık kanatlı pulsar gemisi, bölümlü gövde, madenci çekici, ikiz kale. Yolları ve saldırı desenleri ayrı; sonraki stagelerde gövdeye silah podları eklenir, mevcut can/atak ölçeği artar.
- Pulsar şeritleri 1,25 saniye önceden işaretlenir. Işın etkin olduğunda şeritte kalmak hasar verir. Görsel arka planın kendisi çarpışma nesnesi değildir.
- Ateşsiz kuşak; farklı boyut, hız, dönüş ve geliş zamanları olan asteroid kümelerinden oluşur. Hareketli geçilebilir koridor korunur. Süpürülmüş çarpışma hesabı hızlı taşları da yakalar; çarpma kalkanı/gövdeyi tüketir ve ölüm mümkündür. Kuşakta ateş, füze, Nova ve saha tamiri kapalıdır; çıkışta ücretli bakım vardır.

## Görev ve hikâye

İlk iki galaksinin ikinci uçuşlarında kurtarma kapsülü, zengin maden, kartel, konvoy, nişancı, röle, kalkan devriyesi ve canlı sürüsü gibi farklı vurgular bulunur. Bazıları etkileşimli görev, bazıları düşman/ganimet dağılımıdır. Kurtarmada kapsüle yaklaş; rölenin yakınında dört saniye kal; konvoyu uçuş bitene kadar koru. Başarısız yan görev kampanyayı kilitlemez. Ödüller galaksi/stage başına bir kere verilir; uçuşu tekrarlamak kredi çiftliği oluşturmaz.

İlk iki galakside altı kısa yazılı/resimli olay sahnesi vardır. Bütün sefer on ana hikâye başlığına bağlanır. Son boss sonrasında yeni yurda varış, Dünya’ya mesaj ve ilk yerleşim olmak üzere üç uzun resimli final sayfası; ardından sefer özeti gelir. Metin alanı telefonda kaydırılabilir. Oturum kaydı hikâye sayfasını da korur.

## Silah modülleri

Hangar → **Modül**, üç tamamlanmış stage sonrasında mineral karşılığı açılır. Takılmış modül ücretsiz etkinleştirilebilir/devreden çıkarılabilir. Silah değiştirmek yatırımı silmez; Prizma modülü ödül gemisine özel saklanır.

| Silah | Modül |
|---|---|
| Pulse | Yakındaki ikinci hedefe %45 hasarlı seken atış |
| Laser | Atış aralığı +%35; hasar +%45, delme +1 |
| Plasma | Yakındaki ikinci hedefe %35 enerji zinciri |
| Magma | %40 hasarlı, 4 sn ömürlü, 0,35 sn sonra kurulan yakınlık mayını; en çok 6 |
| Microwave | Daralan tek dalga; yönlerin toplam hasarı ×1,15 ve delme +1 |
| Prizma | Lazer/plazma paylaşımı 45/55; plazma yakındaki hedefe %30 zincir |

Modüller mevcut güç/hız kademelerinin yanında çalışır. Ekonomi ve tüm kampanya dengesi için gerçek uzun oyuncu testleri hâlâ gereklidir; nominal boss hasar modeli tek başına oynanabilirlik garantisi değildir.

## Sefer kaydı ve yedek gemi

1. Hangar, stage sonu veya galaksi ödülünde **SEFERİ KAYDET / F5**: `manual` kaydını yalnızca oyuncu günceller.
2. Otomatik `active` kaydı yalnızca kapanıp açarken kaldığın ekranı korur. Ölümde ücretsiz geri dönüş noktası oluşturmaz; yenilgi ve Game Over da kaydedilir.
3. İlk gemiye ek 3 yedek krediyle başlanır. Gemin patlarsa filondaki bir gövde için 1 kredi harca; yalnızca başarısız uçuş yeniden başlar. Satın alınmış donanım saklanır; taşınan madenlerin %25’i kaybolur. Farklı gövdenin kendine özgü silah bankası geçerlidir.
4. Krediyle alınmış son gemi de kaybolursa **Game Over**. Son manuel kaydı yükle veya baştan başla. Menüde **OTURUMA DEVAM** ile **SEFER KAYDINI YÜKLE** ayrı düğmelerdir.
5. Kurtarma görevi ve galaksi zaferi birer kredi kazandırır; kredi üst sınırı 99. Ödül yinelenmez. Manuel kayıt yüklemek, o andaki kredileri/kargoyu geri getirir.
6. Eski 0.6 güvenli kontrol noktası manuel yüklemeye sunulur. Kayıt şema4; önceki konum, maden ve donanım korunur.

## Deneme

`hileli-deneme.command` → F2. **Ateşsiz kuşak** düğmesi ölümsüzlüğü kapatır; ilk iki saniyelik giriş korumasından sonra hasar testi yapılır. **Kayıt / Kredi** sekmesinden kaydet/yükle, kredi ekle veya gemiyi patlat. **Oyun sonu** üç resimli finalin başını açar. Normal kayıtlar test profilinden ayrıdır.

`tools/preview_revision07.gd` gerçek Godot penceresinde bölge/boss/görev/kayıp/final ekranlarını `artifacts/godot-07-*` dosyalarına çeker; `-- --phone-preview` telefon oranını kullanır. Bunlar Git’e eklenmez.

0.7 doğrulaması: yeni akış için 54 kontrol; çekirdek 40, kampanya 52, önceki revizyon 47, test konsolu 45, mobil/ekipman 117 kontrol; dört ses-varlık testi. Masaüstü ve telefon oranlarında görsel kontrol. `lb/music` kaynaklı on müzik değiştirilmedi. Gerçek iPhone performansı ve imzalı uygulama bu turda doğrulanmadı.
