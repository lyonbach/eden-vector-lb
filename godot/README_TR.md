**1.2 — Dünyalar / bilgisayar denemesi:** `kesif-deneme.command` → F2. 12 mekân ailesi, 100 galaksiye yayılan uzun görevler, açıklamalı hedefler, yeni kalıcı donanımlar ve farklı patlamalar. [Sürüm ve test rehberi](REVISION_1_2_TR.md). Önceki 1.1 kaynakları ve 1.0.4 telefon paketleri korunur.

**1.1 bilgisayar önizlemesi:** `kesif-deneme.command` / F2. [Keşif sürümü](REVISION_1_1_TR.md), [denge raporu](BALANCE_1_1_TR.md). Önceki 1.0.4 kaynak yedeği ve telefon paketi korunur.

# Galaxy Miner — Godot 1.0 / Son Sefer

Godot 4.7.2 / GDScript / Compatibility. **Asıl kampanya:** kökteki `play-godot.command`. **Ayrı deneme:** `yeni-surum-deneme.command`, resimli girişten başlar; oyuncu kayıtlarını değiştirmez. `boss-deneme.command` hızlı boss denemesi, `preview-iphone.command` ayrı telefon hangarıdır.

Düzenleyicide `project.godot` projesini açıp çalıştır. Mac başlatıcı gerekli kaynakları içe aktarır; tarayıcı veya web sunucusu gerekmez.

Hilesiz gerçek ekonomi denemesi: kökteki `denge-deneme.command`. Ayrı seferini saklar; F2 veya bedava kaynak yoktur. Denge varsayımları ve ölçümler: `BALANCE_FINAL_TR.md`.

## Kontroller

| Eylem | Kontrol |
|---|---|
| İvmeli hareket | WASD / oklar / sol veya sağ uçuş alanında sürükle |
| Ana, yan silah ve füze | Takılıysa otomatik; kuşakta hepsi kapalı |
| Nova | N / boşluk / sağ alt |
| Uçuş tamiri | R / sağ alt; kit + ferrit + kristal; 12 sn soğuma |
| Manuel sefer kaydı | Hangar / stage / galaksi sonunda SEFERİ KAYDET veya F5 |
| Duraklat | Esc / P |
| Tam ekran / görüntü | F11 / F12 |

## Bu sürüm

**1.0.2:** Rehber, sicil, hikâye ve uzun modül metninde yerel parmak kaydırma; masaüstünde sürükleme/tekerlek/trackpad. Üst panelin altındaki düğmeler dokunma alamaz. [Notlar](REVISION_1_0_2_TR.md), [paylaşım](../TEST_PAYLASIM_TR.md).

**1.0.1:** Yeni logo menü, uçuş amblemi ve açılış ekranında; iPhone/Android simgeleri ve Android temalı simgesi de aynı tasarımı kullanır. [Notlar](REVISION_1_0_1_TR.md).

**1.0:** Altı dil, yeni seferde üç zorluk, Kaptan Sicili ve 19 başarım. Gerçek başlangıç istatistikleri ve farklı ilk gemi siluetleri; boss can yüzdesi/hasarlı kaçış; stage boyunca ilerleyen manzara ve son arena; kısa anlaşılır rehber. [Sürüm notları](REVISION_FINAL_TR.md), [denge/test raporu](BALANCE_FINAL_TR.md). Android ve iPhone 1.0.3/build13. Kaynak dalı `codex/final-1-0`.

**0.11:** Uzak gökyüzü, orta halka gezegen ve hızlı yakın yörünge enkazı ayrı görüntü katmanlarıdır. Bütün 103 gövde İzci/Muhafız/Taarruz uzmanlığı taşır; motor/kalkan/reaktör ve temel atış sınırları farklıdır. Hangarda yeni **Manevra** sekmesi var; silah temposunun eski Hız sekmesi **Atış** oldu. Satın alınmış filo araştırması gemi değişiminde korunur; uygulanan kademe mevcut gövdenin sınırına bağlıdır. [Sürüm notları](./REVISION_11_TR.md), [denge ölçümleri](./BALANCE_11_TR.md).

**0.10:** İki taraftan sürükleme, küçük/dokunuş geçiren bildirimler, hasar ve büyük patlamalarda kısa titreşim, üç derinlikte parallax. Duraklatmada Titreşim/Derinlik tercihleri saklanır. İmzalı Android test APK’si üretildi; fiziksel Android testi henüz yok. [Android notları](./ANDROID_BUILD_TR.md).

**0.9:** Her galakside farklı kaptan portresi, boss gövdesi ve silah eşleşmesi; ilk dokuz stage’de hasarlı kaçış, onuncuda tam patlama. 100 ödül gemisine farklı, sayısız adlar ve asteroidlere küçük kozmetik taş kırıntıları eklendi. Kayıt kimlikleri ve son dalga beklemesi korunur.

**0.8.1 geçiş düzeltmesi:** Rota süresi dolunca yeni asteroid, gemi ve bölge tehlikesi gelişi durur. Kalan düşmanlar, asteroid parçaları, tehlikeler ve düşman atışları temizlenince durak/boss başlar. Boss yenilince de kalan tehditler bitmeden stage sonucu açılmaz. Kuşakta son kayaların ekrandan çıkması beklenir. Bu bekleme kayıt yüklenince korunur.

