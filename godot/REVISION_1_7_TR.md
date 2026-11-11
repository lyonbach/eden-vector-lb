# Galaxy Miner 1.7.0 · Uçuş, keşif ve ses

- Normal uçuşta dokuz parça her galaksinin ilk dokuz bölümüne dağılır. Sıra sefere ve galaksiye göre değişir; uçuş sırasında yeniden kura çekilmez.
- Boss Battle Mode bazı boss savaşlarına ve galaksi finallerine, Escape ise kuşak geçişlerine ve bazı kurtarma görevlerine eklendi. İki kayıt yalnızca OGG Vorbis’e çevrildi; süre, kanal ve örnek hızı korundu. Özgün dosyaların özeti `assets/audio/music_additions.json` içinde. Gerekirse `python3 godot/tools/encode_music.py --additional-sources <WAV-klasörü>` ile yeniden üretilebilir.
- Asteroidlerde dokulu kaya, metal ve buz siluetleri kullanılıyor. Büyük maden asteroidleri belirli ara rotalarda geri geliyor; aynı dev asteroid kayıt yüklenince yeniden oluşmuyor.
- Kaya patlamalarında üç boyut ve her boyutta üç kayıt tabanlı varyasyon var. [CC0 ses kaynakları](ROCK_AUDIO_SOURCES.md).
- Uzaktaki gezegen az, yakındaki istasyon daha fazla, ekran kenarındaki parçalar en fazla kayar. Ölçeği ve çizim sırası bu derinliğe uyar.
- Altı gezegen yüzeyi ve altı mağara görünümü eklendi. Çarpışma sınırları görünür; görevlerin oynanış kuralları aynı. [Görsel dosyalar ve üretim istemleri](ART_SOURCES_1_7.md).
- Düşman ve asteroidler ateşin etkili olduğu alana girmeden hasar almıyor. Dayanıklılık sabit galaksi eğrisiyle yükseliyor; geliştirme kademeleri veya oyuncunun biriktirdiği madenler geri alınmıyor.

## Doğrulama

26 regresyon grubu (33.440 kontrol), gerçek ses motorunda 92 kontrol ve 15 oyun içi görsel kontrol tamamlandı. F6’nın ortalama maden modeli üç zorluk, beş silah profili, iki filo stratejisi ve iki harcama sırasıyla 60 adet 100 galaksilik senaryoyu tamamladı. Bu model insan oynanışını ölçmez.

10. galaksi standart zorlukta, aynı geliştirme rotasıyla ve gerçek uçuş fiziğiyle yapılan kontrollü karşılaştırmada hedeflerin ekranda kalma süresi: asteroid 0,10 → 0,87 sn; avcı 0,37 → 1,18 sn; taşıyıcı 0,12 → 1,80 sn. Son galaksiye kadar farklı kontrol noktalarında atış ve hedef sağlığı da örneklendi.

iOS paketi 15 OGG parçası, kısa WAV efektleri ve yeni görsel atlaslarla doğrulandı. F6 test araçları cihaz paketinde yer almaz.
