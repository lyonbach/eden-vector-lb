# Galaxy Miner 1.0 — Son Sefer

2 Kasım 2026. Mobil deneme sürümü, kaynak dalı `codex/final-1-0`.

## Oyuncunun göreceği değişiklikler

- Başlangıç kartları artık tahmini yıldız derecesi yerine uçuşta kullanılan gerçek hız, kalkan ve ateş katsayısını gösterir. Kestrel çevik, Aegis dayanıklı, Ravager ateş gücü avantajlıdır. Aegis'in geniş zırhlı, Ravager'ın çatallı top taşıyan silueti de ayrıldı. Filo uzmanlıkları ve araştırma sınırları korunur.
- Boss canı yüzdeyle izlenir; hasarla gövde çatlakları ve duman belirir. İlk dokuz stage sonunda açıkça yenildiği ve geri çekildiği yazılır, onuncuda yok edilir. Bekleyen son düşman ve atışlar temizlenmeden ilerlenmez.
- Galaksi içindeki yolculuk boyunca kadraj, renk ve katman konumları değişir. Son stage'de bölgenin arena yapısı belirginleşir. Komşu galaksilerin paleti ve çevre düzeni farklıdır. Dört ana resim; gezegen, enkaz ve altı arena düzeniyle birleştirilir.
- **Ayarlar**: Türkçe, English, Italiano, Deutsch, Español ve Русский. Menü, hangar, rehber, hikâye, iletişim ve başarım metinleri çevrilir. Gemi ve silahların özel adları korunur.
- **Nasıl Oynanır**: kontrol, otomatik ateş, mineraller, güç/atış ayrımı, ücretli tamir, manuel kayıt, yedek krediler ve ateşsiz kuşak kısa başlıklarla anlatılır.
- Üç yeni sefer zorluğu: **Keşif**, **Standart**, **Usta**. Sefer başladıktan sonra zorluk değişmez; eski kayıtlar Standart olarak devam eder. Dil tercihi mevcut kaydı değiştirmez.
- **Kaptan Sicili**: toplam puan, en iyi sefer, zorluğa göre rekorlar ve 19 kalıcı başarım. Her zorlukta final, galaksi kilometre taşları, hasarsız stage ve gemi uzmanlığı hedefleri vardır. Eski kaydı yeniden yüklemek toplam puanı çoğaltmaz. Hileli denemeler sicile yazılmaz.
- Telefon HUD'unda yedek kredi göstergesi yukarı alındı. Uzun çevrilmiş düğmelerin komşu kontrollerin üzerine taşması önlendi.

## Kayıt ve kapsam

Sefer şeması7; profil şeması3. Eski kayıtlar, satın alınmış araştırma, tercihler ve filo korunur. Eski kayıtta hasar geçmişi bilinmeyen stage için hasarsız başarımı verilmez; sonraki stage'de takip başlar. Araştırma/başlangıç mineral ilerlemesi zorluklar arasında ayrıdır; açılmış filo paylaşılır.

100 galaksi ×10 stage ve her stage'deki üç bakım durağı korunur. Bu sürüm çevrimdışı tek oyunculudur. Mağaza/TestFlight yayını değildir; Android test APK'si ve geliştirme imzalı iPhone uygulamasıdır. Android gerçek cihaz kontrolü ayrıca yapılmalıdır.

[Denge ve doğrulama raporu](BALANCE_FINAL_TR.md), [Android](ANDROID_BUILD_TR.md), [iPhone](IOS_BUILD_TR.md).

## Çeviri bakımı

`tools/locale_sources.json` kaynak kimliklerini sabitler. Tabloda `\n` satır sonu, `\s` kasıtlı sondaki boşluktur. `tools/locale_rows.tsv` dosyasında beş dil yan yana tutulur; `python3 godot/tools/build_locales.py` JSON dosyalarını üretir ve biçim yer tutucularını doğrular. Kaynak kimlikleri sıralanıp yeniden numaralandırılmamalıdır. 670 çevrilen kaynak ve 226 kasıtlı özel ad/teknik biçim vardır. Hikâye çevirileri olay örgüsünü koruyan uyarlamalardır. Yeni metinler bu tabloya da eklenmelidir.
