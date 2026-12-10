# Eden Vector · Godot

Motor Godot 4.7.2 ve Compatibility. Proje dosyası `project.godot`. Güncel kaynak sürümü 1.9.27, build 62.

## Çalıştırma

Normal oyun için proje kökündeki **play-godot.command** dosyasını aç veya Godot editöründe projeyi içe aktar. Her oyuncunun profil, sefer ve isimli kayıtları ayrıdır. Açılış sinematiği seçilen dilin altyazılarıyla oynar.

Hızlı deneme için **EdenVector-F6-Test.command** (Mac) veya **EdenVector-F6-Test.bat** (Windows) kullanılır. F6 kalan uçuşu tahmini ortalama maden/aşınmayla tamamlar; gerçek hangarda ücretli geliştirme/tamir yaparsın. F2 yardım panelidir. Test kayıtları `user://eden_vector_flow13_test` altında normal kayıtlardan ayrıdır. [Test rehberi](../TEST_MODU_TR.md).

Normal kayıtlar `user://eden_vector` altında tutulur. İlk açılışta oyun eski kayıt dizinini bulup profil, ayar ve kayıt yuvalarıyla birlikte taşır. Yeni konumda zaten kayıt varsa mevcut kayıt önceliklidir. Mobil uygulamanın mevcut kimliği, kurulu oyunun üzerine güncelleme yapılabilmesini sağlar.

## İçerik

100 galaksi × 10 stage; üç bakım durağı, boss yaklaşımı, madencilik, gemiye özel silahlar, isteğe bağlı yüzey/mağara/kurtarma ve Dünya kargosu görevleri. 103 oyuncu gemisi, 100 ayrı boss gemisi/kaptanı ve ortama ait keşif canlıları bulunur. Müzik ve efektler ayrı açılıp kapanabilir. Altı dil, oyuncu profilleri, skor tablosu, başarımlar ve isimli kayıt yuvaları vardır.

Başlangıçta Easy / Normal / Hard / Hardest seçilir. 100 galaksilik kampanya En Zor (Hardest) zorlukta tamamlanınca Extreme / Insane / Hell / Impossible açılır. Adlar seçilen dile çevrilir. F6 penceresinde bu ek seçenekler deneme olarak önceden seçilebilir. Eski Extreme kayıtları aynı kurallarla Hardest olarak devam eder. [1.8.5 değişiklik ve ölçümleri](REVISION_1_8_5_TR.md).

- `scripts/`: oyun, ekonomi, görevler, çizim ve arayüz.
- `assets/`: görseller, kısa QOA olarak içe aktarılan WAV kaynakları, OGG müzikler ve sinematik.
- `data/locales/`: altı dil; Türkçe kaynak metinleri betiklerde bulunur.
- `tests/`: işlev/arayüz regresyonları.
- `tools/`: ayrı F6 test girişi ve geliştirici ölçüm araçları.

Mobil paketler `tools/`, `tests/` ve çıktı klasörlerini dışarıda tutar. [iPhone hazırlığı](IOS_BUILD_TR.md), [Android hazırlığı](ANDROID_BUILD_TR.md), [paket paylaşma](../TEST_PAYLASIM_TR.md).

Örnek kontrol: `godot --headless --path godot --script res://tests/test_postgame185.gd -- --phone-preview`. Sayısal ekonomi ve atış sonuçları, bir insanın bütün kampanyayı oynadığı anlamına gelmez; varsayımlar sürüm notlarında açıklanır.

[1.8.6 silah sesi ve menü düzeltmesi](REVISION_1_8_6_TR.md): tüm filo ses eşlemeleri ve altı dilde kilitli zorluk yerleşimi doğrulandı.
