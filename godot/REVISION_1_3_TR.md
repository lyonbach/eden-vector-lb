# Galaxy Miner 1.3 — Akış ve denge testi

1.3.0/build17 bilgisayar denemesidir. Tek test başlatıcısı kökte **GalaxyMiner-Test.command**. Normal oyunu **play-godot.command** açar. Önceki 1.2 kaynakları ayrı dalda ve `artifacts/backups/GalaxyMiner-1.2.0-before-flow-2026-11-10.zip` arşivinde korunur. Eski test kayıtları silinmez. Fiziksel telefona bu sürüm kurulmadı.

## Görevlerin dağılımı

Görevler oyunun tamamında yalnız birer tane değildir. Her galakside stage2,5,8'in ikinci durağında yüzey/mağara/kurtarma üçlüsü farklı sırayla sürer. Her beşinci galaksi, stage4 ve7'de ek bir yüzey ve ek bir mağara sunar. Toplam **120 yüzey, 120 mağara, 100 kurtarma**; Dünya'nın ücretli sondaları ayrıca vardır. Bu40 yeni rota isteğe bağlıdır. Harita, tamamlama anahtarı ve ödül tekildir; tekrar giriş ödül çoğaltmaz. Uzun görevlerin normal hurda sınırı korunur.

## Boss düzenlemesi

Maksimum donanımla ilk galaksinin bossunu denemek normal yükseltme akışını temsil etmez. Önce gerçek son galaksiyi, aynı koşullarda başlangıç gemileri/ana silahlar ve bir ödül gemisiyle ölçtük. Hareketli bossu dikey izleyen, hasar almayan bir ateş denetiminde 16 düzen yaklaşık27,0–63,2 saniye sürdü. Yeni değerler31,5–74,0 saniye. Bu, insan kazanma oranı veya normal hasar altında süre değildir.

İlk iki galakside can aynı kalır. Sonraki ilerlemede can çarpanı yavaşça en çok%6 artar. Son galaksinin son bossu ayrıca%10 alır; en büyük toplam artış%16,6'dır. Böylece galaksi geçişinde can düşmez.

İleri stagelerin ikinci/üçüncü fazında ateş aralıkları kontrollü kısalır. Son stage üçüncü fazında aralıklı, gecikmeli bir bölünmüş salvo gelir; ortada kaçış boşluğu vardır. Son stage faz değişimlerinde1,25 saniye uyarılı bir ışınım şeridi eklenir. Mermi sınırı160 ve son tehditleri temizleme kuralı korunur. Bossları yalnız daha uzun can çubuklarına çevirmek hedeflenmedi.

## Gezegen ve enkaz derinliği

Uzak orbital enkaz önce çizilir; gezegen onu örter. Enkazın görünür genişliği gezegen görselinin%28'iyle sınırlıdır ve daha yavaş paralaks katmanındadır. Önceki dev enkaz ölçeği kaldırıldı. Bu ilişki100 galakside rota boyunca sayısal olarak, seçilmiş galaksilerde native çizimle denetlenir.

## Tek ve sade test modu

**GalaxyMiner-Test.command** → **F2** yardım/başlatma/kayıt, **F6** veya **GEÇ** düğmesi ilerletme.