100 galaksi × 10 stage, stage başına üç durak ve tekrarlayan boss. Üç resimli giriş, resimli galaksi mesajları, lb/music dalından alınan on stereo müzik parçası, detaylı asteroidler ve beş araştırılmış nadir arşiv karşılaşması. Altı kozmik çevre, ivmeli manevra, hızlı enkaz ve iki yaratık ailesi. Galaksiler arası ateşsiz kuşak ve çıkışta ücretli bakım.

Pulse / Laser / Plasma / Magma / Microwave / Prizma: **120 güç ve 100 hız kademesi**. Çoklu atış G11/G23; seviyeler silah değişiminde korunur. Ödül gövdelerinin her birinde farklı bir özel silah eşleşmesi, üç çekirdek kademesi ve ayrı kayıt vardır. Yeni gövde mevcut kalibrasyonla başlar. Yan Pulse/Laser/Plasma ve güdümlü füze ayrı yuvalarda üçer kademe. Magnet, reaktör ve gövde refiti mevcut.

Hangar **Silahlar / Atış / Manevra / Modül / Destek / Bakım / Refit** olarak ayrılır. Füzeyi Destek sekmesinden tak/geliştir. Dört mineralin tarifleri farklıdır; kobalt nadirdir. Kalkanlar zayıflatıldı; tam dolum ve tüm onarımlar mineral ister. Ağır gövde hasarı geçici silah arızası doğurur; hangar onarımı giderir.

Ayrıntı: [sürüm notları](./REVISION_11_TR.md), [kampanya](./CAMPAIGN_TR.md), [denge](./BALANCE_11_TR.md), [asteroid kaynakları](./ASTEROIDS_TR.md). İmzalı 0.11.0/build9 iPhone’a güncellendi ve başlatıldı; cihaz turu: [iOS hazırlığı](./IOS_BUILD_TR.md).

## Kayıt ve kaynaklar

`user://galaxy_miner`: otomatik **active** oturumu, elle oluşturulan **manual** sefer kaydı ve profil. Oturum kaydı kapanınca kaldığın ekranı korur; ölümden geri dönmek için otomatik güvenli nokta oluşturmaz. Bölüm geçişinde **SEFERİ KAYDET / F5** kullan. Kayıt yüklemesi, kayıt anındaki kredileri ve kaynakları geri getirir. Eski 0.6 kontrol noktası elle yüklenebilir; kayıtlar şema6’ya uyarlanır.

Başlangıçta 3 yedek gemi kredisi var. Gemin kaybolunca filodan seçtiğin yedek gövdeyi 1 krediyle al; satın alınmış donanım korunur, taşınan madenlerin %25’i gider, yalnızca içinde bulunduğun uçuş yeniden başlar. Son yedek de kaybedilirse **Game Over**: son sefer kaydını yükle veya yeni sefere başla. Kurtarma görevi ve galaksi zaferi birer kredi kazandırır. `hileli-deneme.command` bütün bunları ayrı kayıtta denetmek içindir.

0.8, on hikâye bölümünün açılış/keşif/sonuç akışını ve gerçek Dünya yardım sonuçlarını tamamlar. Hangarda **Dünya / Sefer** ekranından mineral karşılığı yardım gönder. İlk iki galaksi olayları ve üç resimli final sürer. 100 galaksinin tamamı el yapımı içerik değildir; sonraki galaksiler kural tabanlı görev/çevre/boss aileleri kullanır.

Müzikler `lb/music` dalının `d0a7040` commitinden alındı. Orijinaller 48 kHz stereo PCM; menü/hangar/boss/kuşak ve altı sektör parçası var. Kaynak dosya kimlikleri `assets/audio/music_sources.json` içindedir. Varlık üreticisi bu kayıt varken yeni müzikleri eski sentezlerle değiştirmez.

Kod üretimi SVG/WAV dosyaları: `python3 godot/tools/build_assets.py`. Hikâye PNG’leri ve patlama görseli yerleşik imagegen ile üretildi; yeniden üretilmez. Tam istemler `assets/story/GENERATED_ASSETS.md`, `assets/fx/GENERATED_ASSET.md` ve `assets/backgrounds/GENERATED_ASSETS.md` içinde. Yeni düşman SVG’leri: `python3 godot/tools/build_combat_art.py`.

## Test

```sh
godot --headless --editor --path godot --import --quit
godot --headless --path godot --script res://tests/test_runner.gd
godot --headless --path godot --script res://tests/test_campaign.gd
godot --headless --path godot --script res://tests/test_revision.gd
godot --headless --path godot --script res://tests/test_mobile.gd -- --phone-preview
godot --headless --path godot --script res://tests/test_revision07.gd
godot --headless --path godot --script res://tests/test_revision08.gd
godot --headless --path godot --script res://tests/test_wave_cleanup.gd
godot --headless --path godot --script res://tests/test_revision09.gd
godot --headless --path godot --script res://tests/test_revision10.gd -- --phone-preview
godot --headless --path godot --script res://tests/test_revision11.gd -- --phone-preview
godot --headless --path godot --script res://tests/test_signature_return.gd -- --phone-preview
godot --headless --path godot --script res://tests/test_cheats.gd
python3 godot/tests/test_sound_assets.py
```

Testler kendi `tests/.tmp` dizinine yazar. 1.000 konumun nominal boss hesabı gerçek oyuncu testi değildir. İki kişilik mod, bulut kayıt ve her galaksiye el yapımı ayrı içerik sonraki kapsamdır.
