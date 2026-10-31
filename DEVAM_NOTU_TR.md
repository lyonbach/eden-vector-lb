# Galaxy Miner — Devam Notu

Son durum: 31 Ekim 2026. Godot **0.5**; ilk hedef cihaz **iPhone**. Web prototipi karşılaştırma için korunuyor.

## Kullanıcının son talebi

Kullanıcı 0.4'ü oynadı ve çalışmasını beğendi. Patlama sesleri teneke gibi, Pulse sesi daha iyi olmalı dedi. 100 galaksi, her galakside 10 stage, her stage'de üç bakım durağı istedi. Aynı boss ilk dokuz stage'de kaçar, onuncuda ölür; yeni gemi açılır ve galaksi geçişinde seçilebilir. Eski gemileri de geliştirerek ilerleme, yeni gövdelerde karışık silahlar, dengeli güç eğrisi, Amiga/PC arcade hissi ve magnet geliştirmesi istendi. Yaratıcı düzenlemeleri açıkça yetkilendirdi.

## Çalışan sürüm

- `godot/project.godot`, Godot 4.7.2 / GDScript / Compatibility.
- `play-godot.command`: asıl kampanya. `preview-iphone.command`: ayrı telefon hangarı. `boss-deneme.command`: ayrı kayıtta galaksi sonu boss'u.
- **100 × 10 stage**; stage başına üç bakım ve dördüncü kısa boss yaklaşımı. Her galaksi sonunda ödül gövdesi ve mevcut/yeni gemi seçimi. 100. galaksi sonunda gerçek bitiş.
- `campaign.gd`: sabit tohumlu karşılaşmalar, 100 boss kimliği, beş saldırı ailesi, replikler, doğrusal/bantlı zorluk. `campaign_profile.gd`: tek seferlik gövde açılımı.
- Üç başlangıç gemisi + 100 parametrik SVG ödül gövdesi. Son 12 dinamik gövde önbellekte tutulur. Filo ekranından açılanlar seçilir.
- Pulse/Laser beşer, yan silahlar ve füze üçer kademe. Ödül gövdelerinde **Prizma**: gerçek Plasma + Laser atışı. Bağımsız Magma/Microwave/Plasma aileleri henüz yok.
- **Magnet** beş kademe (+35 alan/kademe, toplam üst sınır 420); reaktör temel hasara +0,06/kademe; gövde refiti +5 kapasite. Galaksiye bağlı refit sınırları.
- İlk upgrade güç sıçraması azaltıldı. Pulse II tek atış, yaklaşık 47,6 hasar/sn; Pulse V yaklaşık 115. Laser IV/V yaklaşık 76/110. Ana III/IV/V için 2/4/6 tamamlanan **stage**; füze I/II/III için 0/2/5 stage. Side eşikleri de stage üzerinden.
- Stereo 44,1 kHz Pulse/patlama varyantları, daha baslı Nova ve impact; ayrı ses havuzları + master limiter. `tools/build_sound_fx.py` tekrar üretir.
- imagegen ile gerçek alfa içeren alev dokusu `assets/fx/fireball-v1.png`; tam istem/provenans `assets/fx/GENERATED_ASSET.md`. Parçalar/duman/halkalar kodla canlandırılır; patlama 14 ve parçacık 450 sınırı vardır.
- Yeni sefer aktif kaydı değiştirmeden onay ister. 0.3/0.4 ödenmiş donanım ve madenleri korunur; eski kısa zafer sonraki stage'e taşınır.

## Doğrulama

- Çekirdek: `tests/test_runner.gd` **43** kontrol.
- Kampanya: `tests/test_campaign.gd` **50** kontrol. 1.000 konum geçişi, 100 gövde, 4.000 benzersiz tohum, boss kaçışı/ödül/son, tekrar ödül üretilememe, magnet çekimi, bütçeler ve eski kayıt geçişi.
- Donanım/arayüz: `tests/test_mobile.gd` **97** kontrol; masaüstü ve `--phone-preview` ile beş oran.
- Ses: `python3 godot/tests/test_sound_assets.py`, üç test; PCM, baş/son geçişleri, headroom ve varyant farklılığı.
- PCK veri paketi oluşturuldu ve son gövde/Prizma/patlama kaynakları paketten yüklendi. Bu bir iPhone uygulaması derlemesi değildir.
- Modelde nominal boss süresi 22,9–34,4 sn; bütün atışların isabeti ve edinilmiş donanım varsayılır. Gerçek oynanmış 1.000 bölüm sonucu değildir. `BALANCE_TR.md` ve tekrar üretilen `tests/.tmp/campaign/balance.csv`.
- Native Godot penceresinde boss/kaçış/ödül/Prizma/hangar/filo görüntüleri üretildi. `artifacts/godot-05-*.png`; telefon sürümleri `*-phone.png`. Ses özeti `artifacts/galaxy-miner-05-ses-denemesi.wav`.
- Test/önizleme kayıtları yalnızca `godot/tests/.tmp` içinde. Asıl kayıtlar `user://galaxy_miner`; silinmemeli.

## Dürüst kapsam ve sonraki adımlar

100 galaksilik **kurallarla üretilen akış** çalışıyor. Beş boss ailesi ve parametrik gövdeler kullanılıyor; 100 galaksiye ayrı el yapımı sanat, senaryo veya 1.000 ayrı müzik üretilmedi. İçerik çeşitliliği, kaynak geliri ve gerçek oyuncu dengesi ilerleyecek. Reaktör güç geliştirmesi var; yuva/enerji bütçesi henüz yok. İki kişilik mod ve bağımsız diğer ana silah aileleri bekliyor.

Öncelik 0.5 oyuncu geri bildirimi, maden ekonomisi, gerçek iPhone kontrol/ses/performance turu ve yeni karşılaşma aileleri. Xcode 27.1/iOS SDK kurulu, Godot iOS şablonları/Apple imzalama ve fiziksel cihaz testi bekliyor. Ayrıntılar `CAMPAIGN_TR.md`, `BALANCE_TR.md`, `IOS_BUILD_TR.md`.
