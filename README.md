**1.2 — Dünyalar / bilgisayar denemesi:** `kesif-deneme.command` → F2. 12 mekân ailesi, 100 galaksiye yayılan uzun görevler, açıklamalı hedefler, yeni kalıcı donanımlar ve farklı patlamalar. [Sürüm ve test rehberi](godot/REVISION_1_2_TR.md). Önceki 1.1 kaynakları ve 1.0.4 telefon paketleri korunur.

# Galaxy Miner · İlk Sefer

<p align="center"><img src="godot/assets/branding/galaxy-miner-logo-v1.png" width="420" alt="Galaxy Miner"></p>

**Ana geliştirme artık Godot projesinde:** [yerel oyun rehberi](./godot/README_TR.md). Mac'te `play-godot.command` ile oyunu açabilir veya Godot'ta `godot/project.godot` dosyasını içe aktarabilirsin. Godot **1.0 — Son Sefer**; 100 × 10 stage kampanya, resimli hikâye, altı ana silah ailesi, ayrı güç/hız kademeleri, kobalt, mineral tüketen tamir ve ateşsiz galaksi kuşağı içerir. [Sürüm notları](./godot/REVISION_FINAL_TR.md), [kampanya](./godot/CAMPAIGN_TR.md), [denge](./godot/BALANCE_FINAL_TR.md).

**1.1 Keşif / bilgisayar denemesi:** `kesif-deneme.command` ayrı kayıtla açılır. F2 ile gezegen, mağara, kurtarma ve yardım sondasına atlanır. İsimli dört kayıt, isteğe bağlı Filo Riski, Xenit donanımları ve yeni ekonomi bu daldadır. [Değişiklikler](./godot/REVISION_1_1_TR.md), [ölçüm ve denge](./godot/BALANCE_1_1_TR.md). 1.0.4 yedeği `artifacts/backups/GalaxyMiner-1.0.4-baseline-2026-11-10.zip` dosyasında; son telefon paketi 1.0.4 olarak ayrı durur.

**1.0.4:** Açılmış ödül gemileri, yeniden seçildiğinde kendilerine ait özel silah ve kayıtlı geliştirmeleriyle döner. [Düzeltme notları](./godot/REVISION_1_0_4_TR.md).

**1.0.3:** Yedek gemi seçimi dokunmatik filo ekranına taşındı; ilk hareket ve düğme bırakma düzeltildi. [Düzeltme notları](./godot/REVISION_1_0_3_TR.md).

**1.0.2:** Rehber/sicil/hikâye/uzun hangar metinleri dokunarak kaydırılır; üstteki panelin altından düğme seçilmesi önlenir. [Düzeltme](./godot/REVISION_1_0_2_TR.md), [arkadaşlarla paylaşım](./TEST_PAYLASIM_TR.md).

**1.0.1:** Yeni ana logo, gemi/kristal amblemi, iPhone/Android simgeleri ve logolu açılış ekranı. [Logo güncellemesi](./godot/REVISION_1_0_1_TR.md).

