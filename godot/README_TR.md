# Galaxy Miner — Godot 0.6 / Yeni Ufuk

Godot 4.7.2 / GDScript / Compatibility. **Asıl kampanya:** kökteki `play-godot.command`. **Ayrı deneme:** `yeni-surum-deneme.command`, resimli girişten başlar; oyuncu kayıtlarını değiştirmez. `boss-deneme.command` hızlı boss denemesi, `preview-iphone.command` ayrı telefon hangarıdır.

Düzenleyicide `project.godot` projesini açıp çalıştır. Mac başlatıcı gerekli kaynakları içe aktarır; tarayıcı veya web sunucusu gerekmez.

## Kontroller

| Eylem | Kontrol |
|---|---|
| İvmeli hareket | WASD / oklar / sol uçuş alanında sürükle |
| Ana, yan silah ve füze | Takılıysa otomatik; kuşakta hepsi kapalı |
| Nova | N / boşluk / sağ alt |
| Uçuş tamiri | R / sağ alt; kit + ferrit + kristal; 12 sn soğuma |
| Duraklat | Esc / P |
| Tam ekran / görüntü | F11 / F12 |

## Bu sürüm

100 galaksi × 10 stage, stage başına üç durak ve tekrarlayan boss. Üç resimli giriş, resimli galaksi mesajları, lb/music dalından alınan on stereo müzik parçası, detaylı asteroidler ve beş araştırılmış nadir arşiv karşılaşması. Altı kozmik çevre, ivmeli manevra, hızlı enkaz ve iki yaratık ailesi. Galaksiler arası ateşsiz kuşak ve çıkışta ücretli bakım.

Pulse / Laser / Plasma / Magma / Microwave / Prizma: **30 güç ve 24 hız kademesi**. Çoklu atış G11/G23; seviyeler silah değişiminde korunur. Prizma ilgili ödül gövdesine özel kaydedilir. Yan Pulse/Laser/Plasma ve güdümlü füze ayrı yuvalarda üçer kademe. Magnet, reaktör ve gövde refiti mevcut.

Hangar **Silahlar / Atış Hızı / Destek / Bakım / Refit** olarak ayrılır. Füzeyi Destek sekmesinden tak/geliştir. Dört mineralin tarifleri farklıdır; kobalt nadirdir. Kalkanlar zayıflatıldı; tam dolum ve tüm onarımlar mineral ister. Ağır gövde hasarı geçici silah arızası doğurur; hangar onarımı giderir.

Ayrıntı: [sürüm notları](./REVISION_06_TR.md), [kampanya](./CAMPAIGN_TR.md), [denge](./BALANCE_TR.md), [asteroid kaynakları](./ASTEROIDS_TR.md). Gerçek iPhone testi ve imzalı uygulama henüz yok: [iOS hazırlığı](./IOS_BUILD_TR.md).

## Kayıt ve kaynaklar

`user://galaxy_miner`: aktif sefer, kontrol noktası ve profil. 0.3–0.5 kayıtları şema 3’e taşınır; madenler, ödenmiş kademeler ve kampanya konumu korunur. Yeni sefer onay ister; tarayıcı kaydı ayrı kalır. Silah bankası, ivme, tehlikeler, kuşak ve mesaj konumu da kaydedilir.

Müzikler `lb/music` dalının `d0a7040` commitinden alındı. Orijinaller 48 kHz stereo PCM; menü/hangar/boss/kuşak ve altı sektör parçası var. Kaynak dosya kimlikleri `assets/audio/music_sources.json` içindedir. Varlık üreticisi bu kayıt varken yeni müzikleri eski sentezlerle değiştirmez.

Kod üretimi SVG/WAV dosyaları: `python3 godot/tools/build_assets.py`. Hikâye PNG’leri ve patlama görseli yerleşik imagegen ile üretildi; yeniden üretilmez. Tam istemler `assets/story/GENERATED_ASSETS.md` ve `assets/fx/GENERATED_ASSET.md` içinde.

## Test

```sh
godot --headless --editor --path godot --import --quit
godot --headless --path godot --script res://tests/test_runner.gd
godot --headless --path godot --script res://tests/test_campaign.gd
godot --headless --path godot --script res://tests/test_revision.gd
godot --headless --path godot --script res://tests/test_mobile.gd -- --phone-preview
python3 godot/tests/test_sound_assets.py
```

Testler kendi `tests/.tmp` dizinine yazar. 1.000 konumun nominal boss hesabı gerçek oyuncu testi değildir. İki kişilik mod, bulut kayıt ve her galaksiye el yapımı ayrı içerik sonraki kapsamdır.
