> **Güncel uygulama: Godot 0.6.** Resimli giriş, özgün synthwave müzik, Pulse/Laser/Plasma/Magma/Microwave/Prizma, 30 güç + 24 hız kademesi, kobalt, mineral karşılığı tamir, geçici silah arızası, özel asteroidler ve ateşsiz kuşak eklendi. Güncel kurallar [0.6 sürüm notunda](./godot/REVISION_06_TR.md). Aşağıdaki metin önceki tasarım kararlarını da içerir; seviye ve tamir kurallarında 0.6 rehberi geçerlidir.

# Galaxy Miner — Oyun Tasarım Taslağı

Sürüm: 0.2 · Tarih: 31 Ekim 2026

Durum: Ana geliştirme Godot 4.7.2 projesinde. Yerel 0.5'te 100 galaksi × 10 stage, stage başına üç bakım durağı, tekrarlanan bosslar, gövde ödülleri, magnet/refit ve Prizma ilk sürümü var. Kurallarla üretilen içerik ve denge ayrıntıları [kampanya rehberinde](./godot/CAMPAIGN_TR.md). Aşağıdaki henüz uygulanmamış özellikler tasarım hedefidir; bütün oyun içeriklerinin tamamlandığı anlamına gelmez. Tarayıcı prototipi karşılaştırma için korunuyor.

## 1. Oyunun özü

**İnsanlığın son kaynak keşif gemilerinden birini yönet; tehlikeli uzay bölgelerinde savaş, asteroidlerden maden topla, gemini geliştir ve insanlığın yeni yuvasına giden yolu aç.**

Telefon yatay tutulur. Oyun, soldan sağa ilerleyen, iki boyutlu bir uzay aksiyonudur. Oyuncu ekran içinde yukarı, aşağı, ileri ve geri manevra yapabilir; çevre ve tehlikeler karşı yönden akar. Strateji; maden kullanımı, rota, silah ve gemi donanımı seçimlerinden doğar.

Hedef duygu: Küçük ve kırılgan bir keşif gemisinden, oyuncunun kendi tercihlerinin görünür olduğu güçlü bir savaş ve madencilik gemisine dönüşmek. Güçlenmek belirgin biçimde hissedilir; iyi manevra yapmanın değeri oyun boyunca korunur.

### Tasarımın dört dayanağı

1. **Akıcı kontrol:** Telefonda rahat hareket, anlaşılır tehlikeler ve duyarlı manevralar.
2. **Hissedilen gelişim:** Silahların sesi, şekli, ateş düzeni ve etkisi geliştikçe değişir.
3. **Anlamlı kaynak kararları:** Tamir, savunma ve saldırı aynı sınırlı kaynaklardan pay alır.
4. **Keşif ve umut:** Yeni bölgeler, gemiler ve hikâye adımları macerayı ileri taşır.

## 2. Referansın kullanımı

