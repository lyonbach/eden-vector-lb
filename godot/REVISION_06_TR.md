# Galaxy Miner 0.6 — Yeni Ufuk

1 Kasım 2026. İlk hedef iPhone; bu kilometre taşı Mac üzerinde Godot ile oynanabilir.

## Hikâye ve atmosfer

Yeni sefer, yıl 17.813’te geçen üç resimli bölümle açılır: Dünya’nın kaybı (%97 nüfus), son kaynaklarla Galaxy Miner filosu ve yeni yurt arayışı. Devam/atla seçenekleri vardır. Menüden hikâye yeniden izlenebilir; aktif kayıt değiştirilmez. Galaksi kuşağından sonra Dünya mesajı, keşif raporu veya bölge uyarısı resim ve kısa metinle gösterilir.

Özgün stereo skor: 128 BPM menü teması, 112 BPM hangar, 134–144 BPM altı uçuş düzenlemesi, 152 BPM boss ve 148 BPM kuşak. Ortak ana motif farklı armoni, bas, arpej, davul ve stereo gecikmeyle yeniden düzenlenir. Uçuş teması galaksi/stage/rota konumuyla değişir. Toplam on parça, yaklaşık 25–34 saniyelik döngülerdir; 100 ayrı galaksi albümü değildir. `tools/build_music.py` dış kayıt veya paket kullanmadan yeniden üretir.

Katmanlı yıldız akışı, hareket eden gezegen, galaksiye bağlı altı kozmik çevre düzeni ve kademeli ton değişimleri ilerleme hissini güçlendirir. Hareket ivmelenir; bırakınca kısa sürede frenler. Yakındaki mineraller gemi çevresine hafif renk ışığı verir.

## Silahlar ve hangar

- Pulse, Laser, Plasma, Magma, Microwave; ödül gövdelerinde Laser + Plasma birleşimi Prizma.
- Her ana silah için **30 güç**, **24 atış hızı** kademesi. Güç ve tempo ayrı satın alınır. Yeni çoklu atış G11/G23’te açılır; toplam güç artışı denetlenir.
- Yükseltmeler tamamlanan stage ile açılır. Güç için sonraki kademe `(mevcut - 1) × 4`, hız için `(mevcut - 1) × 5` stage ister.
- Silah başına farklı Ferrit/Kristal/İridyum/Kobalt tarifleri. Onuncu ve sonraki geliştirmelerde kobalt daha yaygın gereksinimdir. Microwave ve Prizma daha erken kobalt ister.
- Silah değişiminde satın alınan güç/hız korunur; maden iadesi üretilmez. Prizma yatırımı ilgili gövde kimliğine aittir. Diğer gövdeye geçip geri dönünce eski yatırım geri gelir.
- Side Pulse, Side Laser, Side Plasma ayrı yuvada üçer kademe; aile değişiminde seviyeleri korunur. Güdümlü füze destek sekmesinde üç kademedir, kaybolmaz.
- Hangar: **Silahlar / Atış Hızı / Destek / Bakım / Refit**. Renkli silah ikonları, mineral miktarları ve maliyetler görünür.

Plasma ağır küreler; Magma yavaş eriyik ve %20 çevre hasarı; Microwave genişleyen, sınırlı delici dalga cephesi kullanır. Prizma gerçek iki mermi türünü birlikte üretir. Bu ailelerin ana davranışları uygulanmıştır; ileride daha fazla alt varyant geliştirilebilir.

## Tamir ve kaybetme riski

Ücretsiz durak dolumu, boss sonrası gövde/kalkan iyileşmesi ve bedava kit kaldırıldı. Başlangıç kalkanı öncekinin %45’i; kalkan yükseltmesi +8 kapasite. Son darbeden sekiz saniye sonra saniyede 1,1 kalkan yalnızca kapasitenin %35’ine kadar döner. Tam dolum kristal tüketir.

Uçuş tamiri **kit + ferrit + kristal** ister, 12 saniye soğuma süresi vardır. En fazla 30 veya azami gövdenin %25’i kadar iyileştirir. Kit satın almak kullanımdaki maden ücretini kaldırmaz. Tam hangar onarımı eksik gövdeye göre ferrit, arızalar için ek ferrit/kristal harcar.

Kalkanı geçen toplam hasar azami gövdenin %40’ına ulaşınca bir silah arızası oluşur. En çok üç arıza: her biri ana silah hasarını temel düzeyin %8’i kadar düşürür, atış aralığını %6 artırır. Satın alınan kademeler silinmez; hangar onarımı arızayı giderir. Silah değiştirmek arızayı atlatmaz. Ölümde son güvenli kontrol noktası kullanılır; kalıcı silah sıfırlama veya can sayacı eklenmedi.

## Çevre, tehlikeler ve kampanya

Sekiz ayrıntılı kod üretimi asteroid görünümü: karbon, metal, buz, sivri parça ve görev arşivlerinden esinlenen dört siluet. Nadir Bennu/Ryugu/Eros/Itokawa/Šteins karşılaşmaları farklı bonus mineraller verir. [Araştırma ve kurgu ayrımı](./ASTEROIDS_TR.md).

İkinci stage’den itibaren 1,1 sn çizgiyle haber verilen hızlı enkazlar; dördüncü stage veya sonraki galaksilerde manta ve takipçi sülük türleri açılır. Hasar, sıklık ve takviyeler kademelidir. Asteroid, mermi, füze, mineral, patlama ve parçacık sayıları sınırlıdır. Durakta uzakta kalan mineraller artık otomatik toplanmaz; manevra ve magnet önemlidir.

Her galakside 10 stage, stage başına üç durak, aynı boss’un dokuz kaçışı ve son karşılaşmada yok olması korunur. Boss canı toplam ilerlemeyle artar; galaksi sınırında düşmez. Galaksi ödül gemisi seçildikten sonra 32–44 saniyelik **ateşsiz asteroid kuşağı** gelir. Ana/yan silah, füze, Nova ve uçuş tamiri kapalıdır. Çıkışta mesaj ve ücretli bakım hangarı açılır. Son galaksi sonrası gerçek kazanma ekranı vardır.

## Doğrulama ve sınırlar

Kayıt şeması 3; 0.3–0.5 donanım, maden ve kampanya konumunu korur. Yeni hız kademesi 1, kobalt 0 ile başlar. Test/önizleme dosyaları `tests/.tmp` içinde; oyuncu kayıtlarına yazılmaz.

Çekirdek, kampanya, revizyon, mobil arayüz ve PCM testleri vardır. Özel revizyon testleri ücretsiz tamiri, silah arızası/bakımı, tüm ana silahların bağımsız gelişimini, gövdeye özel Prizma kaydını, ivmeyi, hızlı enkaz süpürme çarpışmasını, resimli girişi ve kuşaktaki ateş kilidini gerçek kontrolcüde denetler. Nominal Pulse + füze modelinde 1.000 konumun boss süresi yaklaşık **20,2–34,1 sn**; kaynakların satın alındığı ve atışların isabet ettiği varsayılır. Bu, bin bölümün oynandığı anlamına gelmez.

Gerçek iPhone kurulumu, uzun süreli ekonomi/oyuncu dengesi, işitsel beğeni ve fiziksel cihaz performansı henüz doğrulanmadı. İki kişilik mod, bulut kayıt ve her galaksiye el yapımı ayrı içerik gelecek kapsamındadır.
