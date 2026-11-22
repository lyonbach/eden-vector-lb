# Galaxy Miner 1.9.3 — daha açık gezegen manzaraları

Yeni arazi bandı 1.9.2’de fazla yüksek görünüyordu ve ana manzaranın ayrıntılarını kapatıyordu. Bandın boyutu artık ekran genişliğinden değil yüksekliğinden hesaplanır; daha küçük ve aşağıdadır. Önceki ölçeğe göre yüksekliği 16:9 bilgisayar görünümünde yaklaşık %34, 844×390 telefon görünümünde yaklaşık %46 azaldı. Asıl gezegen/dağ manzarası daha geniş görünür, ayrı kayan katman alçak eteklerle sınırlı kalır.

Arazi rengi her biyomun üç uzak manzarasına göre ayrı ayarlanır. Uzak manzaranın ufku ile çarpışılan ön zeminin ortalama renkleri görev hazırlanırken örneklenir, sınırlı bir renk çarpanı önceden saklanır. Buzda aşırı parlak mavi, ormanda gri/mor ve kumda soluk pembe bant etkisi azaltıldı. Renk seçimi görevin ortasında değişmez; çizim sırasında piksel okuma veya yeni doku yükleme yapılmaz. Arazi yine opaktır; arkasından gezegen/dağ gösteren alfa erimesi kullanılmaz.

Yeni görsel dosyası eklenmedi. Aynı altı arazi dokusu kullanılır; mağaralar, çarpışılan zemin, ekonominin gelir/giderleri ve sesler değişmedi.

## Kontroller

- Altı biyom × üç manzara × iki ekran oranı: 36 gerçek render karşılaştırmasında arazi birleşiminden önce/sonra gökyüzü sabit ve ekran geçişi kesintisiz. `tools/verify_depth193.gd` hem galeri hem ölçüm üretir.
- Derinlik/ses, uçuş katmanları ve keşif arayüzü regresyonlarında 5.923 başarılı, 0 başarısız kontrol.
- Gerçek Android/iPhone paketlerinde ayrı ayrı 871 başarılı, 0 başarısız içerik kontrolü.
- Android 1.9.3/versionCode38 APK hazır; v2/v3 imzaları doğrulandı. Fiziksel Android testi yapılmadı.
- iPhone 1.9.3/build38 derlendi, imzası ve paket eşliği doğrulandı; telefona kuruldu ve açıldı. Kurulumdan sonra, ilk açılıştan önce 16 profil/kayıt dosyasının tamamı yedekle SHA-256 düzeyinde aynı bulundu.

Normal ve F6 oyun aynı görsel ayarları kullanır. Mac normal başlatıcısı `play-godot.command`, ayrı kayıtlı test başlatıcısı `GalaxyMiner-F6-Test.command`. Önceki 1.9.2 dalı `codex/economy-transitions-1-9-2` ve paketleri korunur. Yeni dal `codex/surface-framing-1-9-3`.
