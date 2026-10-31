# Galaxy Miner 0.5 — Uzun kampanya

Kampanya 100 galaksi, her galakside 10 stage ve her stage'de üç bakım durağı içerir. Toplam 1.000 stage, 3.000 bakım durağı ve 4.000 uçuş ayağı vardır. İçerik, belirlenmiş kurallar ve sabit tohumlarla üretilir; aynı kaydı yükleyerek rastgele farklı bir saha veya yeni ganimet elde edilmez.

## Bir stage

1. Maden Kuşağı → Yankı İstasyonu.
2. Enkaz Koridoru → Atlas Bakım Gemisi.
3. Savunma Hattı → Ufuk İkmal Noktası.
4. Kısa boss yaklaşımı → galaksinin boss karakteri.

Uçuş süreleri galaksi ve stage'e göre küçük değişimler gösterir. İlk stage'in boss öncesi uçuşları toplam 138 saniyedir; bakım ekranında süre işlemez. Kayıtlar her bakımda ve stage geçişinde güvenli nokta oluşturur. Kampanyanın bütün uçuş ayaklarının toplamı 43,8 saattir; boss, bakım, duraklatma ve yeniden denemeler buna eklenir.

## Tekrarlanan rakip

Her galaksinin sabit bir boss kimliği, portresi, rengi ve saldırı ailesi vardır. On stage boyunca aynı karakterle karşılaşılır. İlk dokuz zaferde rakip hasarlı gemisiyle kaçar ve yeni bir replik söyler; onuncuda tamamen yok edilir. Giriş tehditleri, kaçış replikleri, öfke evresi ve takviye dronlar bulunur. Saldırı aileleri hedefli yelpaze, tarama, boşluklu halka, çift kanat ve hızlı avcı salvolarıdır.

100 karakter kimliği ve gemi ödülü kurallarla çeşitlendirilir. Bunlar şu an beş boss saldırı ailesi, altı uzay paleti ve parametrik gövde ailelerini kullanır. 100 galaksinin tamamı için ayrı el yapımı sanat, senaryo, müzik veya karşılaşma tasarlanmış değildir; içerik çeşitliliği ve gerçek oyuncu dengesi sonraki turlarda büyütülecek.

## Galaksi zaferi ve filo

Her galaksi sonunda `relic_001`–`relic_100` arasında yeni bir gövde filoya eklenir. Ödül yalnızca bir kez açılır. Galaksi geçişinde mevcut gemiyle veya yeni gövdeyle devam seçilir. Ana/yan silah, füze, magnet ve refit seviyeleri taşınır; gövde/kalkan doldurulur. Eski gemilere yatırım yapmak mümkündür.

Ödül gövdeleri **Prizma** ailesini açar: aynı atışta gerçek bir Plasma küresi ve delici Laser üretir. Bu, bağımsız bütün Plasma/Magma/Microwave ailelerinin tamamlandığı anlamına gelmez; onlar hâlâ sonraki içeriktir.

Ana menüdeki **Filo / Gemiler** açılan gövdeleri gösterir ve yeni sefer için seçim sunar. Yeni sefer mevcut aktif kaydı değiştireceği için onay ekranı gösterilir. Açılan gövdeler ve kalıcı stage eşikleri korunur. Aktif kampanyaya dönmek için **Kayıttan Devam** kullanılır.

100. galaksinin 10. boss'u son ödülü ve insanlığın yeni yurduna ulaştığı bitiş ekranını açar. Kampanya 101. galaksiye taşmaz.

## Donanım ve denge

Hangar sekmeleri **Silahlar / Destek / Bakım / Refit**:

- Magnet: beş kademe, kademe başına +35 çekim alanı. Madenleri daha uzaktan çektiği gerçek uçuş mantığında test edilir.
- Reaktör: bütün ana/yan atışları ve füzeleri güçlendirir. Galaksi ilerlemesine bağlı sınırlı kademeler kullanır.
- Gövde refiti: +5 azami gövde; başlangıç gövdeleriyle daha ileriye dayanma seçeneği.
- Ana silah ve füze ilerlemesi stage'e bağlandı; ilk üç durakta üst seviye donanıma sıçrama engellendi.

Sayılar ve modelin sınırları [denge notunda](./BALANCE_TR.md). Nihai denge henüz tamamlanmış sayılmaz.

## Ses ve efekt

Pulse ve patlamalar 44,1 kHz stereo olarak yeniden sentezlendi. Farklı boyutlarda patlama varyantları, daha yumuşak transient ve bas gövdesi kullanılır. Silah/patlama/arayüz sesleri ayrı ses havuzlarında çalar; ana çıkış sınırlayıcısı taşmaları kontrol eder. Aynı anda patlama/parçacık sayıları sınırlıdır. Müzik ve önceki Laser sesi korunur.

Yeni alev dokusu [üretim notunda](./assets/fx/GENERATED_ASSET.md) kaydedilen built-in image_gen istemiyle oluşturuldu. Oyun, dokuyu büyüme, dönüş, solma, duman, şok halkası ve saçılan parçalarla canlandırır. Ses kaynakları `tools/build_sound_fx.py`, gövdeler `tools/build_campaign_assets.py` ile tekrar üretilebilir. Alev PNG'si bağımsız bir kaynak varlıktır.

Ses sınırlayıcısı Godot'un [AudioEffectHardLimiter](https://docs.godotengine.org/en/stable/classes/class_audioeffecthardlimiter.html) arayüzünü kullanır. Yeni efektlerin tını değerlendirmesi dinleme ve oyuncu geri bildirimi gerektirir.

## Hızlı deneme

- `play-godot.command`: asıl kampanya ve asıl kayıtlar.
- `preview-iphone.command`: ayrı kayıtlarla telefon hangarı.
- `boss-deneme.command`: ilk galaksinin 10. boss'u; ayrı deneme kayıtları ve o stage'e uygun örnek donanım. Galaksi ödülünü uzun kampanyayı oynamadan incelemek içindir; asıl filoya ödül eklemez.

Denemeler `godot/tests/.tmp` altında tutulur. 0.3/0.4 kayıtları yeni biçime geçerken mevcut maden, ödenmiş donanım ve gövde korunur. Eski kısa galaksi zaferi uzun kampanyada sonraki stage'e aktarılır. Fiziksel iPhone kurulumu ve doğrulaması henüz yapılmadı.
