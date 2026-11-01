# Galaxy Miner — Devam notu

1 Kasım 2026. Godot **0.6 / Yeni Ufuk**, hedef iPhone. `lb/music` dalındaki `d0a7040` commitinin 10 müzik parçası mevcut dala birleştirildi. Ana proje `godot`; web prototipi karşılaştırma için korunur. Kullanıcı yaratıcı müdahaleleri yetkilendirdi; tekrar tekrar izin sorulmasından hoşlanmıyor.

## Son istek ve uygulama

Kullanıcının ayrıntılı 0.5 geri bildirimi 0.6’ya uygulandı. Güncel kapsam/kurallar: `godot/REVISION_06_TR.md`. Çalıştırma: `godot/README_TR.md`. Kaynaklar: `godot/ASTEROIDS_TR.md`; denge: `godot/BALANCE_TR.md`.

- Resimli üç giriş ve galaksi sonrası mesajlar. `story.gd`; PNG’ler `assets/story`; yerleşik imagegen tam istemleri `GENERATED_ASSETS.md`.
- On stereo müzik `lb/music` kaynağından: menü/hangar, altı uçuş, boss/kuşak. 48 kHz / 16 bit / iki kanal; 54,88–203,2 sn. Kaynak SHA’ları `assets/audio/music_sources.json`. `tools/build_music.py` bu kayıt varken eski sentez parçalarını üzerine yazmaz; silah efektlerini üretmeye devam eder. Oyun `SoundSystem.set_track` ile döndürür.
- Pulse/Laser/Plasma/Magma/Microwave/Prizma; 30 güç / 24 hız. `armory.gd`; üçlü G23’te. Silah seçimi seviyeyi korur; Prizma banka anahtarı gövde kimliğidir. Yan Pulse/Laser/Plasma ve güdümlü füze üçer kademe.
- Kobalt dördüncü mineral. Farklı tarifler, güçlü kademelerde nadir kaynak.
- Uçuş tamiri kit + FE + KR harcar, 12 sn soğuma; max30 veya %25 kapasite. Hangar tamiri eksik gövde ve arızaya göre maliyetli. Bedava boss/durak iyileşmesi kaldırıldı.
- Kalkan %45 baz, +8/kademe. 8 sn sonra yalnızca %35’e kadar 1,1/sn pasif yenilenir. Tam dolum ücretli.
- Ağır gövde hasarı üçe kadar geçici arıza yaratır; hasar -%8/aralık +%6, hangar tamiri giderir. Kalıcı seviye kaybı veya can sistemi eklenmedi.
- Galaksi ödül seçimi → 32–44 sn ateşsiz kuşak → resimli mesaj → ücretli hangar. Son galakside gerçek son. Kuşakta ana/yan/füze/Nova/tamir kapalı.
- Hızlı enkaz 1,1 sn ön uyarılı; manta ve takipçi sülük ilerledikçe açılır. 8 detaylı asteroid silueti + 5 nadir gerçek ad/arşiv eşi. Bonuslar kurgudur.
- İvmeli hareket, paralaks, 6 kozmik çevre, stage renk kayması, yakın mineral ışığı; SVG gemi panel/kenar detayları.
- Kayıt şema3, 0.3–0.5 donanım/maden/konum korunur. Yeni hız1 ve kobalt0. Aktif kayıtları silme. Test/demo `godot/tests/.tmp` içindedir.

## Deneme

`yeni-surum-deneme.command` ayrı kayıtla resimli girişten başlar. `boss-deneme.command` ayrı boss denemesi; `play-godot.command` gerçek kampanya. `tools/preview_revision.gd -- --capture-revision [--phone-preview]` yerel ekran görüntülerini `artifacts/godot-06-*` üretir. Kullanıcı kayıtlarına yazmaz.

## Doğrulama

Çekirdek40, kampanya51, özel revizyon47, mobil107 kontrol ve dört PCM test metodu. Mobil telefon oranlarında çalıştı; gerçek iPhone henüz değil. 1.000 konum nominal Pulse+füze boss süresi yaklaşık20,2–34,1sn; tüm atışların isabeti ve gereken donanım varsayılır. Gerçek uzun oyun, ekonomi ve işitsel beğeni oyuncuyla ayarlanacak.

## Sonraki öncelik

Oyuncu 0.6 turu, kaynak ekonomisi, ses/müzik miksajı ve fiziksel iPhone kurulumu/performance. Xcode/iOS SDK mevcut; Godot iOS şablonları/Apple imza ve fiziksel cihaz doğrulaması bekliyor. İki kişilik mod, bulut kayıt, 100 el yapımı galaksi içeriği tamamlanmış değildir.


## Geçici test modu (1 Kasım 2026)

Kullanıcı bölüm/silah/gemi/hikâye akışını hızla denemek için geçici cheat mode istedi. `hileli-deneme.command` → `godot/tools/cheat_session.gd` → `testbench.gd`; normal oyun koduna kanca eklenmedi. F2 ve sağdaki TEST düğmesi paneli açar. 3 sekme: Bölüm/Geçiş, Gemi/Silah, Hikâye/Araçlar. 103 gövde, güç/hız, yan silah/füzeler, kaynak, ölümsüzlük, gerçek boss/ödül/kuşak/son akışı. Test profili `user://galaxy_miner_test`; gerçek sefer `user://galaxy_miner` korunur. Yeni konsol 41 kontrolle doğrulandı. Kaldırma ve kullanım `TEST_MODU_TR.md`.

Mevcut süre: 43s50dk rota + 1s9dk30sn kuşak = yaklaşık45 saat sabit uçuş. Nominal boss modeli/çıkışlarla54,1 saat; 3.099 hangar (kuşak çıkışları dahil) ×15–30sn ile yaklaşık67–80 saat. Hikâye ve başarısızlık/tekrar hariç. Gerçek oyuncu ölçümü veya bu uzunlukta benzersiz hikâye içeriği değildir.
