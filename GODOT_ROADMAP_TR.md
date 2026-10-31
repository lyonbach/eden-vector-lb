# Galaxy Miner — Godot'a Geçiş Önerisi

Godot 4.7.2 kuruldu. Yerel oyun `godot/project.godot` altında çalışıyor. 0.5 sürümünde 100 × 10 stage kampanya akışı, üç bakım durağı/stage, tekrarlanan bosslar, gövde ödülleri, Prizma ve magnet/refit mevcut. İlk hedef cihaz iPhone. Güncel çalıştırma ve denge bilgileri [yerel oyun rehberinde](./godot/README_TR.md), cihaz kurulumu [iPhone hazırlık rehberinde](./godot/IOS_BUILD_TR.md). Tarayıcı prototipi karşılaştırma sürümü olarak korunuyor.

## Başlangıç

- macOS için kararlı Godot 4 **standart Universal** sürümü ve GDScript.
- Resmî paket arşivden çıkarılarak çalıştırılır. .NET sürümüne ihtiyaç yok.
- Mobil dışa aktarma aşamasında Godot dışa aktarma şablonları; Android için Android SDK/JDK, iPhone için macOS/Xcode kurulumu gerekir.
- [Resmî macOS indirme sayfası](https://godotengine.org/download/macos/)
- [Android dışa aktarma](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html)
- [iOS dışa aktarma](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html)

## İlk Godot kilometre taşı: aynı kısa sefer

İlk hedef; mevcut üç gemi, Pulse, darbeli Laser, madencilik, güvenli istasyon ve muhafız karşılaşmasını Godot'ta aynı hisle oynatmak. Yeni içerik üretiminden önce iki sürüm karşılaştırılır.

Önerilen sahneler: ana menü, uçuş sahnesi, oyuncu gemisi, asteroid, drone, maden parçası, Pulse/Laser atışı, muhafız, uçuş göstergeleri ve hangar.

Gemi özellikleri, silah tanımları, geliştirme tarifleri ve madenler ayrı Godot kaynaklarında tutulur. Dokunma, klavye ve ileride oyun kolu aynı hareket girdisine bağlanır.

JavaScript kodu ve Canvas çizimleri GDScript ve Godot çizim/sahne sistemlerine uyarlanır; tek tuşla otomatik dönüştürme varsayılmaz. Tasarım, denge değerleri, renkler, siluetler ve test edilmiş oyun kuralları başlangıç referansıdır. Tarayıcı kayıtlarının Godot'a aktarılması ayrıca ele alınır; mevcut yerel kayıtlar silinmez.

## Kullanıcı geri bildirimiyle kesinleşen silah/görsel yönü

- Laser, kesintisiz bir çizgi yerine aralıklı uzun ışınlar ateşler. Her atış ayrı bir “ciuv” sesi çıkarır, sıralı hedefleri deler ve aynı hedefe bir kez hasar verir. Üst seviyede üçlü açı korunur.
- Güç ve ilerleme geri bildirimi: Godot 0.3'te Laser başlangıç hasarı azaltıldı. I–III tek ışın, IV iki ışın, V üç ışın kullanır. III/IV/V sırasıyla 2/4/6 tamamlanmış stage ister; maliyetler de kademeli yükselir.
- Madenler iri, kesimli ve halkalı toplanabilir objelerdir. Her türün kendi silueti ve kısa etiketi vardır.
- Düşman mermileri daha küçük, sıcak kırmızı ve yönlü izli görünür. Kaynakların okunurluğu yalnızca renk farkına dayanmaz.

## Sonraki silah ve kaynak sırası

1. **Güdümlü füze — ilk sürümü eklendi:** Yardımcı silah yuvası, hedef seçimi, dönüş kabiliyeti, füze adedi ve hasar gelişimi. Ferrit gövde/başlık, İridyum yönlendirmede kullanılıyor. Gerçek telefon ve oyun dengesi testleri sürüyor.
2. **Yan silahlar — 0.4'te ilk sürüm eklendi:** Side Pulse / Side Laser, üçer kademe ve ayrı bir yan yuva. Ana silah ve füze birlikte kalır. Silah ailesi değişiminde yatırımın yarısı geri verilir ve yeniden takma gerekir. Side Plasma ve reaktör bütçesi sonraki aşamadadır; henüz uygulanmadı.
3. **Magma, Microwave, Plasma:** Davranışları birbirinden ayrılır. Magma ve Plasma ile Kor taşı; Microwave ile Kristal/İridyum ekonomisi genişler.
4. **Nova üretimi:** Nadir çekirdek parçaları ve taşıma sınırı.

Yeni bir maden ancak farklı bir karar yarattığında etkin ganimete eklenir. Kor taşı ve Nova çekirdek parçaları şimdilik tasarım listesinde tutulur. Yeni tarifler ortak kaynakları da kullanır; her silah ayrı bir para birimi gerektirmez.

## Yerel cihaz doğrulaması

İlk Godot seferi gerçek telefonda hareket hissi, parmak altında görünürlük, ekran oranları, ses gecikmesi, kayıt/devam ve yoğun çatışmada akıcılık üzerinden değerlendirilir. Kampanya akışı eklendi; özgün içerik çeşitliliği ve denge cihaz testleriyle büyütülür. İki kişilik mod sonraki aşamadır.

## 0.5 sonrası

Öncelik gerçek oyuncu ve iPhone testi, kaynak gelirinin değerlendirilmesi, yeni boss/çevre aileleri ve diğer ana silahlardır. Kampanya üretim kuralları [kampanya rehberinde](./godot/CAMPAIGN_TR.md).
