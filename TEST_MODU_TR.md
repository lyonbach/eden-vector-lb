# Galaxy Miner — tek geçici test modu

**GalaxyMiner-F6-Test.command** dosyasına çift tıkla. Pencere başlığı **Galaxy Miner 1.5.0 — Akış Testi / F6** olur.

- **F6 / GEÇ:** kalan uçuşu tahmini ortalama maden ve gerçek ücretli tamir gerektiren aşınmayla tamamlar. Hangarda geliştirmeleri kendin satın alırsın. F6 kullanmadan normal oynayabilirsin.
- **F2:** yardım, yeni test seferi ve kayıt seçeneklerini açar. Mac işlev tuşu parlaklık değiştiriyorsa Fn+F6 kullan veya GEÇ düğmesine bas.
- **KEŞİF SİNYALİ:** ikinci hangarda yüzey, mağara veya kurtarma seçimi çıkınca KEŞFİ OYNA ile gerçek görev açıklamasına gir. F6 seçim ekranını atlamaz. ANA ROTADA KAL dersen aynı durakta KEŞİF menüsünden tekrar seçebilirsin.
- Galaksi sonundaki gemi seçimini oyuncu yapar. Yetersiz donanımla 180 saniyeyi aşan boss tahmininde otomatik zafer verilmez; gerçek savaşı oynayabilir veya kaydından farklı donanımla devam edebilirsin.

Ölümsüzlük, bedava mineral, otomatik yükseltme veya ikinci bir test konsolu yoktur. Bu, refleksleri ölçen bir otopilot değildir. Tahmin varsayımları ve sınırları [1.5 notlarında](godot/REVISION_1_5_TR.md).

Ekonomiyi sıfırdan değerlendirmek için mevcut seferini bir kayıt yuvasına kaydet, sonra F2 üzerinden yeni sefer aç. Mevcut test kayıt alanı `user://galaxy_miner_flow13_test` olarak korunur; normal oyun kayıtlarından ayrıdır. **play-godot.command** normal oyunu açar. Test araçları mobil pakete dahil edilmez.

## Arkadaşın kendi bilgisayarında

Bu dalın bütün dosyalarını ZIP indirip aç: `codex/mission-mobile-1-5`. Godot 4.7.2 kurulu olmalı. Mac’te **GalaxyMiner-F6-Test.command**; Windows’ta resmi Godot çalıştırıcısını proje köküne **Godot.exe** adıyla koyup **GalaxyMiner-F6-Test.bat** aç. Godot PATH üzerinde `godot` adıyla varsa ayrıca dosya kopyalamak gerekmez.

Diğer sistemlerde proje kökünden: `godot --path godot --script res://tools/flow_test_session.gd`. İlk kullanımda editörde `godot/project.godot` projesini içe aktar.

Pencere başlığında **Akış Testi / F6** yazmalıdır. **play-godot.command** normal oyundur; hızlı geçiş içermez. Test panelindeki yeni sefer ve kayıt seçenekleri test profilini kullanır. Gezegen/mağaralarda F6 seçersen görev özetlenir; manevra zorluğunu görmek için normal oyna.
