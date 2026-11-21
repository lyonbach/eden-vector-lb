# Galaxy Miner 1.8.6 · Silah sesi ve zorluk menüsü

21 Kasım 2026 · `codex/audio-layout-1-8-6` · 1.8.6 / build 34.

## Ana atış sesleri

Firefly (`relic_010`) ve Arctic (`relic_020`), ana çapraz atışlarında düşük seviyeli `side_pulse` kullanıyordu. Ember (`relic_029`) ana güdümlü atışını yardımcı füzenin fırlatma efektiyle seslendiriyordu. Dosyalar eksik değildi; birinci grup ana atış olarak çok geride kalıyor, ikinci grup yeterince belirgin bir ana silah kimliği taşımıyordu.

Çapraz atış, güdümlü avcı ve geri dönen bıçak ailelerine ayrı ana atış kimlikleri eklendi. Onaylı Pulse, Hybrid ve Side Plasma örnekleri uygun ana atış seviyelerinde kullanılır. Bu üç aileye ait 30 ödül gemisi aynı düzeltmeden yararlanır. Yardımcı füze ve yan silah seviyeleri korunur. Yeni dosya üretilmedi; mevcut sıkıştırılmış efekt kaynakları paylaşılır.

Gerçek Godot SFX veri yolundan, sınırlayıcı sonrasında alınan tek atış kayıtları:

| Gemi | Önce RMS dBFS | Sonra RMS dBFS |
| --- | ---: | ---: |
| Firefly | −57,2 | −39,1 |
| Arctic | −58,7 | −39,3 |
| Ember | −35,3 | −34,0 |

Firefly/Arctic yaklaşık 18–19 dB daha belirgindir. Ember'ın tınısı ana enerji atışına dönüştü; tablodaki enerji farkı tek başına tını değişimini anlatmaz. Bu ölçümler kısa kayıt pencerelerinin RMS düzeyidir; insan işitmesi veya fiziksel telefon hoparlöründe algılanan ses yüksekliği ölçümü değildir.

Gemi istatistikleri, silah hasarı, atış aralıkları ve ekonomi değişmez. Ana atış başına tek ses olayı üretilir; ek mermi/yön sayısı sesleri üst üste çoğaltmaz. SFX ses havuzu ve sınırlayıcısı korunur.

## Zorluk açıklaması

Kilitli seçeneklerin iki satırlık metni, bilgisayardaki 12 piksel iç boşlukla 56 piksellik düğme alanını aşıyordu. Bu düğmelerin iç boşluğu telefonla aynı altı piksele getirildi. Açıklama ve Başla düğmesi arasındaki alan, kullanılabilir yüksekliğe göre sınırlandı.

Bitirme koşulu zaten altta yazdığı için, aynı açıklamayı seçeneklerin üstüne açan bilgi balonu kaldırıldı. Kilitli seçeneğe dokunmak açıklamayı yerinde gösterir. Altı dilde kilitli/açık menülerin telefon ve bilgisayar görünümleri incelendi.

## Doğrulama

- 103 gemi, ilk ve son silah gücünde gerçek atış olayıyla tarandı. Tüm olaylar var olan, kayıtlı ses kaynaklarına bağlanır; özel ana atışlar yardımcı ses kimliği kullanmaz.
- Yeni ses/yerleşim regresyonu: bilgisayarda 1.119, telefon önizlemesinde 1.119 başarılı; başarısız sıfır. Üç ekran ölçüsü, altı dil ve kilitli/açık durumlar kullanılır. Düğme–açıklama ve açıklama–Başla çakışmaları, yazı boyutu ve bilgi balonu kontrol edilir.
- Gerçek OpenGL/Dummy ses sürücüsünde 103 geminin ses oynatıcılarına ulaşması ve altı standart silah dahil 17 ses kaydı: 240 başarılı, 0 başarısız. Tüm kayıtlarda ses enerjisi bulunur, tepe sınırı aşılmaz.
- Telefon arayüzü: 689; bitirme sonrası/kayıt geçişi: 482; savaş efektleri: 41; oyuncu profilleri/skor: 88 başarılı, başarısız sıfır.
- Altı dil × kilitli/açık × telefon/bilgisayar olmak üzere 24 yerleşim görüntüsü alındı. Bilgisayarda fare düğme üzerinde bekletilerek de denendi.
- iPhone ve Android paketlerinde ayrı ayrı 664 başarılı, 0 başarısız içerik kontrolü: yeni ana atışlar, düğme aralıkları, mevcut görseller/müzikler/sinematik, diller ve kayıt geçişleri doğrulandı. Test araçları mobil paketlerin dışındadır.

Tekrar çalıştırılabilir kaynak kontrolleri: `tests/test_audio_layout186.gd`. Gerçek ses kaydı ve görsel inceleme aracı: `tools/verify_audio186.gd`; grafik penceresinde `--audio-driver Dummy` ile çalıştırılır. `--ui-only --phone-preview`, yalnızca telefon görünümü üretir. Çıktılar yerel `artifacts/revision186` altına yazılır; normal oyuncu kayıtları kullanılmaz.

## Paketler

Android test APK'si `exports/android/GalaxyMiner-1.8.6-test.apk`, versionCode 34 olarak hazırlandı; v2/v3 imzaları geçerlidir. Bu revizyon fiziksel Android cihazda denenmedi.

iPhone uygulaması 1.8.6/build 34 olarak derlendi ve imzası doğrulandı. Uygulamanın içindeki veri paketi, kontrol edilen PCK ile SHA-256 üzerinden aynıdır. Telefon güncellendi; kurulum öncesi ve oyun açılmadan sonra alınan kopyaların 16 profil/kayıt dosyası SHA-256 üzerinden birebir aynıdır. Yedekler yerel `artifacts/backups` altında korunur.

Normal oyun ve F6 testi aynı ses/menü kodunu kullanır. Önceki 1.8.5 dalı geri dönüş için korunur.
