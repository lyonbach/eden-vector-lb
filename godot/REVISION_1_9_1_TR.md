# Galaxy Miner 1.9.1 · Alien gemiler, dev asteroidler ve siluete uyan isabetler

22 Kasım 2026 · `codex/alien-hulls-1-9-1` · 1.9.1 / build 36.

## Düşmanların görünümü ve boyutu

Altı normal ve üç Dyson düşman gövdesi yeniden üretildi. Kanopi, perçinli insan panelleri ve uçak kanatları yerine kıvrımlı kabuklar, büyümüş biyoseramik yüzeyler, farklı boşluklar ve gömülü enerji yapıları kullanılır. Her aile ayrı bir siluet ve malzeme taşır. Normal ve Dyson düşman gemileri önceki sürüme göre %20 daha büyüktür. Oyuncu ve boss görsel ölçekleri değiştirilmedi.

Düşman temas yarıçapı büyümeyle birlikte ayarlanır. Eski kayıtlı düşmanlar yüklenince bir kez güncellenir; tekrar kaydetmek büyümeyi katlamaz. Yeni alien gövdelerin kavisli boşlukları da mermi/füze isabetinde hesaba katılır. Görünürde boş olan bir yere atış yapmak isabet sayılmaz.

Dokuz alien ve üç dev asteroid görseli yerleşik **image_gen** ile ayrı ayrı üretildi. Teknik boyutlandırma/alfa boşluğunu kırpma/WebP kodlaması dışında görsellere müdahale edilmedi. Yeni 12 kaynak görsel toplam yaklaşık 1,66 MB. Son istemler, dosya ölçüleri ve SHA-256 değerleri: `assets/revision191/art_briefs_v1.json`.

## Geçitte iki dev asteroid

Yeni geçitler tam asteroid görsellerinden oluşur: büyük kütlelerin önemli kısmı ekranın üstünde ve altında kalır, yalnızca aralarından geçerken gördüğümüz yüzeyler görünür. Üç farklı jeoloji, küçük açısal değişimler ve şaşırtmalı konumlar tekrar hissini azaltır. Açıklık önceki hareketli aralık düzenini korur; duvar/sütun çizimi kullanılmaz.

Çarpışma dış hatları aynı görsellerin alfa siluetlerinden çıkarılır ve çizimle aynı dönüşüm kullanılır. Büyük kütleler yok edilemez. Son görünen kenar çıkmadan geçit temizlenmiş sayılmaz; yaşam süresi ve ekran dışına çıkış hesabı buna göre uzatıldı. Eski kayıtların zaten ekranda bulunan eski tip geçitleri eski geometrileriyle tamamlanır, yeni geçitler asteroid çiftidir. Uyarı ve bölge açıklamaları altı dilde güncellendi.

## 103 gemi için ayrı isabet alanı

Önceki hesap oyuncuyu merkezde yaklaşık 16–17 piksellik bir daire olarak görüyordu. Geniş kanatlar bu dairenin dışında kalıyordu. Artık her insan gemisinin güncel görselinden çıkarılmış kendi konturu var; yaklaşık 6 piksellik kaynak görsel payı, oyunda yaklaşık 1 piksel kenar toleransı bırakır. Egzoz parıltısı ve saydam alanlar gövde değildir. Bazı gemilerin kapalı gövde boşlukları ayrıca çıkarılır.

Gemi yatarken alan da aynı açıyla yatar. Hızlı hareketlerde önceki ve sonraki konum arasında tarama yapıldığı için mermiler bir fizik adımında kanadın üzerinden atlayamaz. Asteroid, düşman mermisi, hızlı enkaz, pulsar, yeni dev asteroid geçidi ve keşif zemini/tavanı bu geometriyi dikkate alır. Büyük cisimlere karşı süpürülen gövdenin dış zarfı kullanılır; piksel hassasiyetinde fizik motoru değildir.

Tüm konturlar geliştirme sırasında hesaplanıp küçük bir yerel kaynakta saklanır. Oyun sırasında resim/piksel taraması yapılmaz. Önce uzaklık ve sınırlayıcı kutu denetlenir; yalnızca yakın adaylarda kontur kenarları incelenir. Oyuncu konturları en fazla 132 köşe içerir. Her karede resim yüklemek veya 103 ayrı fizik sahnesi oluşturmak gerekmez.

Hasar miktarı, hasar sonrası 0,85 saniyelik koruma, kalkan/zırh değerleri, silah gücü ve geliştirme maliyetleri değiştirilmedi. Görünür kanatlar artık isabet alacağı için geniş gemiler eski merkez dairesi kadar dar bir hedef değildir.

## Füze fırlatma sesi

