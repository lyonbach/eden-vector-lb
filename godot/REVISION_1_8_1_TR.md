# Galaxy Miner 1.8.1 · Yeni müzikler

19 Kasım 2026 · iPhone build 28 · GitHub dalı `codex/intro-demo-1-8-0`.

## Müzik yerleşimi

| Parça | Tam süre | Oyundaki kullanım |
| --- | --- | --- |
| Unknown Planet | 1:28,88 | Gezegen yüzeyi görevlerinde dönüşümlü |
| Unknown Planet – Boss Fight | 0:32,96 | Ara boss dövüşlerinde dönüşümlü |
| Particles | 1:29,76 | Mağara keşiflerinde dönüşümlü |

Keşif ve boss rotasyonları önceki parçaları da kullanır. Normal uçuşta her galaksinin ilk dokuz stage’inde dokuz farklı müzik duyulmaya devam eder. Galaksi finali ve Dyson bölgesinin mevcut boss seçimleri geçerlidir. Bir görev sürerken parça seçimi değişmez.

Yeni müzikler stereo, 48 kHz OGG Vorbis biçiminde, kalite 6 ile kodlandı. Toplam WAV boyutu 40.668.654 bayt, oyun içindeki OGG toplamı 4.807.727 bayttır. Boyut yaklaşık yüzde 88 azaldı. Parçalar tam uzunluklarıyla, orijinal hızlarında çalar. Sıkıştırma kayıplıdır.

Kaynak WAV ve PCM özetleri ile OGG SHA-256 değerleri `assets/audio/music_additions.json` içinde bulunur. Üç parçayı yeniden kodlamak için kaynak WAV dosyalarının bulunduğu klasörü belirt.

```sh
python3 godot/tools/encode_music.py --additional-sources "/WAV/klasoru" --only unknown_planet unknown_planet_boss particles
```

## Kontroller

- Müzik kaynakları — 54 başarılı, 0 başarısız. Tam süreler, örnekleme hızı ve OGG içe aktarma denetlendi.
- Gerçek OpenGL/ses oynatıcısı — 110 başarılı, 0 başarısız. Tek müzik kanalı, geçişlerde üst üste binme, ayrı müzik/ses anahtarları ve sinematik dönüşü denetlendi.
- Uçuş ve müzik dağılımı — 1.327 başarılı, 0 başarısız.
- Oyuncu profilleri — 56 başarılı, 0 başarısız.
- Savaş efektleri — 41 başarılı, 0 başarısız.
- Sinematik — 0 başarısız.
- Dışa aktarılan iPhone veri paketi — 0 başarısız. Üç yeni müzik, altı dilde sinematik altyazısı, sahne yükleme ve mobil pakette test araçlarının dışarıda kalması denetlendi.

## iPhone

Güncelleme aynı `com.setamod.galaxyminer` uygulama kimliğiyle 1.8.1/build 28 olarak imzalandı. Bağlı iPhone’a kuruldu, başlatıldı ve sürümü cihazdan doğrulandı.

Güncelleme öncesindeki kayıt yedeği yerelde `artifacts/backups/iphone-before-1.8.1-2026-11-19` altında. Kurulum sonrasında 12 profil/kayıt dosyasının yedekle birebir eşleştiği doğrulandı. Masaüstü F6 testi aynı GitHub dalında bulunur. Bu tur yeni Android APK’si oluşturulmadı.
