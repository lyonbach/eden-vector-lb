# Galaxy Miner 1.6.0 · Görsel ve ses düzenlemeleri

- Asteroidlerin siluetleri ve yüzeyleri çeşitlendi. Mavi asteroidler mavi parçacık çıkarıyor. Egzoz, geminin yatay hızına yumuşak tepki veriyor.
- Kaya ve gemi isabetlerinin sesi farklı. Büyük asteroid patlamaları daha uzun ve daha bas; otomatik ateşte hafif atış çeşitliliği var.
- Arka planların gezegen ve enkaz ölçeği kendi çizimlerinde korunuyor. Saydam dekor halkaları kaldırıldı; parallax, yıldızlar ve toz katmanlarıyla devam ediyor. Dyson sahnesi ayrı yıldız alanında çiziliyor.
- Rota, boss ve görev sonuçları kısa bir kararma ile değişiyor. F6 akış denemesi bu beklemeyi atlıyor.
- Keşif ekranı yalnızca bulunmuş donanımları gösteriyor. Bilinmeyen görev ödülleri görev başarıyla tamamlanınca açıklanıyor.
- Mobil rehber dokunmatik kontrolleri anlatıyor. Gemi seçimindeki istatistikler, rehber ve keşif metinleri büyütüldü. Gemi kaybı kuralları yeni sefer ekranında açıklanıyor; eski seferlerde seçilen kural değişmedi.

## Müzik ve paketler

Hikâye ekranı ana menüden farklı bir mevcut parça çalıyor. Oyunda aynı anda yalnızca bir müzik parçası çalıyor. 13 özgün WAV kaynak dosyası korunuyor; Android ve iOS paketleri yalnızca 48 kHz stereo OGG Vorbis kopyalarını içeriyor. Bu kopyalar kesme, ses seviyesi ayarı veya efekt uygulanmadan üretildi.

FFmpeg ile yeniden üretmek için `python3 godot/tools/encode_music.py` çalıştır. Kaynak dosyaları `test_music_assets14.py`, OGG örnek sayısını ve seviyesini `test_music_ogg.py`, Godot oynatımını `test_music14.gd` doğrular. WAV olarak kalan kısa dosyalar ses efektleridir.
