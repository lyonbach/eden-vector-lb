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

Hızlı ilerleme için depo kökündeki `GalaxyMiner-F6-Test.command` veya Windows’ta `GalaxyMiner-F6-Test.bat` kullanılır. F6 ortalama mineral ve aşınmayla uçuşu tamamlar. Geliştirmeler hangarda yapılır. Test girişinde açılış sinematiği devre dışıdır ve ayrı kayıt kullanılır.

## Kontrol sonuçları

19 Kasım 2026 tarihinde Godot 4.7.2 ile mevcut kontroller çalıştırıldı.

- `test_player_profiles.gd` — 56 başarılı, 0 başarısız.
- `test_opening_cinematic.gd` — 0 başarısız. Doğal bitişten uçuşa geçiş, atlama, altyazı, ses seçimi ve odak değişimi denetlendi.
- `test_music14.gd` — 45 başarılı, 0 başarısız.
- `test_final.gd -- --phone-preview` — 729 başarılı, 0 başarısız.
- `test_ui_polish.gd -- --phone-preview` — 569 başarılı, 0 başarısız.
- `test_flow13.gd` — 7.152 başarılı, 0 başarısız. F6 ilerleme, ortalama mineral hesabı, boss ve isteğe bağlı görev geçişleri denetlendi.

Bu kayıt oyun kaynaklarını ve oyuna entegre edilmiş ilk sinematiği içerir. İkinci sinematiğin üretimi sürüyor. Ham video çekimleri ve montaj arşivi yerel üretim klasöründe tutuluyor. Bu yükleme sırasında yeni iPhone veya Android kurulum paketi oluşturulmadı.
