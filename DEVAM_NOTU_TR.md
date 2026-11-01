# Galaxy Miner — Devam notu

1 Kasım 2026. Güncel sürüm **Godot 0.7 / Yeni Yurt**, dal `codex/yeni-ufuk-06`. Kullanıcı yaratıcı müdahaleleri ve bu dalda GitHub’a yüklemeyi yetkilendirdi. Hedef iPhone; native Mac sürümü oynanabilir. Gerçek cihaz paketi/Apple imzası henüz yok.

## Güncel kaynaklar

- Kapsam ve yeni kurallar: `godot/REVISION_07_TR.md`.
- Çalıştırma/kayıt: `godot/README_TR.md`.
- Hızlı test: `hileli-deneme.command`, F2; `TEST_MODU_TR.md`.
- İlk iki galaksi görevleri ve altı modül: `scripts/scenario.gd`.
- Manuel `manual` kaydı sadece hangar/stage/galaksi sonu düğmesi veya F5 ile yazılır. `active` otomatik oturumdur; ölümden ücretsiz dönüş sağlamaz. Eski şema3 checkpoint manuel yüklenebilir. Kayıt şema4.
- 3 yedek kredi; kayıpta 1 krediyle yedek gövde, kargo −%25, satın alınmış kademeler korunur, mevcut uçuş yeniden başlar. 0 krediyle ölüm Game Over. Kapsül kurtarma ve galaksi zaferi birer kredi, görev ödülleri tek seferlik.
- Dört özgün arka plan, altı bölge görünümü; beş farklı boss SVG gövdesi ve hareket ailesi, altı düşman SVG’si, iki organik yaratık. SVG üretimi `tools/build_combat_art.py`. Resim istemleri `assets/backgrounds/GENERATED_ASSETS.md`.
- İlk iki galaksi örnek görev dizilimine ve altı kısa olay sahnesine sahip. Kampanya genelinde 10 hikâye başlığı; finalde üç resimli uzun sayfa. Kalan 98 galaksi kural tabanlıdır; 1.000 benzersiz el yapımı stage değildir.
- Kuşak düzensiz, hızlı çarpışmada bile hasarlı ve ölümcül. Test panelindeki kuşak düğmesi ölümsüzlüğü açıkça kapatır. Panel **Kayıt/Kredi** sekmesinde ölüm ve manuel kayıt denenebilir.
- `lb/music` dalı `d0a7040` commitinden gelen on müzik özgün SHA’larıyla korunur. `assets/audio/music_sources.json`, `tools/build_music.py` ve PCM testleri bunları korur. Efektler önceden iyileştirilmiş katmanlı seslerdir.
- Altı ana silah, 30 güç/24 hız, G11/G23 çoklu atış; üçer yan silah/füze kademesi; magnet/reaktör/refit; dört mineral; ücretli sınırlı onarım; ağır hasarda geçici arıza. Önceki ayrıntılar `REVISION_06_TR.md`.

## Doğrulama ve sınırlar

Yeni revizyon54, çekirdek40, kampanya52, önceki revizyon47, test konsolu45, mobil117 kontrol; dört ses testi. Görseller gerçek native Godot’ta desktop ve telefon oranında kontrol edildi. Tam uzun kampanya ekonomi ve zorluk değerlendirmesi oyuncuyla yapılmalı; teorik boss DPS modeli bunu garanti etmez.

Önceki nominal rota/boss/hangar hesabı 67–80 saat (gerçek oyuncu ölçümü değil); yeni modüller, okuma ve ölüm/tekrar süreleri bunu değiştirir. Öncelik ilk 15–30 dakika ve ilk iki galaksinin eğlencesi/ekonomisi; sonra benzersiz içerik genişletilmeli. İki kişilik mod, bulut kayıt ve 100 el yapımı galaksi tamamlanmış değil.

Normal oyun `user://galaxy_miner`; hileli sürüm `user://galaxy_miner_test`; otomatik test/önizleme `godot/tests/.tmp`. Gerçek oyuncu kayıtlarını silme. Web prototipi arşiv olarak korunur.