Kısa, çiğ tıslamanın yerine fırlatma basıncı ve ardından sönümlenen bir motor/itki geçişi kullanılır. İki küçük varyasyon 0,54 ve 0,565 saniyedir. Onaylı orta patlama örneklerinden alınan düşük gövdeli kısa geçiş, bant sınırlı hava/itki katmanıyla birleştirildi. Mevcut füze çarpma/patlama sesleri ve müzikler değiştirilmedi.

Kaynak WAV'lar kısa mono dosyalardır; oyun paketinde QOA biçiminde sıkıştırılır ve mevcut silah ses havuzunu kullanır. Yeni sesler orijinal dosyaları silmeden ayrı isimlerle saklanır.

## Doğrulama ve sınırlar

- Yeni siluet/gerçek savaş/regresyon testi bilgisayarda ve telefon önizlemesinde ayrı ayrı **1.315 başarılı, 0 başarısız**.
- 103 geminin görsellerine karşı bağımsız alfa örneklemesi: 13.536 sağlam iç örneğin 13.535'i kapsanır; 28.901 güvenli boş örnekte yanlış isabet sıfırdır. Dokuz yeni alien gövdede örneklenen boşluklar da yanlış isabet üretmez. Bu sonuçlar örneklenmiş noktalara aittir; her piksel için mutlak kusursuzluk iddiası değildir.
- Gerçek düşman mermisi ve asteroidle örnek kanat isabetleri, yatış açısı, hızlı tarama, eski düşman kayıtlarının tek seferlik büyümesi, 103 geminin açık dev asteroid aralığından geçebilmesi ve zemin tepkisi kontrol edildi.
- Yakın aday içeren 5.000 sorguluk örnekte tek gövde sorgusu ortalama yaklaşık 14 mikrosaniye sürdü. Bu Mac'in grafik penceresinde, yoğun sahnedeki 240 ısınmış karede bilgisayar %95 kare süresi yaklaşık 11,5 ms; telefon önizlemesinde yaklaşık 12,4 ms. Telefon görünümü ölçümünde gerçek simülasyon 5 saniye ilerledi. Bunlar fiziksel telefon ölçümü değildir.
- Keşif, kayıt, dil, ekipman, ekonomi/akış, dokunmatik kontrol ve savaş dahil mevcut 16 regresyon grubunda başarısız sıfır. Ortalama keşif maden bütçesi ve standart geliştirme maliyetleri korunur.
- Gerçek Godot SFX mikserinde yeni iki fırlatma varyantı: **8 başarılı, 0 başarısız**. Tepe seviyeleri yaklaşık 0,23 ve 0,20; kırpılma yoktur. Ses tınısının beğenisi dinleme geri bildirimiyle değerlendirilir.

Kaynak kontrolleri: `tests/test_hulls191.gd`. Kontur üretimi: `tools/bake_hulls191.gd` (alienler için `-- --aliens`), `tools/bake_passage191.gd`. Görsel/akıcılık incelemesi: `tools/verify_flight191.gd`; gösterilen yeşil/turuncu çarpışma çizgileri yalnızca bu geliştirme aracındadır. Oyuncu sürümünde görünmez. Yeni sesin mikser kaydı: `tools/verify_missile191.gd`. Tüm araçlar kendi test alanını kullanır ve mobil paketlerden çıkarılır.

## Sürümler ve geri dönüş

Normal oyun ve mevcut F6 hızlı ilerleme başlatıcıları aynı 1.9.1 kodunu kullanır. Önceki `codex/flight-depth-1-9-0` dalı ve 1.9.0 paketleri korunur. Oyuncu kayıt şeması değiştirilmedi.

## Mobil paket sonucu

Android ve iPhone paketlerinde ayrı ayrı **857 başarılı, 0 başarısız** içerik kontrolü tamamlandı. Yeni alien/dev asteroid görselleri, tüm siluet verileri, yeni QOA fırlatma sesleri, altı dil ve mevcut sinematik/müzik kaynakları yüklenir. Paket kontrolü `tools/verify_pack191.gd` ile tekrarlanabilir.

Android APK: `exports/android/GalaxyMiner-1.9.1-test.apk`, versionCode36; v2/v3 imzaları geçerli. Fiziksel Android cihazda test edilmedi. iPhone 1.9.1/build36 derlendi, imzası doğrulandı ve uygulama içindeki PCK'nin kontrol edilen paketle SHA-256 eşliği doğrulandı. Telefon güncellendi ve uygulama başlatıldı. Kurulum öncesi ve uygulama açılmadan sonraki **16** profil/kayıt dosyası SHA-256 üzerinden birebir aynıdır. Yerel yedekler `artifacts/backups` altında saklanır.
