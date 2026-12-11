# Eden Vector — Devam notu

## 11 Aralık 2026 — Mac disk temizliği

Eski 17 Xcode derleme önbelleği ve bir Godot içe aktarma önbelleği kaldırıldı. Bayt düzeyinde aynı 32 Godot kütüphane kopyası mevcut yollarında APFS bloklarını paylaşıyor. Mac’te 7,7 GB alan açıldı. Güncel iPhone, Android ve masaüstü paketleriyle son telefon kayıt yedeği sağlama toplamlarıyla doğrulandı. Temizlikten sonra F6 regresyon testi 7.155 kontrolde geçti.

Bu işlem, **Galaxy Miner boyut farkını bul** sohbetinde tamamlanan 2,49 GB’lık önceki geçici dosya temizliğinden ayrıydı. Eski Xcode `DerivedData` klasörleri, ilgili derlemelerin önbellek ürünlerini ve varsa o klasörlerdeki hata ayıklama sembollerini içeriyordu.

İkinci kontrolde 1.9.11 dışa aktarımı için kullanılan geçici kaynak kopyasındaki 2.131 dosya arşivlenmiş Git ağacıyla birebir eşleşti. Bu kopya ve 14 otomatik test kaydı kaldırılınca 0,53 GB daha yer açıldı. [Korunan kaynak geçmişi](https://github.com/setamod/Eden-Vector/commit/336efd5fb8f2589b9cdcd7f1a4d80b6ec189528a).

## 11 Aralık 2026 — 1.9.29 build 64

Telefon uçuş ekranındaki sabit silah, füze ve magnet özeti kaldırıldı. Donanım ayrıntılarına hangardan bakılabilir. Boss yenilgi replikleri uzunluğa göre 5,5–10 saniye gösterilir ve sonuç ekranında tekrar okunabilir.

Yerel paketler [Mac ve Windows](godot/exports/desktop/EdenVector-1.9.29-Mac-Windows.zip), [Android](godot/exports/android/EdenVector-1.9.29-test.apk) ve [iPhone](godot/exports/iphone1929/EdenVector.app). iPhone’da sürümün kurulduğu ve açıldığı görüldü. Kurulum öncesi ve sonrası 18 kayıt ve profil dosyasının SHA-256 değeri eşleşti. [iPhone kayıt yedeği](artifacts/backups/iphone-pre-eden-vector-1.9.29.szVNdl)

Godot telefon önizlemesi, masaüstü, boss diyalogları, dalga temizliği, imza silahı ve F6 testleri geçti. Mobil paketlerde güncel arayüz betiği ile 43 sinematik ve altyazı kaynağı doğrulandı. Android APK önceki imzayı ve uygulama kimliğini koruyor. Bu güncellemede fiziksel Android cihaz bağlı değildi.

## 11 Aralık 2026 — iPhone 1.9.28 build 63

Güncel boss replikleri ve daha uzun yenilgi mesajları, yeni Atlas röle görseli, zorluğa göre maden ikmali ve ekonomi dengesi iPhone paketinde. En Zor zaferi dört ek zorluğu açıyor. Hangar vurguları, modül durumları ve isteğe bağlı manuel ateş de bu sürümde.

Boss diyalogu, kampanya, F6, mobil ekipman, hangar bildirimleri, profil, sinematik ve yerelleştirme testleri geçti. İmzalı [iPhone paketi](godot/exports/iphone1928/EdenVector.app) cihazdaki mevcut uygulamanın üzerine kuruldu ve açıldı. [Kayıt yedeğindeki](artifacts/backups/iphone-pre-eden-vector-1.9.28.gppyaA) 18 dosya, kurulumdan sonra ve ilk açılışta yeni `eden_vector` dizinine taşındıktan sonra SHA-256 ile eşleşti.

Ortak kaynak sürümü 1.9.28. Windows ve Mac F6 başlatıcıları `3b3803d` commit’inde doğrulandı. Mac/Windows ve Android için yereldeki son hazır paketler 1.9.27 build 62. [GitHub main](https://github.com/setamod/Eden-Vector/commit/3b3803d795b92c17bfe400a20c68b48e33b76e0b)

## 6 Aralık 2026 — Röle, hangar ve ateş kontrolleri

Haberleşme rölesi yeni antenli çizimini ve bağlantının gerçek menzilini gösteren halkayı kullanıyor. Boss telsizi metnin uzunluğuna göre 8–16 saniye açık kalıyor. Sektör adları altı dilde yer belirteciyle yazılıyor. Hangar sekmeleri açık geliştirme kademesi varken, maden yetersiz olsa bile vurgulanıyor. Silah modülünün AÇIK, KAPALI veya TAKILI DEĞİL durumu işlem düğmesinin yanında gösteriliyor.

Otomatik ateş varsayılan olarak açık. Ayarlardan kapatıldığında telefonda Ateş ve takılıysa Füze düğmesi kullanılıyor. Bilgisayar varsayılanları J ve K. İki tuş da Ayarlar’da değiştirilebiliyor. Revizyonlar yerel Godot kaynağında.

## 5 Aralık 2026 — 1.9.27 build 62

Game Over sahnesinde anlatım video oynatıcısından, Dark Caves ise oyunun müzik oynatıcısından geliyor. Film bittiğinde veya atlandığında sonuç seçenekleri açılıyor ve müzik aynı noktadan devam ediyor. Parça kendi sonunda duruyor. Müzik ve anlatım ayarları, atlama ve bitmiş seferi yeniden yükleme Godot testlerinde doğrulandı.

Onaylı yerel paketler [Mac ve Windows](godot/exports/desktop/EdenVector-1.9.27-Mac-Windows.zip), [Android](godot/exports/android/EdenVector-1.9.27-test.apk) ve [iPhone](godot/exports/iphone1927/EdenVector.app). Paketlenmiş Game Over geçişi doğal bitişte doğrulandı. Android ve iPhone paketleri ilgili yedi kaynakla eşleşti. [GitHub main](https://github.com/setamod/Eden-Vector/commit/cba5bb128e6e644b461e0314c47ab0989a8f5f14) 1.9.27’ye güncellendi. iPhone’da 1.9.27 build 62 kuruldu ve açıldı. Kurulum öncesi ve sonrası 18 kayıt ve profil dosyası SHA-256 ile birebir eşleşti. [Kayıt yedeği](artifacts/backups/iphone-pre-eden-vector-1.9.27.vcUVcf)

## 4 Aralık 2026 — 1.9.26 build 61

Bölüm açılışı, telsiz, uyarı ve görev sonu mesajları daha büyük yazıyla gösteriliyor. İlk Atlas brifingi en az 10 saniye ekranda kalıyor. Görev teşekkürleri ve ödülleri uçuş uyarısıyla birlikte ve gerekirse hangarda okunabiliyor. Telefon görünümü, altı dil, F6 ve paket doğrulamaları geçti. [GitHub main](https://github.com/setamod/Eden-Vector/commit/72ae54f256eec35c2444fe6af6be99d164246c35)

[Android APK](godot/exports/android/EdenVector-1.9.26-test.apk), [Mac/Windows arşivi](godot/exports/desktop/EdenVector-1.9.26-Mac-Windows.zip) ve [iPhone uygulaması](godot/exports/iphone1926/EdenVector.app) hazır. iPhone uygulaması kuruldu ve açıldı. Güncelleme öncesi ve sonrası 18 kayıt ve profil dosyası birebir eşleşti. [Kayıt yedeği](artifacts/backups/iphone-pre-eden-vector-1.9.26.oMNiKr)

## 4 Aralık 2026 — 1.9.25 build 60

Onaylı açılış sesi, G080 ve G090 sinematikleri, İlk Günün Şafağı ve güncel Light Years Away kapanışı, Game Over sahnesi ve yeni Atlas brifingi [GitHub main](https://github.com/setamod/Eden-Vector/commit/1d2dc83787e880e55184ed1bb2103a11aad186be) dalında. Sinematik, kampanya, F6 ve mobil testleri geçti. İmzalı [iPhone paketindeki](godot/exports/iphone1925/EdenVector.app) 43 sinematik ve altyazı dosyasının SHA-256 değerleri oyunun kaynaklarıyla ve yayımlanan commit’le eşleşti.

iPhone kurulu sürümü 1.9.25 build 60 olarak doğrulandı. [Yedekteki](artifacts/backups/iphone-pre-eden-vector-1.9.25.93YgGB) 17 kayıt ve profil dosyasının SHA-256 değerleri güncelleme öncesi ve sonrası birebir eşleşti. Ekran kilidi açıldığında oyun başlatıldı ve cihazda çalıştığı doğrulandı.

## 4 Aralık 2026 — Game Over

Son keşif gemisi kaybedildiğinde 23 saniyelik [Game Over sahnesi](<Videolar ve Animasyonlar/Eden Vector - Game Over.mp4>) oynuyor. Açılıştaki anlatıcıyı referans alan seslendirme, enkazı ve Meridyen sığınağını üç sabit kareyle bağlıyor. Eden Vector’ün Barlow Condensed başlık fontuyla yazılan GAME OVER, üç kare boyunca sol üstte duruyor. Oynatıcı, ses ayarlarına göre tam miks, yalnızca anlatım veya yalnızca Dark Caves kanalını seçiyor. Sahne bittiğinde veya atlandığında kayıt yükleme ve yeni sefer seçenekleri açılıyor. Bitmiş bir seferi yüklemek doğrudan sonuç ekranını açıyor.

Oyun kaynağı [game_over.ogv](godot/assets/cinematics/game_over.ogv) dosyasını ve [altı dilde altyazısını](godot/data/cinematics/game_over_subtitles.json) içeriyor. Bu değişiklik yerel oyun projesine eklendi.

Dark Caves’in kapanışı son anlatım cümlesinden sonraki vuruşa oturtuldu. Hafif müzik yankısı, sonuç ekranına geçmeden önce sönüyor. Önizleme ve oyun sürümü aynı kapanış miksini kullanıyor.

Açılıştan sonraki ilk görev bandında Atlas, ilk keşif filolarının başka uygarlıklarla temas ettiğini ve bazılarının sinyalinin kesildiğini bildiriyor. Altı dildeki brifing sekiz saniye sürüyor. Hikâye filmi, yazı kartlarıyla birlikte ayrı paylaşım videosu olarak duruyor.

## 2 Aralık 2026 — Açılış repliği

Açılışın yaklaşık 00:41’inde duyulan “the mission Eden Vector” repliğinin geç stereo yankısı yaklaşık 12 dB azaltıldı. Doğrudan konuşma seviyesi korundu. Güncel ses [açılış MP4’ünde](<Videolar ve Animasyonlar/01 - Acilis/Eden Vector - Acilis V3.mp4>) ve [oyun kaynağındaki açılışta](godot/assets/cinematics/opening.ogv) bulunur.

Onaylanan açılış Godot’ta altı dilde altyazısıyla oynatıldı. Geçici deneme paketiyle oyun dosyasının açılışı içerdiği doğrulandı. Ara ses ve doğrulama dosyaları temizlendi. Önceki açılışın [geri dönüş kopyası](artifacts/backups/eden-vector-acilis-ses-oncesi.yzmxve_c) saklandı.

## 2 Aralık 2026 — 1.9.24 build 59

ImageGen ile fırçalanmış titanyum yazı, turkuaz motor ışığı ve kehribar hedef yıldızı olan yeni logo üretildi. Aynı amblem oyun menüsü, tarayıcı, açılış görseli ve mobil ikonlarda kullanılır. Türkçe ve İngilizce Escape fragmanlarında kapanış logosu yenilendi. Ses paketleri ve kapanıştan önceki 4.247 kare özgün fragmanlarla eşleşti.

Özel GitHub deposunun `main` dalı `5692702` commit’ine güncellendi. [Android APK](godot/exports/android/EdenVector-1.9.24-test.apk), [Mac/Windows arşivi](godot/exports/desktop/EdenVector-1.9.24-Mac-Windows.zip) ve [imzalı iPhone paketi](godot/exports/iphone1924/EdenVector.app) doğrulandı. iPhone’da Eden Vector 1.9.24 build 59 kuruldu ve açıldı. Eski uygulama üzerinden alınan 17 kayıt ve profil dosyası kurulumdan sonra birebir eşleşti. [iPhone yedeği](artifacts/backups/iphone-pre-eden-vector-1.9.24.7vwJ0W)

## 2 Aralık 2026 — 1.9.23 build 58

Eden Vector adı, rota amblemi, logo ve uygulama ikonları normal oyun, F6 ve tarayıcı prototipinde kullanılıyor. Onaylı açılış sinematiği üç ses kanalı ve altı dilde güncellenmiş altyazılarıyla pakette. Mobil uygulama kimliği ve masaüstündeki kayıt klasörü mevcut kayıtlarla uyumlu.

Özel GitHub deposu [setamod/Eden-Vector](https://github.com/setamod/Eden-Vector) olarak yeniden adlandırıldı. Bu sürümün `main` commit’i `7a3e71e`. [Android test APK’si](godot/exports/android/EdenVector-1.9.23-test.apk), [Mac/Windows kaynak arşivi](godot/exports/desktop/EdenVector-1.9.23-Mac-Windows.zip) ve [imzalı iPhone paketi](godot/exports/iphone1923/EdenVector.app) hazırlandı.

## 2 Aralık 2026 — 1.9.22 build 57

Hangardaki **Ana Menü** düğmesi seferi etkin profile kaydedip ana menüye döner. Kayıt başarısız olursa oyuncu hangarda kalır. Profil değiştirme ve aynı hangara geri dönüş testleri geçti.

İmzalı [iPhone uygulaması](godot/exports/iphone1922/EdenVector.app) mevcut uygulamanın üzerine kuruldu ve cihazda 1.9.22 build 57 olarak başlatıldı. Açılıştan önce güncelleme öncesi ve sonrası 17 kayıt ve profil dosyasının SHA-256 değerleri eşleşti. [Yerel kayıt yedeği](artifacts/backups/iphone-pre-1.9.22.RMq7IS) saklandı.

## 1 Aralık 2026 — 1.9.21 build 56

Atlas Endüstriyel ana menü ve hangar, altı dilli silah değiştirme düğmeleri, uzun Lost Signal kaydı ve profile bağlı Sinematik Arşivi aynı sürümde. G060 ve G070 dahil açılışla birlikte 17 sinematik yer alıyor. Normal oyun ve F6 testi aynı oyun kaynağını kullanıyor. [F6 kılavuzu](TEST_MODU_TR.md)

## 30 Kasım 2026 — Yörüngeden Gelen Yanıt

*Yörüngeden Gelen Yanıt*, ortak Godot projesinde G070’in son boss karşılaşmasından sonra oynar. Film doğal olarak bittiğinde veya atlandığında kişisel yardım raporu açılır. Ardından gemi seçimi ve G071’e giden asteroid kuşağı gelir. [Onaylı Warmth in the Void V3](<Videolar ve Animasyonlar/17 - Yorungeden Gelen Yanit/Yorungeden-Gelen-Yanit-Warmth-In-The-Void-V3.mp4>) ve [oyun kopyası](godot/assets/cinematics/orbit_reply.ogv) 40 saniyedir. Oyun kopyası üç ses kanalı ve altı dil altyazı içerir. [Son Sıçramadan Önce çekim planı](<Videolar ve Animasyonlar/18 - Son Sicramadan Once/00 - Komutlar.md>) G080 finali için hazırlandı.

## 30 Kasım 2026 — Arşivin İlk Kilidi

*Arşivin İlk Kilidi*, ortak Godot projesinde G060’ın son boss karşılaşmasından sonra oynar. Film bitince veya atlanınca kişisel yardım raporu açılır. Ardından gemi seçimi ve G061’e giden asteroid kuşağı gelir. [Onaylı Sub-Hazard MP4](<Videolar ve Animasyonlar/16 - Arsivin Ilk Kilidi/Arsivin-Ilk-Kilidi-Sub-Hazard.mp4>) ve [oyun kopyası](godot/assets/cinematics/archive_first_lock.ogv) 40 saniyedir. Oyun kopyasında üç ses kanalı ve altı dilde altyazı var. [Yörüngeden Gelen Yanıt çekim planı](<Videolar ve Animasyonlar/17 - Yorungeden Gelen Yanit/00 - Komutlar.md>) G070 finali için hazırlandı.

## 30 Kasım 2026 — 1.9.20 build 55

Bu sürüm, açılış dahil 15 sinematikle G050 finaline kadar gelen yeni hikâye sahnelerini içerir. G010, G020, G030, G040 ve G050’de son boss karşılaşmasının ardından film oynar. Doğal bitiş ve atlama, kişisel yardım raporuna ve sonraki galaksiye giden mevcut akışa döner.

- Sinematik, kampanya, müzik, mobil ekipman, kaptan diyalogları ve dalga temizliği testleri geçti. İmzalı iOS paketinde 15 video ve altı dil içeren 15 altyazı dosyası kaynaklarıyla karşılaştırıldı.
- GitHub dalı `codex/cinematics-1-9-20`. Bilgisayarda normal oyun ve F6 akış testi için [test rehberi](TEST_MODU_TR.md) kullanılabilir. Yerel imzalı iOS çıktısı `godot/exports/iphone1920/EdenVector.app`.

## 30 Kasım 2026 — Elli Galaksi Sonra

*Elli Galaksi Sonra*, ortak Godot projesinde G050’nin son boss karşılaşmasından sonra oynar. Film bittiğinde veya atlandığında kişisel yardım raporu açılır. Ardından gemi seçimi ve G051’e giden asteroid kuşağı gelir. [Onaylı Star Dust V2](<Videolar ve Animasyonlar/15 - Elli Galaksi Sonra/Elli-Galaksi-Sonra-Star-Dust-V2.mp4>) ve [oyun kopyası](godot/assets/cinematics/fifty_galaxies.ogv) 45 saniyedir. Oyun kopyasında üç ses kanalı ve altı dilde altyazı var. Platform paketleri sinematik grubu tamamlandığında birlikte hazırlanacak.

## 29 Kasım 2026 — Nera’nın Emaneti

*Nera’nın Emaneti*, ortak Godot projesinde G040’ın son boss karşılaşmasından sonra, kişisel bölüm raporu ve G041 yolculuğundan önce oynar. [Onaylı MP4](<Videolar ve Animasyonlar/14 - Neranin Emaneti/Neranin-Emaneti-Harmonic-Air.mp4>) ve [oyun videosu](godot/assets/cinematics/nera_legacy.ogv) 40 saniyedir. Oyun kopyasında üç ses kanalı ve altı dilde altyazı var. [Elli Galaksi Sonra çekim ve müzik planı](<Videolar ve Animasyonlar/15 - Elli Galaksi Sonra/00 - Komutlar.md>) G050 finali ve açılış anlatıcısının dönüşü için hazırlandı.

## 29 Kasım 2026 — Nera’nın Sesi

*Nera’nın Sesi*, ortak Godot projesinde G030’un son boss karşılaşmasından sonra, kişisel bölüm raporu ve G031 yolculuğundan önce oynar. [Onaylı MP4](<Videolar ve Animasyonlar/13 - Neranin Sesi/Neranin-Sesi-Warmth-In-The-Void.mp4>) ve [oyun videosu](godot/assets/cinematics/nera_voice.ogv) 40 saniyedir. Oyun kopyasında üç ses kanalı ve altı dilde altyazı var. [Nera’nın Emaneti çekim ve müzik planı](<Videolar ve Animasyonlar/14 - Neranin Emaneti/00 - Komutlar.md>) G040 finali için hazırlandı.

## 29 Kasım 2026 — Son Emir

*Son Emir*, ortak Godot projesinde G020’nin son boss karşılaşmasından sonra, kişisel bölüm raporu ve G021 yolculuğundan önce oynar. [Onaylı MP4](<Videolar ve Animasyonlar/12 - Son Emir/Son-Emir-Unease-In-The-Void.mp4>) ve [oyun videosu](godot/assets/cinematics/last_order.ogv) 34,25 saniyedir. Oyun kopyasında üç ses kanalı ve altı dilde altyazı var. [Nera’nın Sesi çekim ve müzik planı](<Videolar ve Animasyonlar/13 - Neranin Sesi/00 - Komutlar.md>) bir sonraki bölüm finali G030 için hazırlandı.

## 29 Kasım 2026 — Dünya’dan Cevap

*Dünya’dan Cevap*, ortak Godot projesinde G010’un son boss karşılaşmasından sonra oynar. Film bitince veya atlanınca oyuncunun kişisel yardım raporu açılır. Devam edince gemi seçimi ve G011’e giden asteroid kuşağına geçilir. [Onaylı MP4](<Videolar ve Animasyonlar/11 - Dunyadan Cevap/Dunyadan-Cevap-Departure-Into-The-Quiet.mp4>) ve [oyun videosu](godot/assets/cinematics/earth_reply.ogv) 45 saniyedir. Oyun kopyası üç ses kanalı ve altı dilde altyazı kullanır.

Platform paketleri animasyon grubu tamamlandığında topluca hazırlanacak. Son paket sürümü 1.9.19 build 54. [Son Emir çekim planı](<Videolar ve Animasyonlar/12 - Son Emir/00 - Komutlar.md>) G020’nin finali ve G021’e geçiş için hazırlandı.

## 29 Kasım 2026 — Ortak durum

**Yerel sürüm 1.9.19 build 54.** *Koloninin Işıkları* (`colony_lights`), G005’te ilk Atlas Konvoyu ile Haberleşme Rölesi arasındaki 2→3 geçişinde oynar. Waiting for the Signal’lı 45 saniyelik film, yaklaşık 3,5 MB OGV’de üç ses kanalı ve altı dilde altyazı taşır.

- Sinematik testi G005 geçişini, atlamayı, doğal bitişi, kayıttan dönüşü, yazılı hikâye ekranını, altyazı zamanını ve ses seçeneklerini doğruladı. 72 müzik ve 127 mobil/ekipman kontrolü geçti.
- [Mac/Windows ZIP](godot/exports/desktop/EdenVector-1.9.19-Mac-Windows.zip), [Android APK](godot/exports/android/EdenVector-1.9.19-test.apk) ve [imzalı iOS uygulaması](godot/exports/iphone1919/EdenVector.app) hazır. iPhone’da son doğrulanan kurulum 1.9.17 build 52.
- [Onaylı MP4](<Videolar ve Animasyonlar/10 - Koloninin Isiklari/Koloninin-Isiklari-Waiting-for-the-Signal.mp4>) ve oyun kopyası projede. Ham klipler, müzik kaynağı ve eski denemeler Çöp Kutusu’nda. Star Dust’ın ana kaydı kullanılabilir durumda.

## 28 Kasım 2026 — Ortak durum

**Yerel sürüm 1.9.18 build 53.** *Damarın Bedeli* (`mining_cost`), G004’te ilk Zengin Damar tamamlanınca, Maden Karteli’nden önce oynar. Sub-Hazard’lı 40 saniyelik film, 5,2 MB OGV’de üç ses kanalı ve altı dilde altyazı taşır.

- Doğal bitiş, atlama, kayıttan dönüş, yazılı hikâye ekranı, altyazılar ve ses seçenekleri doğrulandı. Oyuncu 3. bölüme mevcut yüküyle giriyor. 72 müzik ve 127 mobil/ekipman kontrolü geçti.
- [Mac/Windows ZIP](godot/exports/desktop/EdenVector-1.9.18-Mac-Windows.zip), [Android APK](godot/exports/android/EdenVector-1.9.18-test.apk) ve [imzalı iOS uygulaması](godot/exports/iphone1918/EdenVector.app) hazır. Paketlerde yeni sinematik, altyazılar ve 1.9.17 kaptan diyalogları doğrulandı.
- [Onaylı MP4](<Videolar ve Animasyonlar/09 - Damarin Bedeli/Damarin-Bedeli-Sub-Hazard.mp4>) ile oyun kopyası projede. Dört ham klip, Sub-Hazard kaynağı ve eski ön montaj Çöp Kutusu’nda. iPhone’da son doğrulanan kurulum 1.9.17 build 52.

### 1.9.17 build 52

**1.9.17 build 52.** 100 kaptan için ayrı giriş ve kapanış replikleri, aşamaya göre değişen telsiz konuşmaları ve sonuç ekranlarında bossların son sözleri eklendi. Altı dildeki diyaloglar, Canlı Bulutsu dahil sekiz sinematik ve önceki oynanış düzeltmeleri aynı kaynak ağacında.

- Sekiz sinematiğin doğal bitişi, atlama ve kayıt dönüşü doğrulandı. Kaptan diyalogları, engel, müzik ve dalga temizliği testleri geçti.
- iPhone paketi imzalandı ve cihazda **1.9.17 build 52** olarak başlatıldı. Açılıştan önce 17 kayıt ve profil dosyasının güncelleme öncesi ve sonrası SHA-256 değerleri eşleşti.

### 1.9.16 build 51

**Yerel sürüm 1.9.16 build 51.** *Canlı Bulutsu* (`living_nebula`), G002 sonrası asteroid kuşağı tamamlanınca G003 hangarından önceki varış geçişinde oynar. Dense Nebula’lı 40 saniyelik kurgu, 4,1 MB’lık OGV’de üç ses kanalı ve altı dilde altyazı taşır.

- Sinematik testi G003’e giriş, altı dil, ses seçenekleri, yazılı varış ekranı, sahne sırasında kaydedilmiş seferi yükleme, atlama ve doğal bitiş yollarını doğruladı. 72 müzik ve 127 mobil/ekipman kontrolü geçti.
- Yerel [Mac/Windows ZIP](godot/exports/desktop/EdenVector-1.9.16-Mac-Windows.zip), [Android APK](godot/exports/android/EdenVector-1.9.16-test.apk) ve [imzalı iOS uygulaması](godot/exports/iphone1916/EdenVector.app) hazır. Üç pakette de sinematik ve altyazı dosyaları doğrulandı.
- Canlı Bulutsu’nun onaylı MP4’ü yerel video çalışma klasöründe. Oyun dosyası [living_nebula.ogv](godot/assets/cinematics/living_nebula.ogv).
- USB üzerinden bağlı iPhone’da iOS **27.2.1 (24B156)** ve Galaxy Miner **1.9.15 build 50** doğrulandı. Ana proje ve hazır iOS paketi **1.9.16 build 51** ile eşleşiyor.

### Yerel depolama bakımı

- Xcode’un iOS 26.6.2 ve 27.2 için sakladığı eski sistem sembolleri temizlendi. Etkin 27.2.1 desteği, eski imzalı iPhone paketleri ve kayıt yedekleri korundu. Eski klasörler taşındıktan sonra telefon tekrar doğrulandı, 127 mobil/ekipman kontrolü geçti ve yeni bir iOS kaynak paketi üretildi.
- Tarihsel Android kaynak ZIP’leri, içeriği karşılık gelen APK’larla birebir karşılaştırıldıktan sonra temizlendi. Kurulu JDK, Android SDK, SDK lisansları ve test imzalama anahtarı korundu.
- 1.9.14 kaynak yedeği `artifacts/backups/pre-xcode-cleanup-2026-11-28` altında. İndirilenler’den kaldırılan müziklerin proje kopyaları ve yedi özgün WAV’ın kayıpsız arşivi `artifacts/backups/music-masters-2026-11-28.zip` içindeki manifestte kayıtlı.

### 1.9.15 build 50

**Yerel sürüm 1.9.15 build 50.** Dal `codex/cave-visibility-and-creatures-1-9-11`, HEAD `336efd5` (1.9.11). Son sinematikler, mağara müzikleri, dev asteroid geçidi düzeltmeleri ve sinematikten oyuna 1,1 saniyelik müzik geçişi ortak çalışma ağacında.

- **Orvex’in İşareti** (`orvex_signal`), ikinci galakside Kayıp Kapsül tamamlanınca Haberleşme Rölesi başlamadan önce oynar. Onaylı 32 saniyelik kurgu, yaklaşık 4,3 MB’lık tek OGV’de tam miks, telsiz ve efektler, müzik olmak üzere üç ses kanalı taşır. Altyazılar Türkçe, İngilizce, İtalyanca, Almanca, İspanyolca ve Rusça.
- **Uzakta Bir Koloni** (`distant_colony`), ikinci galakside Atlas Konvoyu tamamlandığında, 6. bölüm Canlı İzler’den önce oynar. The Lone Miner’lı 18,5 saniyelik kurgu 1,8 MB OGV, üç ses kanalı ve altı dilde altyazı içerir.
- **Karantina Kodu** (`quarantine_code`), ikinci galakside son Haberleşme Rölesi tamamlanınca Geçit Kuşatması’ndan önce oynar. Cold Reveal’lı 22,25 saniyelik kurgu 2,9 MB OGV, üç ses kanalı ve altı dilde altyazı taşır. Orvex yenilince galaksi tamamlama ekranında koloninin 3,54 saniyelik telsiz cevabı bir kez çalar. Hangar müziği replik boyunca alçakta kalır ve metin altı dilde görünür.
- Sinematik geçiş, altyazı, ses seçeneği, atlama, kayıttan devam, zafer telsizi ve yeniden yüklemede ödül koruması testleri geçti. 72 müzik, 127 mobil ve ekipman, 23 düşman dalgası temizliği kontrolü de geçti. Masaüstü ZIP, Android ve iOS imzaları doğrulandı. iOS PCK’sinde yedi video, yedi altyazı dosyası ve koloni telsizi kontrol edildi.
- Yerel çıktılar [Mac/Windows ZIP](godot/exports/desktop/EdenVector-1.9.15-Mac-Windows.zip), [Android APK](godot/exports/android/EdenVector-1.9.15-test.apk) ve [imzalı iOS uygulaması](godot/exports/iphone1915/EdenVector.app).
- iPhone’da **1.9.15 build 50** mevcut uygulamanın üzerine kuruldu ve başlatıldı. Açılıştan önce 17 kayıt ve profil dosyasının güncelleme öncesi ve sonrası SHA-256 değerleri birebir eşleşti. Yerel yedek `artifacts/backups/iphone-pre-1.9.15-g3TcXn` klasöründe.

## Tarihsel kayıtlar

2 Kasım2026. Güncel sürüm **Godot1.0.2 / Metin Kaydırma**, dal **`codex/final-1-0`**. Kullanıcı bütün revizyonu, testten sonra iPhone kurulumunu, Android APK'sini ve AYRI final dalına GitHub yüklemesini açıkça yetkilendirdi. 1.0.2/build12 cihazın üstüne kuruldu ve açıldı; eski kayıt silinmedi. Önceki dal `codex/yeni-ufuk-06` korunur. Aşağıdaki0.8–0.11 notları tarihseldir.

## 1.0.2 kaydırma düzeltmesi

Kullanıcı rehberin parmakla kaymadığını bildirdi; tüm platform güncellemesi ve arkadaşlarla paylaşma yolunu istedi. ROOTCAUSE: globalemulate_mouse_from_touch=false (çokluuçuşiçin) nativeScrollContainer/RTL mouse motionbekliyor. AyrıcaTouchActionButton._input globalcontainsTouch ilkpress üstpanelaltındaki düğmeleregidiyordu. İlkpress artık_gui_input ile gerçekGUIhit-test sonrası, release/dragowneri korunur. TextDragScroll Node ortakadaptör;help/recordsScrollContainer veStory/modülRichTextLabel'eattach. Nativewheel/pan/scrollbar aynıkalır,masaüstüleftdrag eklenir.6pxdeadzone,1parmak,clamp,release/cancel/hide/focusout temizliği. Genelmouseemulatefalsekalır. RehberbodyLabel/VBoxmouseignore doğruhosthit-test için.

Yeni153 gerçekViewporttouch kontrolü +önceki1542=1695 oyun kontrolü,4PCM geçti. Altıdil×2telefon×rehber/sicil,sonsatır,arkamenüyegeçmeme,ikinciparmak,iptal/kapatma,mouse/pan,story+module. Nativeartifacts/scroll-guide-bottom-*.png parmakolayıyla sonparagrafkanıtı. APK152302002bayt;sha295f0f542a94bb886bb2cbaa6a9d09676fa530fb8465d15153a2b89cc6d8d003. iOSexports/iphone-scroll;aynıappID veimzaylagüncellenir. SDK/licenseyetkisi zatenverildi. DebugAPKtest,Androidfizikseltestyok.

TEST_PAYLASIM_TR.md resmiApple/Androidkaynaklıpaylaşımrehberi. Repoözel;APK dosyasınıpaylaşmakgerekir,ReleaseURLherkeseaçıkdeğil. iPhoneTestFlight üyelik/ilkbetaAppleincelemesi gerekir;hesapüyelikdurumuvarsayılmadı,TestFlightuploadveüyeliksatınalımınıyapmadık. Sevdiklerinemesajgönderilmedi,repovisibilitydeğişmedi.

## 1.0.1 marka uygulaması

Kullanıcı yeni logoyu onayladı ve telefona/her yere uygulanmasını istedi. Logo/emblem PNG +kare opak1024 appicon Imagegen ile üretildi;tam istemler assets/branding içindekiMarkdown dosyalarında. tools/build_branding.gd platform boyutları/adaptive264güvenli alan/monochrome/splash üretir. Ana menü title_logo, logo helperPNG; EXPAND_IGNORE_SIZE texture atanmasındanÖNCE gelmeli yoksa1537px minimuma büyür. Mobil menü gemisi küçültülüp sağa alındı;UIkontrolleri değişmez. Web eski prototip başlık/favicon/apple-touch-icon veREADME aynılogoda.

849 ilgili kontrol (722final+127mobile),12native altıdil menü görüntüsü,opakicon/264px güvenlidisk, PCK200boss+sonscene+5locale+branding+testtoolshariç geçti. Android152297739bayt;SHA2568db9cfaa59b410667bf27cf19c90b3e12c6aef09c12e72ab15f0c3b48c192bb4;v2/v3/CRC/16KB/API24/36,VIBRATEonly. Normal/adaptive/themed/sistem açılışikonlarıAPK'dan kontrol edildi. Beyaz monokromWebP'nin görünümü beyaz fon üzerinde beyaz olabilir;gerçek alpha0 köşe ve248x120 usedrect ile doğrulandı. iOS exportikon1024RGB+1600x900SplashImage byte/metadata doğrulandı, Xcode/codesign geçti. Çıktı klasörüexports/iphone-branding.1.0.0etiketini değiştirme;1.0.1içinyeniRelease kullan.

## 1.0 son tur

`godot/REVISION_FINAL_TR.md`, `BALANCE_FINAL_TR.md` güncel kapsam. Yeni Difficulty3sabitmod; RunStateşema7(difficulty/run_id/stage_damage/practice), profilşema3(PilotLog:19badge,total/best/perdifficultyrecords). Manuel geri dönüşte yüksek su işareti puanı çoğaltmaz; eski kayıtta hasarsızstage bilinmiyor=-1; testmodu practice,puan/badge yok. Yeni zorluk başlangıç bankası/araştırması ayrıdır;filo ortak.

Loc:TR/EN/IT/DE/ES/RU;670çeviri+226özelad/teknikbiçim; frozen locale_sources.json kimliklerini değiştirme. locale_rows.tsv→build_locales.py JSON; heriki export include_filter data/locales/*.json şart. Derleme sırasında kişisel Team ID geçici; depopresetboş. Ayarlar/rehber/sicil/hikâye/HUD çevrilir. SceneryCourse100galaksipaleti+stageilerlemesi+stage10arena;4mevcutresim+ikiresimparallaxkatmanı. Kestrelorijinal;Aegis/RavagerayrıSVG,build_starter_art.py üreticiye bağlı.

Doğrulama:820eski+722yeni=1542Godotkontrol,4PCM;162ekonomisenaryosu/162000stage/16200checkpoint,repairshortfall0;hiççiftmax100öncesiyok.300bosscleanup0hata,tepe66/160;60fire0hata,min.949model,80/200.47nativeekranaltıdil/galaksiler;PCK200boss+sonscene+5localeJSON+testtoolshariç. Android147106344bayt;SHA256 0ed7d706631db972f725dd9766504e85c43ca1d643496d2efb3f1dec2f4163d5;v2/v3,CRC,16KB,ARM7/64,API24/36,VIBRATEonly. GerçekAndroidcihaztestiyok;insan80saatturuveFPSölçümüiddiasıyok.

MobilçıktılarGitdışı:godot/exports/iphone-final veexports/android/EdenVector-1.0.0-test.apk. Yerelaraçlarartifacts/toolchain,keystore/cihaz/imzabilgileriniGit'ealma. Artifacts/final-*.png görselkanıt; /tmp/gmf-* günlükleri. ReleaseAPKekidir,kaynakGitblobunadeğil.

## Önce okunacaklar

- `godot/REVISION_08_TR.md`: bu turun kapsamı, oynanış ve yeni kayıt davranışı.
- `godot/BALANCE_08_TR.md`: 18 ekonomik sefer projeksiyonu, varsayımlar, 200 canlı atış testi.
- `godot/README_TR.md`, `TEST_MODU_TR.md`: başlatma ve test paneli.

## 0.8 uygulaması

- 100 ödül SVG’si yeniden çizildi: 20 gövde mimarisi × 5 yapısal konfigürasyon. Ana geometri hashleri 100 farklı; boya/dekor üzerinden doğrulama değil. Kaynak `tools/build_campaign_assets.py`. İlk üç gemi ve 0.7 düşmanları korunur.
- `signature_arsenal.gd`: 10 fiziksel yayıcı × 10 etki = 100 eşleşme. Her ödül gövdesine bir eşleşme. `hybrid` kayıt anahtarı geriye uyum için kullanılır; başlık/atış/etki gövdeye göre değişir. Gemi ödülünde yeni gövde seçilince özel silah otomatik takılır. Üç gövdeye özel çekirdek kademesi, farklı mineral tarifleri, kaybolmayan kayıt.
- Yeni özel silah ilk kullanımda mevcut en iyi kalibrasyonu alır; geri dönülen gövde eski bankasını korur. Kaynak dizilerini açıkça duplicate et: yüzeysel Resource.duplicate packed array paylaşımı, şarjlı bir silahın diğerlerini etkilemesine yol açmıştı; düzeltildi ve test eklendi.
- `Armory`: 120 güç / 100 hız. İlk30/24 aynı; kalanları son galaksiye yayar. Her galakside yeni temel araştırma var. G50/G80/G110 ek aile özellikleri; reaktör/refit sürer. Geç maliyet çarpanı +%1,6/kademe, boss ek araştırma can ölçeği ×1–×3; asteroid karekökü. Toplu Kalibrasyon bireysel alımlarla aynı bedeli öder, karşılanamazsa atomik başarısızlık.
- `CampaignStory.ARCS`: on ayrı açılış/keşif/sonuç. G5/15… keşif, G10/20… sonuç + Dünya cevabı. İlk bölüm açılışı üçüncü giriş sayfasına bağlı. Son bölümün sonucu resimli finale kaydedilir. İlk iki galaksi olayları da korunur.
- Dünya/Sefer hangar ekranı; galaksi başına bir ücretli yardım. Bölümde üç gönderi başarılı Meridyen sonucu; az/hiç gönderi farklı sonuç. Kapsül/konvoy/röle sayıları gerçek görev kayıtlarından gelir. Hikâye ilerlemesi yan görevde kilitlenmez.
- Bölgeler `Scenario.region`: enkaz kapıları/pusu (ilk galakside stage3’ten), ön uyarılı pulsar, birbirini koruyan ve öncüsü düşünce dağılan sürü, maden çalan kartel+refakatçi, koloni kurtarma/koruma, fırtına. Bölge aileleri 100 galaksi boyunca döner; 100 ayrı el yapımı mekanik seti yoktur.
- Kuşak öncesi resimli uyarı oyun dururken gösterilir. Onaydan sonra ateşsiz/hasarlı kuşak başlar. Uyarıda da manuel kayıt var.
- Kayıt şema5: özel çekirdek bankası ve hikâye sonuçları; şema4 görev türleri eski görev tablosuna göre taşınır. Manuel/aktif ayrımı, kredi, Game Over kuralları korunur.

## Deneme ve kanıt

- `denge-deneme.command`: hilesiz gerçek kaynak ekonomisi; `user://galaxy_miner_balance08`, ayrı kalıcı sefer. Normal kampanyaya veya test profiline dokunmaz.
- `hileli-deneme.command`: `user://galaxy_miner_test`, F2. 0.8 başlık; özel silah en sonda. G10/Stage10/Galaksi Sonu bölüm sonucunu gösterir. Kuşak düğmesi ölümsüzlüğü kapatır.
- Otomatik testler `godot/tests/.tmp`; native önizlemeler `artifacts/godot-08-*`; bunlar Git’e girmez. `tools/preview_revision08.gd` ilk100 filo atlası ve yeni ekranları çeker; telefon için `-- --phone-preview`.
- Godot testleri: çekirdek40, kampanya52, eski revizyon47, test paneli45, revizyon07=54, revizyon08=138, mobil122: toplam498; dört PCM dosya testi.
- Ekonomik model: 20.000 gerçek asteroid örneği, 18 senaryo ×1.000 adım, 1.800 galaksi kontrol noktası. Üç tohum, üç toplama/hasar profili, eski gemi/ödül filosu. Tümünde güç/hız birlikte ilk kez G100; öngörülen boss aralığı yaklaşık18,4–50,6sn. Hareket, gerçek ölüm ve insan davranışı modellenmedi; garanti değildir.
- Canlı atış: 200 menzil durumu, sıfır çalışmayan gövde; tepe127/200 mermi, uygun mesafede en düşük çıktı yaklaşık%69,7. Kor Alevi kısa menzil; 700’de sıfır hasar tasarım gereği. Gerçek iPhone performansı henüz değil.

## Korunacaklar / sonraki adım

`lb/music` kaynağı `d0a7040` commitinden gelen 10 WAV değiştirilmedi. Manifest `assets/audio/music_sources.json`, üretici koruması ve PCM testleri korunmalı. Eski web prototipi arşivdir.

Gerçek ilk15–30 dakika ve kaynak/hasar/ölüm oranı oyuncuyla ölçülmeli. 67–80 saat önceki/nominal rota modelidir; yeni potansiyel Pulse+füze hesabı da yaklaşık67,4–80,3saat; okuma/ölüm/isabet hatası hariç. Tüm kampanya insan tarafından bitirilmedi. 100 el yapımı hikâye galaksisi, iki kişilik mod ve bulut kayıt tamamlanmış değildir. iPhone paketi cihaza kuruldu; tüm oynanış/performans henüz onaylanmadı.

## 0.8.1 son dalga düzeltmesi

Kullanıcı süre dolunca ekrandaki gemi/asteroidler kaybolarak sonraki bölüme geçilmesin istedi. `FlightWorld.clearing_field`, `field_clear`, `finish_transition_if_clear`: düzenli spawn durur; canlı tehditler, asteroid parçaları, düşman atışları ve tehlikeler temizlenene/çıkana kadar ilerleme bekler. Kuşakta son kayalar kendileri çıkar. Boss yenilgisi `defeated_boss` ile bekletilir; korumalar/atışlar bitince gerçek zafer sinyali ve kaçış başlar. Bu durum dünya kaydına eklenmiştir; RunState şema5 kalır, eski dünya kayıtları varsayılan boş değerle yüklenir. `spawn_boss` artık canlı nesneleri silmez.

HUD ‘Son dalga temizleniyor’. Kendi atışları, maden ve dost görev nesneleri bloklamaz. Yeni `tests/test_wave_cleanup.gd` 23 kontrol; mevcut498 de geçer. Test konsolundaki explicit hızlı ilerleme tehdidi temizleyen test yardımcısını kullanır; normal oyuna kanca yok. Native pencere başlıkları0.8.1, denge kaydı aynı `galaxy_miner_balance08`; oyuncunun deneme seferi korunur. Süre modeline temizliğin ek beklemesi dahil değildir.

## 0.9 — Kaptanlar (2 Kasım 2026)

`REVISION_09_TR.md` güncel kapsam. `BossRoster`:100 kaptan adı/portresi/gövdesi, 10 atış ×10 sistem. Özgün SVG üreticisi `tools/build_boss_roster.py`, 20 portre türü ×5 kişisel görünüm ve10 gövde ×10 yapı. Çalışma önbellekleri6’şar. `BossArsenal`:sınırlı homing/split/brake/curve/delay özellikleri;160 mermi/4 tehlike sınırı. Şarjlı atış/ışınlar boss yenilince iptal olur; uçanlar temizlik kuralıyla biter.

İlk9 stage boss ateş topu çıkarmaz:hasarlı gövde,duman,ark ve kaçış. `defeated_boss.retreating` saklanır ve beklerken çizilir. Yalnızca stage10 tam patlar. Stage başına mevcut can/hasar eğrisi korunur. Gemilerin100 yeni gösterim adı `fleet_names.gd`; `relic_NNN` kayıt kimlikleri sabit. Asteroidlerde çarpışmasız0,7–2,3px kırıntı/toz;450 efekt sınırı ve ayrı fx RNG.

Yeni120 +önceki521=641 oyun kontrolü;4 PCM testi.100 öfkeli boss temizliği:0 hata,tepe66/160mermi,8,05sn üst temizlenme. Native desktop/phone görüntüleri `artifacts/godot-09-*`. iOS preset PCK’sinde200 görsel ve son galaksi sahnesi çalıştı;test araçları dışarıda. Bu iPhone uygulaması değil. Xcode27.1/iOS SDK27.1 var;Godot4.7.2 export şablonları yok,Team ID boş,imza/cihaz kurulumu/test bekliyor. `IOS_BUILD_TR.md` güncellendi.


## İlk fiziksel iPhone kurulumu — 2 Kasım 2026

Resmi 4.7.2.stable iOS şablonu kuruldu (yalnız iOS dosyaları, HTTPS kaynak + ZIP CRC doğrulaması). `project.godot` ETC2/ASTC içe aktarma açık olmalı; aksi hâlde CLI iOS dışa aktarma boş hata verir. Xcode27.1 / SDK27.1 ile Debug 0.9.0/build7 derleme ve imza kontrolü geçti. `godot/exports/iphone09/GalaxyMiner.xcodeproj` ve DerivedData altındaki191,6MB app Git dışında. Fiziksel iPhone Air / iOS26.6.2 USB üzerinden bağlı; geliştirici modu zaten açıktı. `devicectl` kurulum ve başlatma başarılı, GalaxyMiner süreci çalışıyor. İlk görsel/kontrol oyuncu onayı bekleniyor; kapsamlı cihaz performansı ölçülmedi. Telefon hilesiz normal kampanya; Mac’ten bağımsız kayıt. Kişisel Team ID yalnız geçici export ayarında kullanıldı; tracked preset boş, cihaz/hesap bilgilerini commit etme. Mobil122 test yeniden geçti. Günlükler `/tmp/gm-ios-{export,build,install,run}.log`.


## Mobil0.10 — 2 Kasım2026

Sol/sağ uçuş dokunuşu ve fare hareketi açık; ilk parmak sahibi korunur. Bildirim/kaptan arka panelleri kaldırıldı, kısa başlık üstte, hangar mesajı ilk satırda ve bütün notification Controls mouse_ignore. `HapticFeedback` world.tactile sinyaline bağlı;48/78/120ms, aynı karede öncelik+soğuma, focus/pause kuyruğu temizler. `ParallaxField`0,20/0,85/2,10 derinlik ve üstel gemi takibi; oyun RNG’sinden ayrı24toz izi. Pause Titreşim/Derinlik tercihi `preferences.sav` içinde, kayıt şeması aynı.675Godot+4PCM geçti, native telefon görselleri artifacts/godot-10-*. iOS0.10.0/b8 Xcode/imza geçip fiziksel iPhone’a üzerine kuruldu/başlatıldı; log/tmp/gm10-ios-run.log. Android143.782.888bayt debugAPK, ARMv7/ARM64,API24/target36,GLES3,yalnızVIBRATE;v2/v3,16KB,CRC doğrulandı, Android gerçek cihaz testi yok. SDK/JDK artifacts/toolchain ve Godot şablonları yerelde; SDK lisansını kullanıcı açıkça kabul etti. `.gdignore` exports altında zorunlu: üretilen app/Xcode dosyaları mobil kaynaklara girmesin. Kişisel imza/cihaz kimliklerini, SDK’yı ve keystore’u commit etme. APK GitHub Release eki; kaynak branch codex/yeni-ufuk-06. Ayrıntı REVISION_10_TR/ANDROID_BUILD_TR/IOS_BUILD_TR.


## 0.11 — Uzman Filo / 2 Kasım2026

`REVISION_11_TR.md`, `BALANCE_11_TR.md` güncel. `ShipDoctrine`103gövdeyi3aileye ayırır: Scout motor50/kalkan36/reaktör220/ray4; Guard30/50/201/3; Assault36/30/250/6. Ravager×1,18taban ateş artık ödül gövdesinde korunur. Guard refit+6,5, diğer+5; eski schema<6Guard can yüzdesi aktarılır. Araştırma filo genelinde kalır, etkin değer gövde sınırına göre hesaplanır. Yeni engine_level şema6; hangar Manevra sekmesi, eski Hız adı Atış. Devam düğmesi kayıtlı gövdeyi adlandırır. İlave yönler G60/90/115, hasar normalizasyonu ve dar yay; özel çekirdek3yön.200shot per-appendcap.

Built-in imagegen ile iki1536×1024RGBA saydam görüntü, `assets/backgrounds/parallax` ve tam istemler aynı dizininGENERATED_ASSETS.md dosyasında. Gezegen orta1,2katman; enkaz yakın3katman, ileri kayma5kat hızlı; uzak.18. Büyük objelerde tamamen ekran dışı wrap. Depth tercihi korunur. NativeQA artifacts/godot-11-*.png.

820Godot+4PCM geçti.54ekonomi senaryosu/54.000stage/5.400checkpoint:repairshortfall0,nominalboss16,9–55,3sn,52/54G120H100ilkgalaksi100,2temkinliG120H99.60sustainedfire senaryosu:min%94,9nominal,tepe80/200. Son Guard gövde ayarı ateşi değiştirmedi. İnsan80saat veya mobilFPS testi iddiası yok. Araçlar audit_campaign.gd/audit_fleet_fire.gd;hamçıktılar tests/.tmp/economy11. build9 iPhone ve APK üretildi; Android fiziksel test yok. SDK/imza gizlileri Git dışında. Kaynak branch aynı, APK Release eki, mağaza/TestFlight değil.
