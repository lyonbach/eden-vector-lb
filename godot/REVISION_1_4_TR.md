# Galaxy Miner 1.4 — keşif, ekonomi ve müzik

Bilgisayar denemesi **GalaxyMiner-Test.command** ile açılır. F6 tahmini ortalama maden ve aşınmayla ilerletir; F2 yardım/kayıt menüsüdür. Normal oyun **play-godot.command**. Mevcut test seferinin kayıt alanı korunur. Ekonomiyi baştan ölçmek için önce seferini bir kayıt yuvasına kaydet, ardından F2 menüsünden yeni sefer aç.

## Keşiflerin görünürlüğü

Görevler kaldırılmamıştı; önceki hızlı akış ikinci hangardaki KEŞİF düğmesine basmadan ayrılabiliyordu. Şimdi ilk ayrılışta bir **KEŞİF SİNYALİ** seçimi çıkar. KEŞFİ OYNA gerçek görev açıklamasını ve uçuşunu açar. ANA ROTADA KAL aynı durakta kararını KEŞİF menüsünden değiştirmeni engellemez. F6 bu seçimin arkasından atlayamaz. Kabul/ret kararı kayıtta saklanır; görev ödülü tekrarlanamaz.

Her galaksinin stage 2, 5 ve 8'inde, ikinci hangarda bir yüzey/mağara/kurtarma sinyali vardır. Her beşinci galaksi stage 4 ve 7'de iki ilave araştırma sunar: toplam 120 yüzey, 120 mağara, 100 kurtarma. Dünya sondaları ayrıca isteğe bağlıdır. Haritalar ve kalıcı donanım sistemi korunur.

## Ekonomi değişiklikleri

- İlk dört stage öğretici ganimetlerini korur. Sonrasında küçük düşman 1 Ferrit verir; 1 İridyum çıkma olasılığı %18'dir. Büyük taşıyıcı nadir hurdayı garanti eder. Eski küçük düşman başına garanti nadir mineral kaldırıldı.
- Asteroidlerde İridyum oranı ilk galakside %14'ten 16. galakside %6'ya yavaşça iner. Kobalt %3 kalır; fark Ferrit ve Kristale dağılır. Büyük damarlar, özel asteroidler ve görev ödülleri korunur.
- Silah üretimi bütün ailelerde Ferrit ve Kristal bileşeni gerektirir. Silah ailesinin kendi nadir mineral reçetesi korunur. İleri üretim bedeli kampanya boyunca yavaşça büyür; reaktör artık daha fazla İridyum tüketir. Tamir bedeline bu üretim katsayısı uygulanmaz.
- İleri güç araştırmaları galaksinin stage 3/8, atış hızı stage 6 civarına yayılır. Reaktör açılışları tamamlanan stage sayısıyla ilerler; gövde refiti başlangıçtan sonra stage 9'da açılır. Güç 120, hız 100 ve gövdeye özgü sınırlar korunur. Son galakside de yeni araştırma vardır.
- Eski kargo, satın alınmış kademeler ve gemiye özel silahlar silinmez. Çok mineral toplayan veya tek silah kullanan oyuncu yine rezerv biriktirebilir; bütün minerallerin sıfırlanması hedef değildir. Yeni kademelerin zamanlaması ve farklı reçeteler erken toplu satın almayı sınırlar.

## Bölgeler ve ses

Saydam arena çokgenleri, geometrik sektör kaplamaları ve kafes efektleri kaldırıldı; doğal gökcisimleri ve paralaks korunur. Galaksi 31–35, 61–65 ve 91–95 Dyson kolektör bölgeleridir. Koyu metal devriyeler çift atış koridorları kullanır; boss ek kolektör ışınını hasardan önce duyurur. Gezegen canlıları bu uzay teknolojisine dönüştürülmez.

Dyson görseli yerleşik imagegen aracıyla üretildi: `assets/backgrounds/parallax/dyson-sphere-v1.png`. Üretim istemi `assets/backgrounds/parallax/dyson-sphere-v1.prompt.txt` dosyasındadır. Tek dokuyla uzak paralaks katmanında çizilir.

Üç yeni parçanın WAV asılları değiştirilmedi:

| Parça | Kullanım | Oyun kopyası |
|---|---|---|
| Digital Dojo | Menü ve yüzey araştırması | yaklaşık 174 sn |
| Sector 7 Glitch | Dyson uzayı/bossu, bu bölgelerde mağaralar | yaklaşık 187 sn |
| Hyperspace | Galaksiler arası ateşsiz kuşak | yaklaşık 70 sn |

Eski müzikler de aynı ses düzeyi hedefiyle Vorbis biçimine hazırlandı. Tam düzenlemeler korunur; dijital sessizlik kısaltılır, döngü birleşimi yumuşatılır. 13 parça yaklaşık 26,2 MB; hedef −17 LUFS, kodlama sonrası gerçek tepe −1,3 dBTP altında. 1.4.1 düzeltmesinde eski parça 0,12 saniyede susar; ardından yeni parça 0,24 saniyede açılır. Parçalar aynı anda çalmaz. Kısa hangar ziyaretinden dönünce parça sürekli başa sarmaz. Ses sistemi tek müzik oynatıcısı tutar. Başlangıçtaki gemi seçimi de ekranın ortasında en çok 1.040 × 444 arayüz birimlik kompakt bir pencere kullanır.

## Testlerin anlamı

`audit_balance14.gd` her toplama varsayımı için 60 gemi/silah/zorluk/filo/harcama düzenini 1.000 stage boyunca hesaplar. Normal ganimet üretim kodu, gerçek ücretli satın alma/tamir ve sonradan açılan araştırmalar kullanılır; refleks ve isabet insan gibi ölçülmez. %60 ve %80 toplama modellerinde 60/60 düzen tamamlandı. %40 toplamada 58/60 tamamlandı; iki düşük kaynaklı Usta/Kestrel/Microwave düzeninde son boss için hızlı geçişin 180 saniyelik güven sınırı aşıldı. Gerçek savaşta bu süre sınırı yoktur. Bir düşük toplama düzeni bir kez tamiri ertelemek zorunda kaldı.

Gerçek hareket, çarpışma, atış ve fiziksel maden toplamayla çalışan `audit_gameplay14.gd` ayrıca tanı amaçlıdır. Basit pilot erken gemi kaybedip Game Over'a ulaşabildi; bu, tam kampanyanın insan tarafından başarıyla oynandığı anlamına gelmez. Ekonomi projeksiyonları, gerçek görev/çatışma kontrolleri ve insan denemesi birbirinin yerine sunulmaz. Tüm kampanya için insan oynanış dengesi henüz doğrulanmış değildir.

Son kayıt/yükseltme/dokunmatik/hikâye/keşif regresyonları, yeni keşif seçimi ve Dyson kontrolleri, native müzik geçiş testi, telefon oranında görüntü denetimi ve normal paket kontrolü `artifacts/revision14` altında tutulur. Normal paket `tools` ve `tests` içermez. Bu tur bilgisayar denemesidir; fiziksel mobil kurulum ve telefon performansı ayrıca doğrulanmalıdır.

## Geri dönüş

Önceki kaynak dalı `codex/flow-test-1-3`, commit `647f2b2`. Değişiklik öncesi ZIP ve SHA-256 kaydı `artifacts/backups/GalaxyMiner-1.3.0-before-economy-music-2026-11-10.zip` yanında korunur. Yeni çalışma ayrı `codex/expedition-economy-music-1-4` dalındadır.