**1.0 yenilikleri:** Gerçek gemi değerlerini gösteren kartlar, belirgin boss yenilgisi, stage boyunca ilerleyen ve galakside değişen manzara, altı dil, üç zorluk ve 19 kalıcı başarım. Ayarlar ekranındaki **Kaptan Sicili** toplam puanı ve rekorları gösterir. [Final dalı](https://github.com/setamod/Galaxy-Miner/tree/codex/final-1-0).

**0.11 yenilikleri:** Gerçek görüntü katmanlarıyla parallax, tüm filoya uygulanan İzci/Muhafız/Taarruz uzmanlıkları ve ayrı motor geliştirmesi. [Denge raporu](./godot/BALANCE_11_TR.md).

**0.9 yenilikleri:** 100 kaptan portresi ve boss gövdesi, farklı silah düzenleri, son karşılaşmaya kadar patlamasız hasarlı kaçış, küçük asteroid kırıntıları ve rakamsız gemi adları. Önceki içerik: 100 farklı ödül gövdesi ve 100 özel silah eşleşmesi; son galaksiye kadar 120 güç / 100 hız araştırması; on hikâye bölümü ve Dünya’ya yardım sonuçları; hareketli enkaz kapıları, destekleşen sürüler ve kuşak öncesi bilgilendirme. [Denge raporu](./godot/BALANCE_08_TR.md).

**Hilesiz denge turu:** `denge-deneme.command`, gerçek kaynak ekonomisiyle ayrı bir sefer açar.

**Yeni sürümü dene:** `yeni-surum-deneme.command` ayrı kayıtta resimli girişle başlar. Asıl kampanya kayıtlarını değiştirmez. `boss-deneme.command` hızlı boss denemesidir.

**Geçici hile/test paneli:** `hileli-deneme.command` ile aç. F2 veya TEST düğmesi; galaksi/stage, gemi/silah ve bütün hikâye geçişlerini ayrı kayıtta dene. [Kullanım ve süre hesabı](./TEST_MODU_TR.md).

**iPhone önizlemesi:** `preview-iphone.command` ayrı kayıtlarla örnek hangarı açar. Gerçek cihaz kurulumu için [iPhone hazırlık rehberi](./godot/IOS_BUILD_TR.md). 1.0.4/build14 fiziksel iPhone’a kuruldu. Android test APK’si: `godot/exports/android/GalaxyMiner-1.0.4-test.apk`. [Mobil paket notları](./godot/ANDROID_BUILD_TR.md).

Aşağıdaki bölüm karşılaştırma için korunan tarayıcı prototipini anlatır.

Galaxy Miner'ın kurulumsuz, yaklaşık üç dakikalık ilk oynanabilir **tarayıcı prototipi**. HTML Canvas, JavaScript ve Web Audio kullanır. Harici paket, görsel, font veya ses servisi gerektirmez. Bu sürüm Godot projesi veya mağazaya yüklenebilir mobil uygulama değildir; oyun hissini ve kaynak/geliştirme döngüsünü test etmek için hazırlanmıştır.

## Çalıştır

Proje klasöründe:

```sh
python3 dev_server.py
```

Ardından [http://127.0.0.1:8765](http://127.0.0.1:8765) adresini aç. Mac'te `start.command` dosyası da sunucuyu başlatır. Python 3 yeterlidir. Oyun ES modülleri kullandığı için dosyayı doğrudan çift tıklayarak açmak yerine yerel sunucu kullan.

## Oyna

| Eylem | Kontrol |
|---|---|
| Manevra | WASD / yön tuşları veya oyun alanının sol bölümünde sürükleme |
| Ana silah | Otomatik ateş |
| Nova | N / boşluk veya sağ alt düğme |
| Tamir kiti | R veya sağ alt düğme |
| Duraklat / devam | ESC / P veya duraklat düğmesi |

Telefon yatay kullanılır. Dokunmatik sürükleme kontrolü ve büyük yetenek düğmeleri bulunur. Gerçek telefon performansı ve dokunma hissi ayrıca cihaz üzerinde değerlendirilmelidir. Yerel sunucu varsayılan olarak yalnızca bilgisayardan erişilebilir; bu prototip henüz internette yayımlanmadı.

## Bu sürümde

- Farklı hareket, gövde, kalkan ve başlangıç silah seviyesine sahip üç gemi.
- Pulse ve uzun ışın darbeleriyle ateş eden delici Laser; üç görsel/işlevsel geliştirme seviyesi. Laser her atışta ayrı bir ses çıkarır; Seviye III üçlü atış açar.
- Maden damarları görülen ve büyükken parçalara ayrılan asteroidler.
- Farklı kesim, boyut ve toplama halkalarıyla ayırt edilen Ferrit, Kristal ve İridyum; yakın mesafeden kaynak çekme. Küçük, kırmızı izli düşman atışları kaynaklardan ayrı bir görünüm kullanır.
- Gövde/kalkan, kalkan yenilenmesi, sınırlı tamir kitleri ve Nova.
- İlk uçuşun ardından güvenli istasyon: silah/kalkan geliştirme, gövde tamiri, kit hazırlama.
- Silah değişiminde seviye I'e dönüş ve **sadece ödenen yatırımın** yarısının geri alınması.
- İkinci rota, saldıran dronlar, çok yönlü saldırıları olan bir bölüm sonu muhafızı ve kazanma ekranı.
- Prosedürel çizilmiş gemiler, çevre ve efektler; özgün sentezlenen müzik ve silah sesleri.
- Yerel otomatik kayıt; duraklatma, menüye dönme ve arka plana geçişte kaydetme.
- Ölümde son güvenli noktaya dönüş. İstasyondaki alışverişler kontrol noktasında korunur.

## Kayıt

Tarayıcı `localStorage` alanında bir aktif sefer ve bir güvenli kontrol noktası bulunur. Kayıt o tarayıcıya ve açılan adrese özeldir. Yeni sefer mevcut aktif seferin yerine geçer. Uçuş kaydı; madenler, düşmanlar, mermiler ve rastgele üreticinin durumunu birlikte saklar. Böylece aynı kaynakların yeniden yüklemede çoğaltılması önlenir. Tarayıcı saklama alanı kullanılamazsa oyun uyarı gösterir ve mevcut oturum içinde devam eder. Bulut kayıt yoktur.

## Doğrulama

Node.js 18 veya sonrası ile:

```sh
node --test tests/*.test.mjs
```

Testler satın almanın atomikliği, silah değişimiyle maden çoğaltılamaması, ücretsiz gemi seviyesinin sökülememesi, kalkan/gövde hasarı, tamir tüketimi, seviye sınırları, kayıt verisi ve rastgele dizinin devamlılığını denetler. Laser testleri delici atışın her hedefe bir kez hasar vermesini, hızlı atışların küçük hedefleri atlamamasını ve kayıt yüklenince aynı hedefe yeniden hasar yazılmamasını kapsar.

## Silah ve maden geliştirme planı

Kaynak tanımları `src/resources.js` içinde tutulur. Envanter ve kayıt yükleme bu listedeki etkin kaynakları kullanır; eski kayıtta bulunmayan bir kaynak sıfırla başlar. Kor taşı ve Nova çekirdeği parçaları şimdilik tasarım listesinde tutulur, rastgele ganimete eklenmez.

Güdümlü füzeler sonraki silah adımıdır: Ferrit gövde/başlık, İridyum yönlendirme geliştirmelerinde kullanılabilir. Magma ve Plasma ile Kor taşı; Microwave ile Kristal/İridyum ekonomisi genişletilecek. Yeni bir maden, ayrı bir karar veya silah davranışı gerektirdiğinde eklenir. Her silah için yeni para birimi üretmek hedef değildir.

Nihai mobil sürüm için Godot 4 ve GDScript öneriliyor. Bu tarayıcı uygulamasının sahneleri ve oyun kodu Godot'a uyarlanacak; otomatik bir dönüştürme yapılmış değildir. Prototip, kontrol ve silah hissi için karşılaştırma sürümü olarak korunur.

Motor kurulumu, ilk yerel sefer ve sonraki füze/silah adımları [Godot'a geçiş önerisinde](./GODOT_ROADMAP_TR.md) kayıtlıdır.

## Sonraki kapsam

Bu ilk sürümde Magma, Microwave, Plasma, yan silahlar, güdümlü füzeler, uzun kampanya, gemi açılımları ve iki kişilik rekabet yoktur. Bunlar [tasarım taslağında](./GAME_DESIGN_TR.md) yer alan sonraki aşamalardır. Öncelik gerçek telefonda kontrol hissini ve ilk döngünün eğlencesini değerlendirmektir.

**Mobil0.10:** Sol/sağ sürükleme, arka plansız bildirimler, kısa titreşim ve gemiyi izleyen çok katmanlı parallax. Duraklatma ekranında Titreşim/Derinlik anahtarları var. Android test APK’si üretildi; [Android kurulum notları](./godot/ANDROID_BUILD_TR.md).
