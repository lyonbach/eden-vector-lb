# Galaxy Miner — Godot 0.4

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

- Üç farklı başlangıç gemisi; her biri için özgün vektör görseli ve farklı uçuş değerleri.
- Üç sektör: Ölü Yörünge, Kırık Filo, Muhafız Geçidi.
- İki güvenli bakım durağı; kaynak harcama, silah değiştirme, geliştirme ve onarım.
- Pulse ve darbeli Laser için beş seviye.
- Üç seviyeli güdümlü füze modülü: hedef bulma, dönüş/takip ve hasar/adet gelişimi.
- Ayrı yan silah yuvasında üçer seviyeli Side Pulse ve Side Laser; iki kanattan açılı atış, görünür silah portları, ayrı sesler ve yüzde 50 yatırım iadesiyle aile değişimi.
- Telefon için yeniden düzenlenmiş menü, uçuş göstergeleri ve sekmeli hangar. Çentik/home göstergesi için sistem güvenli alanı; yatay yönde sensör dönüşü.
- Ayrı parmak sahipliği: manevra sürerken ikinci parmakla Nova/tamir. İptal edilen dokunma ve duraklatmada hareket temizliği.
- Asteroid parçalanması, üç maden türü, normal dronlar, ağır dronlar ve çok aşamalı muhafız saldırıları.
- Yerel otomatik kayıt, güvenli kontrol noktası, yenilgi/yeniden deneme, zafer ve kalıcı sektör ilerlemesi.
- Menü, hangar, her sektör ve boss için ayrı özgün sentez müzikleri; on iki ayrı efekt.

Bu sürüm ilk galaksinin kısa oynanışını kurar. Uzun hikâye kampanyası, bütün silah aileleri ve iki kişilik mod henüz tamamlanmadı. iOS dışa aktarma ayarı eklendi; şablon kurulumu, Apple imzalama seçimi ve gerçek iPhone doğrulaması sonraki aşamadadır.

## Yan silahlar

Ana silah, yan silah ve füze ayrı yuvalardır; birlikte çalışabilir. Yan atışlar kanatlara açılı gider ve öndeki ana silahın görevini devralmaz.

| Sistem | I / II / III için sektör eşiği | I / II / III atış hasarı | Atış aralığı |
|---|---|---|---|
| Side Pulse | 0 / 1 / 3 | 6 / 8 / 10 | 0,95 / 0,88 / 0,82 sn |
| Side Laser | 2 / 4 / 6 | 10 / 13 / 16 | 1,40 / 1,32 / 1,25 sn |

Her atışta iki kanattan birer mermi çıkar. Side Laser I–II bir, III iki hedefi deler. Silah ailesini değiştirince ödenen yatırımın yarısı iade edilir ve yuva boşalır; seçilen aileyi madenle yeniden takmak gerekir. Sürekli seçim değiştirerek ücretsiz maden veya seviye kazanılamaz.

## Laser dengesi

| Seviye | Işın sayısı | Delebileceği hedef | Tek ışının atış hasarı | Atış aralığı |
|---|---:|---:|---:|---:|
| I | 1 | 2 | 20 | 0,52 sn |
| II | 1 | 2 | 24 | 0,52 sn |
| III | 1 | 3 | 29 | 0,50 sn |
| IV | 2 | 3 | 31 | 0,50 sn |
| V | 3 | 4 | 34 | 0,48 sn |

Başlangıç tek hedef hasarı önceki tarayıcı sürümündeki yaklaşık 85/sn'den yaklaşık 38/sn'ye indirildi. III/IV/V için sırasıyla 2/4/6 toplam sektör tamamlama gerekir; geliştirme maliyetleri de artar. Böylece ilk hangarda doğrudan üçlü Laser alınamaz. Sektör ilerlemesi profilde korunur. Bu değerler ilk denge geçişidir; oyuncu ve cihaz testleriyle ayarlanır.

## Kayıt

Godot'un `user://galaxy_miner` klasöründe aktif sefer, kontrol noktası ve profil tutulur. Dosyalar önce geçici dosyaya yazılır ve önceki kaydın yedeği korunur. Dünya kaydı; madenler, düşmanlar, atışlar, güdümlü füzeler ve rastgele üreticinin durumunu birlikte saklar.

0.3 kayıtları açılırken yan silah yuvası boş başlar. 0.4 kayıtları yan silah seviyesini, yatırımını, mevcut atışları ve ateşleme sayacını korur.

Tarayıcı kayıtları ayrı kalır. Henüz web kaydını Godot'a aktarma aracı yoktur. Zaferde elde kalan kaynaklar yeni seferin başlangıç bankasına, tamamlanan sektörler kalıcı açılım ilerlemesine eklenir.

## Proje düzeni

- `scenes/main.tscn`: Başlangıç sahnesi.
- `scripts/main.gd`: Menü/uçuş/hangar/kayıt akışı.
- `scripts/flight_world.gd`: Hareket, savaş, madencilik, füze takibi ve karşılaşmalar.
- `scripts/space_painter.gd`: Uzay, gemi, maden ve savaş çizimleri.
- `scripts/game_ui.gd`: Yerel Godot arayüzü.
- `scripts/viewport_layout.gd`: Telefon/masaüstü ölçeği, güvenli alan ve uçuş sınırları.
- `scripts/touch_action_button.gd`: Çoklu dokunmada bağımsız düğme sahipliği.
- `scripts/run_state.gd`: Kaynak hesabı, hasar, geliştirme ve seviye kuralları.
- `data/ships`, `data/weapons`: Düzenleyicide değiştirilebilen `.tres` tanımları.
- `tools/build_assets.py`: Özgün SVG ve WAV varlıklarını standart Python ile yeniden üretir.

## Doğrulama

Godot komut satırı ile önce varlıkları içe aktar, sonra yerel testleri çalıştır:

```sh
godot --headless --editor --path godot --import --quit
godot --headless --path godot --script res://tests/test_runner.gd
godot --headless --path godot --script res://tests/test_mobile.gd
godot --headless --path godot --script res://tests/test_mobile.gd -- --phone-preview
```

Mac'te `godot` komutu yerine `Godot.app/Contents/MacOS/Godot` yürütülebilir dosyası kullanılır. Testler kendi `tests/.tmp` klasörüne yazar; oyuncunun kayıtlarını değiştirmez.