- Uçuşta F6, sadece kalan uçuşu tahmini ortalama maden ve gövde aşınmasıyla tamamlar; gerçek hangarda durur.
- Hangarda F6 sonraki uçuşu bu yöntemle tamamlar. Yükseltme/tamir kararlarını oyuncu verir. Otomatik güçlendirme, ücretsiz tamir, sonsuz mineral ve ölümsüzlük yoktur.
- Hikâyede F6 bir sayfa ilerler. Stage sonunda sonraki akışa geçer. Galaksi sonundaki gemi seçimini oyuncu yapar.
- Yan görevde normal sonuç/ödül sistemi kullanılır; deterministik modelde başarı varsayımı%65'tir. Harcanmış kargo geri verilmez. Kuşak maden üretmez.
- F6'ya basmadan aynı seferi normal oynayabilirsin. Oynanmış kısımdaki kazanç korunur; yalnız kalan bölüm modellenir.
- Kaydet/yükle, kesirli maden bakiyesini ve işlenmiş uçuşları korur. Aynı uçuşun ödülü tekrar çağrıyla çoğaltılamaz. Yeni gemi kaybı/yerine gemi alımı yeni deneme anahtarı kullanır.
- Çok zayıf donanımda boss tahmini3 dakikayı geçiyorsa hızlı başarı verilmez; oyun duraklar. Normal savaşabilir veya önceki kayıttan düzenini geliştirebilirsin.

Kayıt alanı `user://galaxy_miner_flow13_test`. Asıl sefer ve önceki test profilleri değişmez. Eski altı test başlatıcısı ve üç eski oturum girişi kaldırıldı. Eski panel yalnız geçmiş regresyonları çalıştırmak için `tests/fixtures` altındadır; kullanıcıya açılan bir mod veya paket parçası değildir.

## Ortalama hesabı ve sınırları

Başlangıçta canlı asteroid/ganimet kodundan4.096 normal örnek alınır; parçalanan kayalar da dahildir. Kalan süre, canlı üretim aralıkları, alandaki nesneler, eldeki madenler ve mevcut silah gücü kullanılır. Üretim hızları canlı oyunla ortak `EncounterRates` kaynağındadır. Varsayım en çok%55 yok etme ve%60 toplamadır. Düşük ateş gücü daha az damar açar. Nadir isimli bonuslar/Nova/keşifler otomatik üretilmez. Normal görev ve boss ödülleri kendi akışından geçer.

Net gövde aşınması da modellenir; tamir bedeli normal oyundaki minerallerle ödenir. Bu bir otopilot veya oyuncunun refleks/nişan/kaçınmasını ölçen bot değildir. F6, kaynak ve yükseltme kararlarını hızlı incelemek içindir; boss zorluğu normal oynanarak değerlendirilmelidir.

Aynı yok etme/toplama varsayımlarıyla18 rotada32'şer gerçek üretim sahnesi (576 örnek) referans alındı. Toplam referans/tahmin oranları Ferrit0,941; Kristal0,922; İridyum1,010; Kobalt1,116. Nadir madenler ve tek bir uçuş daha değişkendir. Bunlar kesin oyuncu kazancı değildir.

36 farklı gemi/filo/zorluk/yükseltme önceliği projeksiyonu100 galaksiye ulaşabildi. Bu model bir silah ailesi ve yan donanım geliştirir; kalan stok diğer silah düzenleri ve keşif araştırmalarına ayrılabilir. Sonuçlar gerçek oyuncu akışını veya bütün araştırmaları aynı anda satın alabilmeyi kanıtlamaz. Ana ekonomi ayrıca mevcut162 senaryolu modelle izlenir. Yeni hızlı denemede manuel kazanç ve F6 tahmini karşılaştırılmalıdır.

## Doğrulama

`artifacts/flow13/regression.json`: geçmiş oyun/UI/kayıt testleri ve yeni F6 işlevsel kontrolleri. `artifacts/FLOW_13_CHECKLIST.md`: kabul listesi. `artifacts/flow13/campaign-model.json`, `loot-reference.json`: varsayımlı ekonomi denetimleri. Boss kontrolleri300 temizlik ve300 yeni üçüncü faz düzenini kapsar; yeni fazda en yüksek mermi sayısı74/160 oldu. Masaüstü ve telefon oranındaki menü/katman görselleri ayrı klasörlerdedir.

Normal paket test araçlarını ve regresyon fixture'larını içermez. Bu tur bilgisayar sürümünü teslim eder; fiziksel iPhone/Android oynanışı ve performansı ayrıca doğrulanmalıdır.