Kullanıcının referansı: [PROJECT-X (AMIGA - FULL GAME)](https://www.youtube.com/watch?v=9HbLp8HoEEk).

Videonun yaklaşık 05:40, 16:56 ve 45:08 noktalarındaki görsel oynanış örnekleri incelendi. Yatay ilerleyiş, ekran içinde serbest manevra, farklı çevreler, belirgin mermiler ve patlamalar referans alınabilir. Bu inceleme videonun tamamını izleme veya seslerini dinleme anlamına gelmez.

Galaxy Miner'ın kendi kimliği madencilik, bakım durakları ve insanlık için keşif yapma fikri etrafında kurulacak. Gemi çizimleri, müzik, efektler, arayüz ve bölüm düzenleri özgün hazırlanacak.

## 3. Hikâye ve kazanma hedefi

Yıl **17.813**. Büyük savaşların, kaynak tükenmesinin ve zehirli atmosferin ardından Dünya yaşanamaz durumdadır. İnsanlığın yüzde 97'si yok olmuştur. Hayatta kalanlar son üretim tesislerini birleştirerek **Galaxy Miner Projesi**ni başlatır.

İlk bakışta maden aramak için yola çıkan bu gemilerin gerçek görevi daha büyüktür: İnsanlığın kalan nüfusunu taşıyabilecek bir göç filosuna kaynak, güvenli geçiş rotası ve yaşanabilir bir dünya bulmak.

Oyuncu, bir keşif gemisi ve ona eşlik eden gemi yapay zekâsıyla göreve çıkar. Uzun mesafeler, eski sıçrama kapıları üzerinden aşılır. Böylece galaksiler arası yolculuk hikâyede tutarlı bir temele oturur.

İlk bölgelerde asteroidler, enkazlar ve bozulmuş madencilik makineleri görülür. Sonraki bölgelerde korsanlar, otonom savunma filoları ve uzayda yaşayan canlılarla karşılaşılır. Canlıların tamamı düşman olmak zorunda değildir; bazı bölgelerde tehditten kaçınmak da mümkündür.

**Final yalnızca son düşmanı yenmekten ibaret olmaz:** Oyuncu uygun gezegeni doğrular, son geçiş kapısını güvene alır ve kolonizasyon filosunun varışını sağlar. Son sahnede kurulan ilk yerleşimi görürüz. Ana hikâye böylece kesin bir zafere ulaşır. Daha sonra isteğe bağlı keşif ve yüksek skor modu açılır.

## 4. Ana oyun döngüsü

**Hangar → gemi ve donanım seçimi → rota seçimi → uçuş ve çatışma → maden toplama → güvenli durak → tamir/geliştirme → yeni görev.**

Bir stage için başlangıç hedefi bakım seçimleriyle yaklaşık 3–5 dakikadır. Bu süre bir tasarım hipotezidir; telefon üzerindeki denemelerle ayarlanır. Uzun hikâye çok sayıda kısa, kaydedilebilir görevden oluşur.

Bir görev içindeki ritim:

- Kısa giriş ve hafif tehlikeler.
- Asteroidler, maden fırsatları ve manevra sınavı.
- Kısa bir yoğun çatışma veya özel olay.
- Nefes aldıran daha sakin bir geçiş.
- Göreve bağlı olarak büyük asteroid, mini boss veya çıkış savunması.
- Kaynakların bankalandığı güvenli bölge.

Her stage üç bakım döngüsünün ardından boss ile biter. Madencilik, enkaz kurtarma, geçit açma ve kısa savunma olayları uçuş ayaklarında çeşitlilik sağlar. Zamanlı refakat gibi ek türler ancak temel uçuş eğlenceli olduktan sonra değerlendirilir.

## 5. Mobil kontrol ve arayüz

- Varsayılan kullanım yatay ekran ve otomatik ateştir. Oyuncu hareket ve konumlanmaya odaklanır.
- Sol tarafta parmak sürükleme ile göreli hareket denenir: Gemi doğrudan parmağın altına atlamaz, parmağın hareketini izler. Böylece gemi görünür kalır.
- Alternatif olarak sanal joystick seçeneği sunulabilir. İki yöntem gerçek telefonda karşılaştırılır.
- Sağ tarafta Nova ve hazır tamir kiti düğmeleri bulunur. Duraklatma üst köşededir.
- Silah satın alma ve kapsamlı donanım değişikliği güvenli duraklarda yapılır. Çatışma sırasında alışveriş menüsü açılmaz.
- Sağ ve sol el yerleşimi, hareket hassasiyeti ve düğme boyutu ayarlanabilir.
- Can, kalkan, Nova sayısı ve madenler okunur; oyun alanını kaplayan uzun göstergelerden kaçınılır.
- Farklı telefon oranları için görüş mesafesi ve tehlike haber verme süresi korunur. Çentik ve dokunma alanları hesaba katılır.
- Gelen telefon araması veya uygulamanın arka plana geçmesi oyunu duraklatır ve devam durumunu korur.

Çarpışma alanı geminin görselinden biraz daha küçük ve bütün gemilerde adil olmalıdır. Hasar sonrası kısa dokunulmazlık, tek çarpışmanın arka arkaya onlarca hasar yazmasını önler.

## 6. Başlangıç gemileri

Adlar geçicidir. Üç başlangıç gemisi ilk günden seçilebilir.

| Gemi | Hareket | Savunma | Ana silah | Özel rol |
|---|---|---|---|---|
| **Kestrel — İzci** | Yüksek | Düşük kalkan, orta gövde | Seviye I ile başlar, önerilen tavan IV | Kolay manevra, daha geniş maden toplama alanı |
| **Aegis — Muhafız** | Düşük | Yüksek kalkan ve güçlü gövde | Seviye I ile başlar, önerilen tavan V | Hataları affeden, dayanıklı keşif |
| **Ravager — Taarruz** | Orta | Düşük kalkan ve gövde | Seviye II ile başlar, önerilen tavan VI | En yüksek saldırı potansiyeli, sınırlı savunma payı |

Bu tavanlar ilk denge önerisidir. İzci'nin düşük tavanı finali gereksiz zorlaştırırsa bütün gemilerin ortak bir silah tavanına ulaşması ve farkların yan modül/reaktör kapasitesi üzerinden kurulması tercih edilir. Hiçbir başlangıç gemisi hikâyeyi bitirmek için çıkmaza dönüşmemelidir.

Yavaş gemi de temel saldırılardan kaçabilecek kadar duyarlı olmalıdır. Zorluk, belirli bir gemiye mecbur bırakacak biçimde tasarlanmaz.

**Reaktör kapasitesi:** Ana silah, yan silah, füze ve savunma modülleri enerji bütçesini paylaşır. Bütün özellikleri aynı anda sınırsız yükseltmek mümkün olmaz. Oyuncu ağır silah için savunmadan, dayanıklılık için yardımcı ateş gücünden feragat edebilir. Sürekli ateşin kesilmesine yol açan bir ısınma sistemi ilk sürümde gerekli değildir.

Görsellerde her sınıfın farklı silueti, motor izi, gövde malzemesi ve gelişimle açılan parçaları olur. Sadece renk değiştiren gemiler yeterli sayılmaz.

## 7. Ana silah aileleri

Her silahın üstün olduğu durum ve zayıf kaldığı durum vardır. Bir silah her karşılaşmada en iyi seçenek olmamalıdır.

| Silah | Temel davranış | Geliştikçe | Doğal sınırlama |
|---|---|---|---|
| **Pulse** | Hızlı, ayrı enerji mermileri | Mermi sayısı, atış açısı, sınırlı alan hasarı | Tek hedefte en yüksek hasarı vermez |
| **Laser** | Aralıklı ateşlenen uzun, delici ışın darbeleri | Hasar, ışın uzunluğu ve kalınlığı; üst seviyede en fazla üç ışın | Dar hedefleme, hizalanma ve atış zamanlaması ihtiyacı |
| **Magma** | Kısa menzilli, ağır erimiş madde atımı | Daha yoğun akış ve ön/yan çıkışlar | Hedefe yaklaşmak gerekir |
| **Microwave** | Öne açılan geniş konik alan | Koni genişliği, menzil ve alanda kalan hedefe hasar | Uzak ve tek hedefte daha zayıf |
| **Plasma** | Yavaş, parlak enerji küreleri | Daha büyük küre, sıçrama/patlama yarıçapı ve artık enerji alanı | Hızlı hedeflere isabet ettirmek daha zordur |

Magma ile Plasma birbirine benzememeli: Magma yakın mesafede sürekli eritme; Plasma uzaktan gönderilen ağır enerji küresi olarak ayrılır. Microwave'ın gelişimi oyuncuya koni, titreşim ve hedefteki etki üzerinden anlatılır; görünmeyen fizik terimleri arayüzün merkezine konmaz.

Her seviye yalnızca yüzde hasar eklemez. Örnek Pulse çizgisi: tek atış → çift atış → üçlü yelpaze → daha geniş yelpaze → güçlü merkez atışı. Sonraki seviyeler gemi kapasitesine göre açılır. Kesin dizilim ve değerler prototipte denenir.

Mermilerin büyümesi görsel bir tavana sahiptir. Oyuncunun güçlü silahları düşman mermilerini, kaynakları veya kendi gemisini görünmez hâle getirmez.

### Silah değiştirme ve yatırım kaybı

Kullanıcının istediği temel kural korunur: **Yeni silah ailesi Seviye I olarak takılır ve yeniden geliştirilir.**

Önerilen yumuşatma: Güvenli durakta eski silaha oyuncunun harcadığı madenlerin yaklaşık yüzde 50'si söküm yoluyla geri alınır. Bu oran denenecek bir başlangıç değeridir. Ücretsiz başlangıç seviyeleri geri dönüşüm kazancı üretmez.

Kalıcı olarak açılan silah şemaları kaybolmaz. Ancak eski silahın aktif geliştirme seviyesi, söküldükten sonra korunmaz. Değiştirme ekranı kaybedilecek seviyeyi ve geri alınacak kaynakları açıkça gösterir.

## 8. Yardımcı silahlar

- **Yan modül yuvası:** Side Pulse, Side Laser veya Side Plasma'dan biri takılır. Hepsinin aynı anda açık olması yerine seçim yapılır.
- **Füze yuvası:** Homing Missile takılır; hedef bulma, füze sayısı ve patlama etkisi geliştirilir.
- Üst düzey gemiler daha esnek yuvalar açabilir; bütün gemilere aynı özellikleri eklemek zorunlu değildir.
- Yan ve arka saldırılar önceden haber verilir. Yan silahı olmayan oyuncu da manevrayla hayatta kalabilir.

Yardımcı silahlar otomatik çalışır. Telefon ekranına her silah için ayrı ateş düğmesi eklenmez.

## 9. Madencilik ve kaynak ekonomisi

Başlangıçta dört temel maden ve bir çok nadir malzeme yeterlidir:

| Kaynak | Başlıca kullanım |
|---|---|
| **Ferrit** | Gövde tamiri, zırh, Pulse ve füze parçaları |
| **Kristal** | Kalkan ve enerji silahlarının ortak geliştirme bileşeni |
| **İridyum** | Laser/Microwave donanımı, reaktör ve füze yönlendirme |
| **Kor taşı** | Magma ve Plasma geliştirmeleri |
| **Nova çekirdeği parçaları** | Çok nadir Nova bombası üretimi |

Silahlar ortak kaynaklar ile uzmanlaşma kaynağını birlikte kullanır. Tamamen ayrı beş ekonomi oluşturulmaz. Böylece her maden değerlidir ve kötü bir rastgele dağılım oyuncuyu istemediği silaha zorlamaz.

Asteroidin damar rengi ve simgesi, çıkabilecek maden hakkında ipucu verir. Sadece renge dayanan bir sistem kurulmaz. Ferrit iri metal kümeleri, Kristal sivri kristal grupları, İridyum kesimli altıgen parçalar olarak görünür. Toplanabilir kaynakların ince bir toplama halkası ve kısa malzeme etiketi vardır. Düşman atışları küçük, sıcak kırmızı ve yönlü izli görünür. Büyük asteroidler aşamalı parçalanır; parçalar okunabilir yönlerde dağılır. Kaynaklar kısa süreliğine sahada kalır ve gemi yaklaşınca sınırlı mesafeden çekilir.

**Temel risk/ödül kararı:** Kolay çıkış hattında kalmak güvenlidir; değerli maden damarı çoğunlukla biraz daha tehlikeli bir konumdadır. Oyuncu kısa süre içinde almaya değip değmediğini tartar.

Asgari tamir ve temel gelişim için gerekli kaynaklar kontrollü verilir. Fazladan kazanç ve nadir eşyalar değişken olabilir. Gerektiğinde düşük verimli kaynak dönüşümü, belirli bir maden eksikliğinin oyunu kilitlemesini önler.

### Örnek karar

Bir güvenli durağa hasarlı gövdeyle ve yeni bir geliştirmeye yetecek kaynakla gelirsin. Daha güçlü silah sonraki görevde daha çok maden toplamanı sağlayabilir; tamir ise hata payını artırır. Oyunun hafif stratejisi böyle küçük ve anlaşılır tercihlerden oluşur.

## 10. Kalkan, zırh, tamir ve Nova

- **Gövde:** Esas can değeridir; sıfır olduğunda gemi yok olur.
- **Kalkan:** Hasarı önce karşılar. Bir süre hasar alınmadığında sınırlı hızla dolar.
- **Zırh:** Gövdeye ulaşan hasarı azaltır. Tam dokunulmazlık oluşturmayacak bir üst sınırı vardır.
- **Tamir:** Güvenli durakta maden harcayarak yapılır. Uçuşta yalnızca önceden hazırlanmış, sınırlı sayıdaki tamir kiti kullanılabilir.
- **Nova:** Ekrandaki sıradan düşmanları, tehlikeli asteroidleri ve düşman mermilerini temizler; büyük boss'a ağır ama öldürmeyi garanti etmeyen hasar verir. Kaynaklar ve görev için korunacak dost hedefler silinmez.

Nova için öneri: Çok nadir bulunan üç çekirdek parçası bir bomba üretir; aynı anda en fazla iki bomba taşınır. Sayılar oynanışla ayarlanır. Normal bir görevi bitirmek Nova bulmaya bağlı olmamalıdır.

## 11. Güvenli duraklar ve keşif rotaları

Her birkaç görevde bir terk edilmiş istasyon, filo bakım gemisi veya sakin bir enkaz alanı bulunur. Burada çatışma durur; oyuncu rahatça:

- Gemiyi tamir eder.
- Silah geliştirir veya değiştirir.
- Yan modül ve füze donanımını düzenler.
- Kaynak dönüştürür.
- Sonraki rotanın tehlikelerini ve tahmini kaynaklarını görür.
- Kısa hikâye kayıtlarını dinler veya okur.
- Kaydederek oyundan çıkar.

İki rota arasında seçim yeterli bir başlangıçtır: örneğin güvenli ama az getirili koridor ile yoğun asteroidli ve zengin koridor. Açık dünya haritası ilk kapsamın parçası değildir.

Hikâye boyunca gemi değişimi yalnızca uygun hangarlarda yapılır. Gemiye özel geliştirmeler açıkça ayrılır; yeni gövdeye geçince kaynak ve donanımın ne olacağı menüde gösterilir. Bu aktarım ekonomisi, ilk üç gemi test edilmeden ayrıntılı sayılara bağlanmaz.

## 12. Bölümler ve zorluk eğrisi

Kampanya **100 galaksi × 10 stage** olarak düzenlenir. Her stage'de üç bakım durağı vardır. Aynı boss dokuz kez kaçar; onuncuda yok olur ve yeni gemi açılır. Galaksi geçişinde mevcut/yeni gemi seçilir. Aşağıdaki sekiz tema gelecekte 100 galaksiye dağıtılabilecek içerik aileleri olarak korunur; tamamı uygulanmış değildir:

1. **Dünya'nın Mezarlığı:** Enkaz, küçük asteroidler, kontrol ve kaynak öğrenimi.
2. **Demir Kuşağı:** Büyük maden damarları ve endüstriyel tehlikeler.
3. **Sessiz Filo:** Terk edilmiş gemiler ve bozulmuş savunma dronları.
4. **İyon Fırtınası:** Önceden işaretlenen enerji akımları ve kalkan kararları.
5. **Kor Denizi:** Sıcak enkaz ve Magma malzemeleri.
6. **Canlı Bulutsu:** Organik engeller ve hareket biçimi farklı canlılar.
7. **Muhafız Kapısı:** Düzenli düşman filoları ve çok aşamalı çatışmalar.
8. **Yeni Şafak:** Gezegen doğrulama, son geçit ve göç filosunun gelişi.

Her galaksi sonunda yeni bir gövde açılır. Kalite artışı ve rol farkları birlikte kullanılır; ilk gemiler de reaktör/gövde refitiyle ilerletilebilir. Galaksi gövdelerinde Prizma gibi yeni silah seçenekleri açılır.

**Zorluk artışı:** Önce tekil tehlike öğrenilir, sonra bilinen tehlikeler birleştirilir. Can ve hasar artışının yanında hareket düzenleri, konumlanma, rota baskısı ve yeni düşman davranışları kullanılır. Aynı anda her değeri yükselterek ani duvar oluşturulmaz.

Tehlikeler için çıkış yolu bulunur. Hızlı bir saldırı sağdan girecekse görsel/sesli uyarı verir. Büyük boss saldırıları belirgin hazırlık hareketleriyle okunur. Oyuncu neden hasar aldığını anlayabilmelidir.

100 × 10 yapısı uzun ve kaydedilebilir bir sefer hedefler. 0.5 kurallarındaki uçuş ayakları toplam 43,8 saattir; boss ve bakım süreleri buna eklenir. Bu değerler oyun testleriyle değişebilir. 100. galaksinin 10. stage'inde hikâye bitişi vardır. Sonsuz keşif ayrıca değerlendirilecek bir hedeftir.

## 13. Kayıt, canlar ve başarısızlık

Hikâye modu ile rekor modu ayrı kurallara sahiptir.

**Hikâye:** Otomatik kayıt temel özelliktir. Kalıcı açılımlar, bankalanan kaynaklar ve tamamlanan görevler korunur. Güvenli durağa ulaşıldığında seferin durumu kaydedilir. Uygulama arka plana geçince mevcut uçuş askıya alınır; dönüşte kısa geri sayımla devam edilir.

Gemi kaybedildiğinde, mevcut seferdeki sınırlı yedek canlardan biri kullanılarak ilgili kontrol noktasından tekrar denenir. İlk öneri sefer başına üç candır. Bütün canlar tükenirse son güvenli durağa dönülür. Başarısız denemenin bankalanmamış kaynaklarının bir kısmı kaybedilebilir; önceki galaksiler, açılmış gemiler ve bütün hikâye silinmez. Kesin kayıp oranı denge testine bırakılır.

Ölüm sonrası silahları tamamen ilk seviyeye indirmek, yeniden denemeyi giderek imkânsızlaştırabilir. İlk yaklaşımda kazanılmış silah seviyeleri korunur; kayıp can ve elde taşınan kaynak üzerinden hissedilir. Kullanıcının istediği silah değişiminde yeniden geliştirme kuralı bundan ayrıdır.

Kaydetme, aynı madenleri tekrar tekrar almayı sağlayan çoğaltma hatalarına yol açmamalıdır. Görev durumu, envanter ve kaynak harcamaları birlikte korunur. Yerel kaydın yedeği tutulur. Bulut kayıt sonraki bir kapsam kararıdır.

## 14. Aynı telefonda iki kişilik rekabet

Bu mod eş zamanlı bölünmüş ekran yerine **sırayla oynanan yerel rekabet** olur.

- Her oyuncu kendi gemisini seçer ve kendi kaynak/geliştirme durumuna sahiptir.
- Oyuncu 1 bir can kaybettiğinde telefon Oyuncu 2'ye geçer; sonra sırayla devam edilir.
- İki oyuncu aynı başlangıç koşulları ve aynı olay/maden dizisiyle karşılaşır. Gemi tercihleri farklı olabilir.
- Oyuncuların ilerleyişleri ayrı tutulur. Birinin ilerlediği noktadan diğeri devam etmez.
- Önerilen maç başına can sayısı üçtür. Canı biten oyuncu elenir; diğeri kendi canları bitene veya finali tamamlayana kadar devam eder.
- Sıralama: En uzak görev → o görevdeki ilerleme → eşitse puan.
- Maç araya giren telefon aramalarına karşı yerel kaydedilebilir.

Bu mod temel oyun dengelendikten sonra eklenir. Çevrim içi çok oyunculu sistem ilk proje kapsamına girmez.

## 15. Görsel ve ses kimliği

Görsel öneri: **Detaylı iki boyutlu gemiler, derinlik hissi veren çok katmanlı uzay arka planları ve kontrollü neon efektler.** Tam üç boyutlu sahneler ilk sürüm için gerekli değildir. Referansın arcade okunurluğu modern ışık, iz ve patlama efektleriyle desteklenir.

Gemi geliştirmeleri dışarıdan da görülebilir: ek namlular, yan podlar, daha belirgin reaktör ve kalkan katmanı. Her madenin, dost mermisinin ve düşman mermisinin şekli ayırt edilir.

### Müzik

- Ana menü: Umut ve kayıp hissi taşıyan özgün cyberpunk/synthwave tema.
- Hangar: Aynı müzikal kimliğin daha sakin düzenlemesi.
- Her galaksi: Kendine ait melodi, ritim ve tınılar.
- Boss: Galaksinin temasına bağlanan daha yoğun varyasyon.
- Final: Ana temanın tamamlanmış ve daha umutlu düzenlemesi.

Hareket arttıkça vurmalı veya bas katmanlarının eklenmesi düşünülebilir. Her ekran için tamamen ilişkisiz bir şarkı yerine ortak bir müzikal kimlik kurulur.

### Efektler

Pulse kısa ve tok; Laser her uzun ışın atışında tizden pese kayan ayrı bir “ciuv” sesiyle; Magma ağır ve çatırdayan; Microwave dalgalı ve elektrikli; Plasma dolgun ve patlayıcı duyulur. Kalkan darbesi gövde hasarından, gövde hasarı asteroid kırılmasından ayrılır. Maden toplama, geliştirme ve gemi açma sesleri ödül hissini taşır.

Yoğun ateşte ses sayısı ve düzeyi yönetilir; düşman uyarıları arada kaybolmaz. Müzik, efekt ve titreşim ayrı ayarlanır. Ekran sarsıntısı ve parlak patlama yoğunluğu azaltılabilir. Hedef sadece yüksek ses veya parlaklık değil, her olayın anlaşılır ve tatmin edici olmasıdır.

## 16. İlk oynanabilir sürüm

İlk hedef bütün kampanyayı üretmek değildir. Önce kısa ama başından sonuna oynanabilen bir örnek, şu soruyu cevaplamalıdır: **Manevra yapmak, asteroid kırmak ve bir sonraki geliştirmeyi kazanmak tekrar oynamak istetiyor mu?**

İlk prototip kapsamı:

- Bir başlangıç gemisi.
- Yatay mobil kontrol ve otomatik ateş.
- Bir görsel bölge içinde 2–3 kısa görev.
- Farklı dayanıklılık ve hareketi olan üç asteroid türü.
- Pulse ve Laser; ikisinde üç geliştirme seviyesi. Böylece silah farkı ve değişim kuralı da denenir.
- Ferrit, Kristal ve İridyum.
- Basit kalkan, gövde, madenle tamir ve bir güvenli durak.
- Bir büyük asteroid karşılaşması veya mini boss.
- Bir Nova kullanımı. Normal düşüş nadir kalsa da testte bulunması sağlanır.
- Bir kaydet/devam et akışı ve ölümden sonra yeniden deneme.
- Başlangıç düzeyinde müzik ve ayırt edilebilir temel efektler.
- Görev sonu kaynak ve gelişim özeti.

İlk prototipe uzun kampanya, bütün gemiler, çevrim içi sistem, ayrıntılı üretim ağacı veya çok sayıda benzer maden eklenmez. Yerel iki oyunculu mod sonraki aşamadadır.

### Prototipi değerlendirme ölçütleri

- Telefonu ilk kez alan biri kısa yönlendirmeyle hareketi ve Nova'yı anlayabiliyor mu?
- Gemi parmağın arkasında kaybolmadan ve kontrol gecikmesi hissi vermeden hareket ediyor mu?
- Bir silah geliştirmesi hemen görülebiliyor ve hissedilebiliyor mu?
- Pulse ile Laser farklı konumlanma tercihleri yaratıyor mu?
- Tamir ile saldırı geliştirmesi arasında gerçek bir karar oluşuyor mu?
- Hasar nedenleri ve kaçış yolları okunabiliyor mu?
- Her gemi için korunacak temel hareket hızıyla kaçınılmaz durumlar önlenebiliyor mu?
- Arka plana alma, devam etme ve kontrol noktasından dönme kaynak çoğaltmadan çalışıyor mu?
- Seçilecek hedef telefonlarda yoğun örneğin akıcı çalışması mümkün mü? İlk performans hedefi 60 FPS; cihaz sınıfı belirlenmeden garanti verilmez.

## 17. Üretim sırası

1. **Oynanış prototipi:** Kontrol, ateş, asteroid, maden ve temel geliştirme döngüsü.
2. **Tamamlanmış örnek bölüm:** Üç başlangıç gemisi, özgün sanat/ses dili, tüm ana silahların davranışları ve tek bir galaksinin baştan sona deneyimi.
3. **Kampanya üretimi:** Yeni bölgeler, düşmanlar, gemiler, hikâye ve final. İlk galaksiden edinilen test verileriyle kapsam ve uzunluk tekrar hesaplanır.
4. **Yerel rekabet ve ek içerik:** Sırayla iki oyunculu mod, isteğe bağlı keşif, yüksek skor ve dengeleme.
5. **Mobil yayın hazırlığı:** Hedef telefonlarda performans, arayüz, kayıt güvenilirliği, ses dengesi ve mağaza sürümleri.

Bu sıra bütçe ve iş takvimi değildir. Gerçekçi üretim süresi; görsel kalite, içerik miktarı, ekip kapasitesi ve prototip sonuçları görüldükten sonra çıkarılır.

## 18. Teknik başlangıç önerisi

Bu ölçek ve iki boyutlu oynanış için ilk aday **Godot ve GDScript**. Godot'un özel 2D iş akışı, sahne sistemi ve mobil dışa aktarma desteği bu tasarıma uygun bir başlangıç sunuyor. Bu bir tasarım önerisidir; henüz motor kurulumu yapılmadı veya proje motoru kesinleştirilmedi.

İlk geliştirme bilgisayarda hızlı deneme ve erken telefon testlerini birlikte içermelidir. Android ve iPhone hedeflenebilir; ilk test cihazı henüz seçilmedi. iOS dışa aktarma için macOS ve Xcode gerekir.

Yeni silah, gemi ve görevler ortak kurallardan türetilebilecek biçimde tanımlanır. Özgün görseller ve sesler oynanış oturduktan sonra aşamalı olarak yerleştirilir. Yoğun efekt ve mermi sayısı gerçek telefonlarda erken denenir.

Resmî teknik kaynaklar:

- [Godot özellikleri ve 2D iş akışı](https://godotengine.org/features/)
- [Android dışa aktarma](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)
- [iOS dışa aktarma](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html)

## 19. Henüz kesinleştirilmeyen tercihler

Bunlar ilk taslağı oluşturmayı engellemez; üretimde ilgili aşama geldiğinde seçilir:

- İlk testin Android telefonda mı, iPhone'da mı yapılacağı.
- Detaylı çizim ile piksel sanat arasında tercih; bu taslak detaylı 2D çizimi önerir.
- Üç geminin gerçek hız, kalkan, hasar, enerji ve seviye tavanları.
- Tamir maliyetleri, kaynak geri dönüşümü ve can kaybı dengesi.
- Tam kampanyanın içerik miktarı ve testlerle ölçülen süresi.
- Oyunun dağıtım ve gelir modeli. Oynanış ekonomisi gerçek para satın alımı varsayımına dayanmıyor.

İlk üretim açısından en önemli sonuç: Galaxy Miner'ın çekirdeği, **iyi hissettiren yatay uçuş ile madencilikten doğan gemi geliştirme kararlarının birleşimi** olmalıdır. Diğer içerikler bu çekirdek eğlenceli bulunduğunda büyütülür.
