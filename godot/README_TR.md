# Galaxy Miner — Godot 0.5

Godot 4.7.2 ve GDScript ile çalışan ilk yerel oyun sürümü. Tarayıcı veya yerel web sunucusu gerektirmez.

## Aç ve oyna

Mac'te proje kökündeki `play-godot.command` dosyasına çift tıkla. Başlatıcı, Applications/Desktop/Downloads klasörlerinde Godot'u arar, gerekli varlıkları içe aktarır ve oyunu açar.

iPhone yerleşimini Mac'te denemek için **`preview-iphone.command`**: ayrı kayıtlarla ilk hangarı açar. Büyük dokunma düğmeleri, güvenli alan ve sekmeli hangar içerir. Gerçek iPhone kurulum durumu ve adımları [iPhone hazırlık rehberinde](./IOS_BUILD_TR.md).

Düzenleyicide çalışmak için Godot proje yöneticisinden bu klasördeki `project.godot` dosyasını içe aktar. Üstteki **▶** düğmesiyle veya **Mac'te Cmd+B**, diğer sistemlerde **F5** ile çalıştır.

| Eylem | Kontrol |
|---|---|
| Manevra | WASD / yön tuşları / sol oyun alanında sürükleme |
| Ana silah | Otomatik |
| Güdümlü füze | Hangarda takıldıktan sonra otomatik hedef takibi |
| Nova | N / boşluk / sağ alt düğme |
| Tamir kiti | R / sağ alt düğme |
| Duraklat/devam | ESC / P / duraklat düğmesi |
| Tam ekran | F11 |
| Ekran görüntüsü | F12; cihazın oyun veri klasörüne kaydedilir |

## Bu kilometre taşı

- **100 galaksi × 10 stage**; her stage'de üç bakım durağı ve ardından boss.
- Galaksinin aynı boss karakteri ilk dokuz karşılaşmada kaçar, onuncuda yok edilir. Tehdit/kaçış replikleri, portre ve beş saldırı ailesi vardır.
- Her galaksi sonunda bir gövde açılır. Mevcut veya yeni gemiyle devam seçimi, menüde filo hangarı ve 100. galakside bitiş ekranı.
- Üç başlangıç gemisi ve 100 parametrik ödül gövdesi. Pulse/Laser/Prizma beşer, Side Pulse/Side Laser ve füze üçer seviye.
- Magnet için beş kademe; reaktör ve gövde refiti için galaksi ilerlemesine bağlı kademeler.
- **Silahlar / Destek / Bakım / Refit** sekmeli hangar; tamir, kalkan, kitler ve Nova.
- Çoklu dokunma, telefon güvenli alanı, yerel kayıt/checkpoint ve önceki sürüm kayıtlarına geçiş.
- Katmanlı stereo Pulse/patlama sesleri, farklı patlama boyutları, ses havuzları ve çıkış sınırlayıcısı. Yeni alev dokusu, duman, şok halkası ve parça animasyonları.

Kampanya kurallarla üretilen karşılaşmalar kullanır; henüz 100 galaksinin tamamı için ayrı el yapımı içerik veya müzik üretilmedi. Magma, Microwave, bağımsız Plasma, Side Plasma ve iki kişilik mod sonraki içeriktir. Fiziksel iPhone testi henüz yapılmadı. [Kampanya rehberi](./CAMPAIGN_TR.md) ve [denge hesabı](./BALANCE_TR.md) kapsamı ayrıntılandırır.

Hızlı boss/gemi denemesi için kökteki **`boss-deneme.command`** ilk galaksinin son boss'unu ayrı bir kayıtta açar. Asıl kampanyaya ödül taşımaz.

## Yan silahlar

Ana silah, yan silah ve füze ayrı yuvalardır; birlikte çalışabilir. Yan atışlar kanatlara açılı gider ve öndeki ana silahın görevini devralmaz.

| Sistem | I / II / III için stage eşiği | I / II / III atış hasarı | Atış aralığı |
|---|---|---|---|
| Side Pulse | 0 / 1 / 3 | 6 / 8 / 10 | 0,95 / 0,88 / 0,82 sn |
| Side Laser | 2 / 4 / 6 | 10 / 13 / 16 | 1,40 / 1,32 / 1,25 sn |

