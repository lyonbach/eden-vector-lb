# Galaxy Miner 0.6 — Denge notu

Bu bir ilk denge geçişidir; gerçek oyuncu ekonomi ve cihaz testleri sürecek. **1.000 konum için yaklaşık 20,2–34,1 saniye nominal boss süresi** hesaplandı. Model, gereken minerallerin bulunup harcandığını ve Pulse + füze atışlarının tamamının isabet ettiğini varsayar. Yan silahlar, arıza, isabet kaçırma, çevre hasarı ve Nova model dışındadır. Her silah ailesi ve kaynak geliri için gerçek oyuncu verisi gerekir.

- Ana silah 30 güç / 24 hız. Hasar her güç kademesinde bazın %7’si artar; hız kademesi atış sıklığı çarpanına +0,022 ekler.
- İkinci/üçüncü atış G11/G23’te gelir. Hasar atışlar arasında normalize edilir; artış bir anda iki/üç kat olmaz.
- Güç/hız stage eşikleri ve mineral tarifleri `armory.gd`; silah temel verileri `.tres` dosyalarıdır.
- Reaktör +0,025 baz güç/kademe, ödül gövdesi +0,02/nesil. Önceki yükseltmeler tekrar tekrar çarpılmaz.
- Boss canı `1400 × (1 + toplam_stage_konumu × 0,045)`. Stage ve galaksi sınırında monoton artar. Saldırı hasarı, yoğunluğu ve takviyeleri ayrıca ölçeklenir.
- Füze I/II/III için 0/2/5 stage; ana silahtan ayrı yuva. Side Plasma 2/4/7 stage ister.
- Tamir ve tam kalkan mineral harcar. Uçuş tamiri sınırlı, soğuma süreli ve kuşakta kapalıdır. Boss/durak ücretsiz iyileştirmez.
- Ağır gövde hasarı satın alınmış seviyeleri silmeden en çok üç arıza yaratır. Hangar tamiri arızayı giderir. Kalıcı downgrade veya ölümde tüm silahları sıfırlama yoktur.
- Dört mineral: FE yaygın, KR orta, IR nadir, CO çok nadir. Özel asteroidler alternatif CO kaynağıdır. Durakta gerideki madenler kaybolur.
- Geçit kuşağı 32–44 sn, oyuncunun manevra yapabileceği hareketli boş koridorlar, sınırlı hız/yoğunluk. İlk geçişlerde daha geniş boşluk vardır.

`tests/test_campaign.gd`, aynı modelin 1.000 satırlık CSV’sini `tests/.tmp/campaign/balance.csv` içinde üretir. İlk hedef: ilk iki galakside tamir/yükseltme seçimi anlamlı mı, nadir maden yeterli mi, farklı silahlar oynanabilir mi? Bu sorular otomatik TTK hesabıyla tek başına çözülmez.
