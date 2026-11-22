# Galaxy Miner 1.9.4 — okunabilir uçuş bilgileri ve katı engeller

## Telefon yazıları

Oyun alanı sabit sanal tuvalden telefon ekranına küçülürken mineral sembolleri, kazanım yazıları, enkaz/pulsar uyarıları ve bilinen asteroid isimleri 5–6 punto civarına iniyordu. Bu alan yazıları artık mobilde ayrı 2,1 kat ölçek kullanır. İsim/uyarılara ince koyu kontur eklendi ve yatay güvenli ekran alanından taşmaları engellendi. Mineral etiketinin kutusu yazının gerçek genişliğine uyar; semboller ortalanır. Uçuş bildirimleri de biraz büyütüldü, hangar bildirimleri mevcut ölçülerini korur. Arşiv izi bildiriminin değişken asteroid adını içeren biçimi beş çeviri diline eklendi.

## Dev asteroidler, yüzey ve mağara

Önceki dev kayaların fizik sorgusu yalnızca oyuncu gemisine uygulanıyordu. Yeni `FlightObstacles` her fizik adımında aynı gerçek kaya konturlarından ve görünen keşif zemini/tavanı örneklerinden ortak bir engel alanı çıkarır.

- Ana silahlar, yan atışlar, destek/özel atışlar, delici lazer ve güdümlü füzeler katı kayada durur. Füze yüzeyde patlar; mermi kısa bir isabet kıvılcımı bırakır. İnce ve hızlı atışlarda yalnız son nokta değil, bütün hareket yolu ve atış kalınlığı denetlenir.
- Engel önünde duran hedef yine vurulur; aynı fizik adımında engelin arkasındaki hedefe hasar geçmez. Taşlar yok edilemez kalır. Düşman mermilerinde aynı kural uygulanır; oyuncu da kayayı siper olarak kullanabilir.
- Düşmanlar ve küçük asteroidler geçidin açık kısmına yönelir. Gövdesi açıklığa sığmayan cisim en yakın açık tarafta kalır. Düşman gemilerinin kanatlarını kapsayan muhafazakâr yarıçapları kullanılır.
- Mineraller katı alanın dışında kayarak ilerler, yüksek hızda ince kayadan atlayamaz. Kayadan geçerek mıknatısa çekilmez; kayanın içinden geçen çekim ışığı gösterilmez. Bunlar mineral miktarını değiştirmez, kendiliğinden ödül vermez veya ceza olarak mineral silmez.
- Yüzeyin yüksek tepeleri, mağara zemini ve tavanı mermilere/füzelere aynı engeli oluşturur. Önceden kaydedilmiş seferler yüklenirken bu alan yeniden hesaplanır; kayıt şeması değişmedi.
- Plasma zinciri, Magma alan hasarı ve özel silahların ikincil bağlantıları da aradaki katı kayayı aşamaz. Mevcut hedefteki süreli hasar ve ekran genelindeki Nova etkisi korunur.

Görsel uzaktaki dağlar/gezegenler çarpışma alanı değildir. Yalnız gerçek rota kayaları ve çarpışılabilir ön zemin engeldir. Oyuncu gemisinin mevcut gövde çarpışması değişmedi. Fiyatlar, maden değerleri ve yükseltme kademeleri değişmedi; artık her iki taraf aynı siper kuralına uyar.

## Kontroller ve sınırlar

`tests/test_obstacles194.gd` hızlı delme, ilk engel yüzeyi, açık koridor, kayadan önce/sonra hedef, beş ana silah, güdümlü füze, düşman ateşi, altı yüzey/mağara türü, farklı gerçek dev kaya konturları, hareketli düşman/mineral ve eski kayıt yüklemesini denetler: 467 başarılı, 0 başarısız.

Dokunmatik başlangıç, stage temizliği, gövde isabetleri, keşif, görev, ekipman, kayıt/ekonomi akışı, ses ve diller dahil 15 regresyon grubu: 43.468 başarılı, 0 başarısız. Mobil içerik denetimi `tools/verify_pack194.gd` ile yapılır.

Telefon görünümünde altı dilde gerçek render ekranları alındı. `tools/verify_obstacles194.gd` normal ve `-- --phone-preview` görünümünde çalışır; `--dense` çok yoğun mineral alanını zorlar. Bu araçlar kendi test kayıt alanını kullanır ve mobil paketlere dahil edilmez.

Kaya geometrisi bir fizik adımında bir kez hazırlanır. Uzak nesneler basit kutu kontrolünde elenir; yakındaki benzer mineral şeritleri muhafazakâr küçük hücrelerde ortak hesap kullanır. Mıknatıs görüş hattı yalnız menzildeki mineraller için sorgulanır. 72’den fazla mineralde dekoratif halka/parıltı çizimleri azaltılır; bütün mineraller, semboller ve değerler korunur. Bu, yoğun koridorlarda gereksiz çizim yükünü azaltır.

## Paketler ve geri dönüş

Normal ve F6 aynı 1.9.4 oyun değişikliklerini kullanır. Android paketi `exports/android/GalaxyMiner-1.9.4-test.apk`, versionCode39. iPhone sürümü 1.9.4/build39. Yeni dal `codex/solid-obstacles-1-9-4`; önceki `codex/surface-framing-1-9-3` dalı ve paketleri korunur.

Mobil paketlerde ayrı ayrı 874 başarılı, 0 başarısız kontrol tamamlandı. Yeni fizik sınıfı paket içinde gerçek hızlı atışı durdurur ve açık koridoru kapatmaz. Android imzaları v2/v3 ile doğrulandı; fiziksel Android cihazda test edilmedi. iPhone derleme imzası ve uygulamanın içindeki PCK’nin kontrol edilen paketle SHA-256 eşliği doğrulandı.

Mac M1 telefon önizlemesinde 44 mineralli koridor, açık pencereyle 180 ısınmış karede %95 fizik/oyun işlem süresi 3,53 ms ve toplam kare süresi 18,92 ms verdi. Çok yoğun 172 mineralli örnekte yeni sürümün toplam %95 kare süresi 45,08 ms, eski 1.9.3 davranışını kullanan karşılaştırmada 47,54 ms idi; bu aşırı yoğun sahne 60 FPS değildir. Çok kalabalık mineral alanları hâlâ çizim maliyeti taşır. Bunlar fiziksel iPhone ölçümü veya bütün cihazlarda 60 FPS garantisi değildir. Karşılaştırma yerel eski davranış adaptörleriyle yapıldı; genel oyuncu performans istatistiği değildir.

iPhone’a 1.9.4/build39 kuruldu ve uygulama başlatıldı. İlk açılıştan önce mevcut 8 profil/kayıt dosyasının tamamı kurulum öncesi yedekle SHA-256 düzeyinde aynı bulundu. Yedekler yalnızca yerelde `artifacts/backups` altında korunur.
