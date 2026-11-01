# 0.8 — Yüz Ufuk

0.7’de on büyük hikâye bölümünün başlıkları, ilk iki galaksi olayları ve temel silah modülleri vardı. 0.8 bu iskeleti bütün kampanyanın açılış/keşif/sonuç akışına ve gözle görülür bölge mekaniklerine bağlar.

## Filo ve özel silahlar

100 ödül gemisi yeniden çizildi: 20 ayrı gövde mimarisi ve beş farklı yapısal konfigürasyon. Renkten bağımsız ana gövde geometrileri 100 farklıdır. Çatal, halka, asimetrik madenci, ikiz motor, hilal, elmas, çekiç, yıldız ve katamaran gibi gövdeler kullanılır. Kaynak: `tools/build_campaign_assets.py`; 0.7 düşman gövdeleri değişmez.

Her ödül gövdesi bir özel silah düzenine sahiptir: **10 fiziksel atış biçimi × 10 ikincil etki = 100 farklı eşleşme**. Bunlar 100 ayrı elle yazılmış silah motoru değildir; ortak, sınırlandırılmış bileşenlerden kurulur. Atışlar, etki işaretleri, menzil ve hedefe tepkiler farklıdır.

| Atış biçimleri | Etki sistemleri |
|---|---|
| Çift Sarmal, Ray Treni, Yörünge, Bumerang, Kristal Yelpaze | Yankı, Zincir, Buz, Kor, Parçalanma |
| Kor Alevi, Hilal Dalgası, İyon Mızrağı, Avcı Dron, Çapraz Ateş | Çekim, Sekme, Delici, Şok, Rezonans |

Galaksi ödülünde yeni gövde seçilince özel silahı otomatik takılır. Başka bir temel silaha geçmek onu silmez; silah listesinin sonunda tekrar seçilir. Özel güç/hız bankası ve üç çekirdek kademesi gövdeye aittir. İlk iki çekirdek geliştirmesi, o gövdenin alındığı galaksiyi takip eden ilerlemenin 3. ve 7. stagelerinde açılır. Son ödülün çekirdeği sefer tamamlandıktan sonra yeni seferde geliştirilebilir.

Yeni gövde ilk kez takıldığında mevcut en iyi güç/hız kalibrasyonunla başlar. Geri dönülen bir gövde kendi kaydını kullanır; başka gövdede yapılan yatırım onu ücretsiz yeniden yükseltmez. Yeni silah tarifleri atış ailesine göre farklı mineral kombinasyonları ister.

## İlk gemiyle son galaksiye kadar

- Temel silahlar **120 güç / 100 hız** kademesine uzatıldı. Eski 30/24 yatırımlar korunur; yeni kademeler son galaksiye kadar açılır. 50. galaksi civarında G69/H57 vardır; G120/H100 son galaksidedir.
- G50 / G80 / G110’da temel aileler ek araştırma özellikleri kazanır: daha hızlı/güçlü ve çift seken Pulse; ek delici Laser; genişleyen/çok hedefli plazma zinciri; geniş patlama/uzun mayın/sıcak Magma şoku; geniş/yavaşlatan/daha delici Microwave.
- Reaktör ve refit devam eder. Boss/asteroid dayanımı yeni araştırma eğrisine uyarlandı. Atış yönü üçte, görünür mermi boyutu ve canlı mermi sayısı sınırda kalır.
- Hız sekmesindeki **Toplu Kalibrasyon** yalnızca açılmış kademelere çıkarır; tek tek satın alma ile aynı toplam ücreti öder. Kaynak yetmezse hiçbir bedel veya kademe uygulanmaz.
- İlk gövdeyi değiştirmek zorunlu değil. Ekonomik projeksiyon eski gemi ve ödül filosunu ayrı ölçer: `BALANCE_08_TR.md`.

## Bölge farkları

| Bölge | Çalışan mekanik |
|---|---|
| Dev enkaz alanı | Hareketli metal kapılar; daralıp genişleyen geçit; açıklık dışına çarpınca hasar; ileride pusu |
| Pulsar | Önceden işaretlenen, sonra hasar veren yatay ışınım şeritleri |
| Canlı bulutsu | Dört canlıdan oluşan sürüler; yakınken hasar azaltan karşılıklı koruma; öncü düşünce formasyon/koruma dağılır |
| Maden karteli | Madenleri toplayan rakip ve refakatçi; çalınan yük düşman vurulunca aynı değerle geri alınır |
| Kayıp insan kolonisi | Kapsül kurtarma, konvoy koruma ve röle görevlerinin bölgeye özgü dizilimi |
| Yıldız fırtınası | Hızlı enkaz ve görev vurgusuna göre ışınım tehlikeleri |

Her galaksinin geliş mesajında bölgenin kuralı anlatılır. Başlangıçtaki enkaz kapıları üçüncü stageden itibaren açılır. Bölge aileleri kampanyada döner; 100 bütünüyle ayrı mekanik seti yoktur.

## On büyük hikâye bölümü

Her bölüm on galaksi sürer. Başlangıçta yeni amaç, beşinci galaksi sonunda keşif, onuncu galaksi sonunda sonuç ve Dünya geri bildirimi gelir. Giriş, ilk iki galaksi olayları ve bazı kritik stage mesajları sürer. Son bölümün sonucu resimli finale bağlanır.

