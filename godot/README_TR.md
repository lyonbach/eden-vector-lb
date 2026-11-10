# Galaxy Miner — Godot 1.3

Motor: Godot4.7.2, Compatibility, GDScript. Proje: `project.godot`. Sürüm1.3.0/build17.

## Çalıştırma

Proje kökünde yalnız bir kullanıcı test başlatıcısı var: **GalaxyMiner-Test.command**. F6 veya GEÇ düğmesi kalan uçuşu tahmini ortalama maden/aşınmayla tamamlar. Gerçek hangarda durup ücretli yükseltme ve tamir yaparsın. F2 test yardımını açar. Tuşa basmadan normal oyna; kaydet/yükle aynı test seferini sürdürür.

Normal kampanyayı **play-godot.command** açar. Godot editöründen ana sahneyi de çalıştırabilirsin. Test kayıtları `user://galaxy_miner_flow13_test`; normal kayıtlar ve eski test profilleri korunur. Eski test başlatıcıları kaldırıldı. Ayrıntı: [1.3 sürüm notları](REVISION_1_3_TR.md).

## İçerik

100 galaksi,10'ar stage, üç bakım durağı ve boss yaklaşımı. Her galakside üç isteğe bağlı keşif; her beşinci galakside iki ek rota:120 yüzey,120 mağara ve100 kurtarma fırsatı. Dünya sondaları ayrıca vardır. Altı dil, üç zorluk, dört isimli kayıt, gemi rolleri, altı ana silah ailesi ve ödül gemilerinin özel silahları korunur.

- `scripts/`: normal oyun, ekonomi, görevler, çizim, arayüz.
- `assets/audio/`: menü/galaksi müzikleri ve ses efektleri.
- `data/locales/`: altı dil.
- `tests/`: işlevsel/UI kontrolleri; `fixtures/` geçmiş test panelinin yalnız regresyon kaynağıdır.
- `tools/flow_test_session.gd`: tek geçici test girişi; model ve küçük panel aynı klasördedir.

Normal export `tools/`, `tests/` ve üretilen çıktı klasörlerini dışarıda tutar. Mobil1.3 paketini yayımlamadan önce yeni cihaz turu gerekir. Son telefon paketi1.0.4 ayrı korunur. [iPhone](IOS_BUILD_TR.md), [Android](ANDROID_BUILD_TR.md).

Örnek otomatik kontrol: `godot --headless --path godot --script res://tests/test_flow13.gd`. Mobil arayüz kontrollerinde `-- --phone-preview` eklenir. Sayısal ekonomi sonuçları oyuncunun bütün oyunu oynadığı anlamına gelmez; varsayımlar sürüm notlarında açıklanır.
