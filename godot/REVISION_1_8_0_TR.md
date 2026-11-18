# Galaxy Miner 1.8.0 · Açılış sinematikli demo

GitHub dalı `codex/intro-demo-1-8-0`.

## Bu sürümde

- İlk hikâye sinematiği yeni seferin başında oynar. Hikâye menüsünden tekrar izlenebilir ve Atla düğmesiyle geçilebilir.
- Sinematik altyazıları Türkçe, İngilizce, İtalyanca, Almanca, İspanyolca ve Rusça dil seçimini takip eder.
- Müzik ve ses efektleri ayrı açılıp kapatılır. Sinematiğin ses kanalları da bu seçimlere uyar.
- Oyuncu profillerinin seferleri, isimli kayıtları ve ilerlemeleri ayrı tutulur. Profil silme işlemi onay ister.
- Yerel skor tablosu profilleri karşılaştırır.
- Kolay, Normal, Zor ve Ekstrem seviyeleri vardır. Zor ve Ekstrem’de patlayan gemi aktif seferin filosundan çıkar.
- Yeni sefer onayı altı dilde gösterilir.
- Aynı dalda F6 hızlı ilerleme modu, Mac/Windows başlatıcıları ve depo kökünde `TEST_MODU_TR.md` kullanım kılavuzu bulunur.

## Çalıştırma

Godot 4.7.2 ile `project.godot` dosyasını açıp ana sahneyi çalıştır. Mac’te depo kökündeki `play-godot.command` aynı oyunu başlatır.

Hızlı ilerleme için depo kökündeki `GalaxyMiner-F6-Test.command` veya Windows’ta `GalaxyMiner-F6-Test.bat` kullanılır. F6 ortalama mineral ve aşınmayla uçuşu tamamlar. Geliştirmeler hangarda yapılır. Test ayrı kayıt kullanır. Yeni seferde açılış sinematiği oynar. F6 veya Atla düğmesi videoyu geçer.

## Kontrol sonuçları

19 Kasım 2026 tarihinde Godot 4.7.2 ile mevcut kontroller çalıştırıldı.

- `test_player_profiles.gd` — 56 başarılı, 0 başarısız.
- `test_opening_cinematic.gd` — 0 başarısız. Doğal bitişten uçuşa geçiş, atlama, altyazı, ses seçimi ve odak değişimi denetlendi.
- `test_music14.gd` — 45 başarılı, 0 başarısız.
- `test_final.gd -- --phone-preview` — 729 başarılı, 0 başarısız.
- `test_ui_polish.gd -- --phone-preview` — 569 başarılı, 0 başarısız.
- `test_flow13.gd` — 7.152 başarılı, 0 başarısız. F6 ilerleme, ortalama mineral hesabı, boss ve isteğe bağlı görev geçişleri denetlendi.

Bu kayıt oyun kaynaklarını ve oyuna entegre edilmiş ilk sinematiği içerir. İkinci sinematiğin üretimi sürüyor. Ham video çekimleri ve montaj arşivi yerel üretim klasöründe tutuluyor. Bu yükleme sırasında yeni iPhone veya Android kurulum paketi oluşturulmadı.

## 19 Kasım · İsabet ve çekim rötuşları

- Hasarda tüm oyun sahnesi kısa ve hafif sarsılır. Gövde hasarı kalkana göre biraz daha güçlü hissedilir. Sarsıntı yaklaşık 0,12–0,18 saniyede söner.
- Çekim menzilindeki mineraller ile gemi arasında mineral renginde ince ışık çizgileri ve gemiye doğru ilerleyen küçük ışık darbeleri görünür. Aynı anda en fazla altı bağlantı çizilir.
- Normal düşman gemilerinin görselleri ilk boyutlarına göre yüzde 16 büyütüldü. İkinci rötuş, yüzde 8’lik ilk artışın üzerine yaklaşık yüzde 7,4 ekler. Oyuncu ve boss ölçekleri korunur.
- Seçilen geminin kartında daha kalın, gemi renginde çerçeve ve belirgin zemin vardır. Seçim dokunma ve fareyle üzerine gelme sırasında da görünür.
- Mermi isabeti asteroidin çarpılan yüzeyinde kısa bir kor izi bırakır. İz taşla birlikte döner ve 0,48 saniyede soğur. Telefonlarda isabet parlaması, kıvılcım ve kor izi yüzde 55 daha büyük çizilir. Buzlu asteroidlerde soğuk mavi palet kullanılır.
- F6 testinde yeni seferin sinematiği ve menüdeki Hikâye seçeneği aktiftir. F2 yardım paneli videoyu duraklatır. F6 veya Atla düğmesi videoyu geçip aynı seferle devam eder.

Godot 4.7.2 ile savaş efektleri 41, telefon arayüzü 593, genel kontroller 729, uçuş kontrolleri 1.323 ve bölüm temizleme geçişleri 23 başarılı sonuç verdi. Bu gruplarda başarısız kontrol yok. Telefon ölçülerinde gerçek OpenGL görüntüsü de incelendi. Fiziksel telefonda bu rötuşların denemesi henüz yapılmadı.

Sinematik/F6 uyarlamasından sonra sinematik kontrolleri hem headless hem gerçek OpenGL penceresinde geçti. F2 ile duraklatma, F6 ile atlama, aynı seferin ve minerallerin korunması denetlendi. Savaş efektleri tekrar 41, hızlı ilerleme testi 7.152 başarılı sonuç verdi. Güçlendirilmiş isabetler 1280×590 ve 844×390 telefon ölçülerinde incelendi.