1. Son Dünya’nın İzleri: Meridyen arıtması ve Varkon’un koridoru.
2. Karantina Filosu: Kolonileri silen eski savunma emri.
3. Yaşayan Bulutsu: Canlı göç rotasının keşfi.
4. Kayıp Koloninin Sesi: Nera’nın tahliyesi ve arşiv parçası.
5. Yıldız Fırtınası: Güvenilir geçitlerin yeniden işaretlenmesi.
6. Maden Savaşları: Tahliye yollarını pazarlayan kartelin açığa çıkışı.
7. Unutulmuş Arşiv: Yeni yurdun koordinat ve atmosfer doğrulaması.
8. Filonun Bedeli: Parça/yakıt paylaşımı ve Dünya’daki bekleyiş.
9. Son Geçitler: Arkadan gelen tahliye filosuna yol açma.
10. Yeni Bir Sabah: İç geçit, son mesaj ve yeni yurda varış.

Hangar → **Dünya / Sefer**: her galakside en fazla bir yardım kargosu; gerçek ferrit, kristal ve iridyum tüketir. Bir bölümde üç kargo, Meridyen’in arıtma sistemlerini ayakta tutan sonucu getirir. Az/hiç yardım gönderilmesi farklı bir sığınak/tahliye sonucu doğurur. Kurtarılan kapsül, korunan konvoy ve etkin röle sayıları da mesajlara yansır. Yan görevler başarısız olsa bile hikâye kilitlenmez. Sonuçlar `story_state` içinde kaydedilir.

Mevcut resimler yeni bölümler için bağlama göre tekrar kullanılır; bu tur yeni PNG veya müzik üretilmedi. Yazılı olaylar ve oynanış gerçek ilerlemeye bağlandı; sinematik bir RPG veya 1.000 el yapımı bölüm olduğu iddia edilmez.

## Kuşak ve kayıt

Gemi seçiminden sonra oyun durur ve **Asteroid Kuşağı / Ateş Kapalı** ekranı açılır. Kaçınma, çarpışma hasarı/ölüm, Nova ve saha tamiri kilidi açıklanır. Oyuncu Devam/Atla’ya basmadan uçuş başlamaz. Bu ekranda da elle kayıt mümkündür.

Kayıt şema5; 0.7 donanımı, madenleri, kredileri, görevler ve manuel kaydı korunur. Eski görevlerin türü değişen bölge tablosuna göre yeniden yorumlanmaz. Otomatik oturum/manuel sefer ayrımı ve Game Over kuralları aynı kalır.

## Deneme ve doğrulama

- **`denge-deneme.command`**: hilesiz ekonomi, bağımsız `user://galaxy_miner_balance08` kaydı. Gerçek ilk 15–30 dakika denemesi için.
- **`hileli-deneme.command`**: F2; hızlı galaksi, gemi, özel silah, hikâye ve kayıt denemesi. Özel silahı ana silah listesinin sonunda seç.
- Hikâyeyi hızlı görmek: F2 → Galaksi10 / Stage10 → Galaksi Sonu. Sonuç ve Dünya mesajı ardından gerçek gemi seçimi gelir. Galaksi5 / Stage10 keşif sahnesini gösterir.
- `tools/preview_revision08.gd`: beş sayfalık filo atlası, özel silahlar, kapı/sürü, hangar/Dünya ve bölüm/kuşak ekranlarını yerel `artifacts/godot-08-*` dosyalarına çeker. Telefon oranı: `-- --phone-preview`.
- 0.8: 138 yeni kontrol; toplam 498 Godot kontrolü ve dört ses-varlık testi. 18 ekonomik sefer projeksiyonu, 200 canlı atış denemesi. Rapor ve sınırlar `BALANCE_08_TR.md`.

Gerçek uzun oyuncu dengesi ve fiziksel iPhone performansı henüz doğrulanmadı. İlk 15–30 dakika ve tercih edilen silah düzeniyle alınan hasar/ganimet ölçümü sonraki ayarın temelidir.

## 0.8.1 — Son dalga temizliği

Rota süresi dolduğunda yeni asteroid/gemi/çevre tehlikesi üretimi kesilir. Mevcut tehditler vurulup yok edilene veya oyun alanını terk edene kadar uçuş devam eder. Asteroid parçaları da buna dahildir. Son düşman atışları ve enkaz kapıları temizlenmeden durak veya boss başlamaz. Boss yenildiğinde kalan korumalar ve atışlar da biter; sonra kaçış/zafer ve stage sonucu açılır.

Ateşsiz kuşakta son kayaların çıkması beklenir. Kendi atışların, madenler ve dost görev nesneleri geçişi kilitlemez. Ekranda ‘Son dalga temizleniyor’ görünür. Temizlik sırasında hâlâ hasar/ölüm mümkündür; kayıt bekleyen boss sonucunu saklar. Hile panelinin açık hızlı geçiş eylemi bu beklemeyi test amacıyla atlar.

23 yeni geçiş kontrolü; önceki 498 kontrol de geçti (toplam521). Önceki nominal süre hesabı temizlik beklemelerini içermiyordu; yeni davranış gerçek sefer süresini uzatabilir.