Her atışta iki kanattan birer mermi çıkar. Side Laser I–II bir, III iki hedefi deler. Silah ailesini değiştirince ödenen yatırımın yarısı iade edilir ve yuva boşalır; seçilen aileyi madenle yeniden takmak gerekir. Sürekli seçim değiştirerek ücretsiz maden veya seviye kazanılamaz.

## Laser dengesi

| Seviye | Işın sayısı | Delebileceği hedef | Tek ışının atış hasarı | Atış aralığı |
|---|---:|---:|---:|---:|
| I | 1 | 2 | 20 | 0,56 sn |
| II | 1 | 2 | 23 | 0,55 sn |
| III | 1 | 3 | 27 | 0,53 sn |
| IV | 2 | 3 | 25 | 0,66 sn |
| V | 3 | 4 | 25 | 0,68 sn |

III/IV/V için 2/4/6 **tamamlanmış stage** gerekir. Üç bakım durağına ulaşmak bir stage bitirmek değildir. Pulse ve füze gelişimindeki ani güç sıçraması da azaltıldı. Nihai değerler oyuncu ve cihaz testleriyle ayarlanır; [denge notu](./BALANCE_TR.md).

## Kayıt

Godot'un `user://galaxy_miner` klasöründe aktif sefer, kontrol noktası ve profil tutulur. Dosyalar önce geçici dosyaya yazılır ve önceki kaydın yedeği korunur. Dünya kaydı; madenler, düşmanlar, atışlar, güdümlü füzeler ve rastgele üreticinin durumunu birlikte saklar.

0.3/0.4 kayıtları madenleri ve ödenmiş donanımı koruyarak yeni kampanyaya geçer. Eski kısa galaksi zaferi sonraki stage'e aktarılır. 0.5; galaksi/stage konumu, boss çıkışı, magnet/reaktör/refit ve açılan gövdeleri saklar.

Tarayıcı kayıtları ayrı kalır. Henüz web kaydını Godot'a aktarma aracı yoktur. Galaksi zaferinde filo ve başlangıç bankası güncellenir; tamamlanan stage eşikleri profilde korunur. Yeni sefer aktif kaydı değiştirmeden önce onay ister.

## Proje düzeni

- `scenes/main.tscn`: Başlangıç sahnesi.
- `scripts/main.gd`: Menü/uçuş/hangar/kayıt ve kampanya geçişleri.
- `scripts/campaign.gd`: 100 galaksi, stage, rota, boss kimliği ve zorluk kuralları.
- `scripts/campaign_profile.gd`: Kalıcı açılımlar ve ödülün bir kez verilmesi.
- `scripts/flight_world.gd`: Hareket, savaş, madencilik, füze takibi ve karşılaşmalar.
- `scripts/space_painter.gd`: Uzay, gemi, maden ve savaş çizimleri.
- `scripts/game_ui.gd`: Yerel Godot arayüzü.
- `scripts/viewport_layout.gd`: Telefon/masaüstü ölçeği, güvenli alan ve uçuş sınırları.
- `scripts/touch_action_button.gd`: Çoklu dokunmada bağımsız düğme sahipliği.
- `scripts/run_state.gd`: Kaynak hesabı, hasar, geliştirme ve seviye kuralları.
- `data/ships`, `data/weapons`: Düzenleyicide değiştirilebilen `.tres` tanımları.
- `tools/build_assets.py`: Kodla üretilen SVG/WAV varlıklarını yeniden üretir. Yeni alev PNG'sinin üretim kaydı `assets/fx/GENERATED_ASSET.md` içindedir.

## Doğrulama

Godot komut satırı ile önce varlıkları içe aktar, sonra yerel testleri çalıştır:

```sh
godot --headless --editor --path godot --import --quit
godot --headless --path godot --script res://tests/test_runner.gd
godot --headless --path godot --script res://tests/test_campaign.gd
python3 godot/tests/test_sound_assets.py
godot --headless --path godot --script res://tests/test_mobile.gd
godot --headless --path godot --script res://tests/test_mobile.gd -- --phone-preview
```

Mac'te `godot` komutu yerine `Godot.app/Contents/MacOS/Godot` yürütülebilir dosyası kullanılır. Testler kendi `tests/.tmp` klasörüne yazar; oyuncunun kayıtlarını değiştirmez.
