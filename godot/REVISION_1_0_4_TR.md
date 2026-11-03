# Galaxy Miner 1.0.4 — Gemiye bağlı özel silah

Açılmış ödül gemisi, yeniden takıldığında kendi özel silahını otomatik kuşanır. Bu davranış galaksi sonu ödülünde, krediyle aynı veya başka gemiyi almada ve başlangıç gemisinden eski ödül gemisine dönüşte ortaktır. Başka bir geminin standart silahı yeni seçilen özel gövdeye taşınmaz. Standart silahlar hangarda isteğe bağlı olarak seçilebilir; özel silah döngüden kaldırılmaz.

Kayıtlı güç, atış hızı, harcanan maden, çekirdek kademesi ve etkinleştirme tercihi mevcut gemiye özel kayıttan geri gelir. Geliştirmelerin anahtarı zaten gövdeye bağlıydı; hata geri dönüşte özel silahın takılmamasıydı. Var olan kayıtlar kullanılmaya devam edilir; seferi baştan başlatmak gerekmez. Önceki sürümde standart silahla kaydedilmiş bir ödül gemisi, yeniden gemi seçilince özel silahını kuşanır. Oyuncunun bilerek seçmiş olabileceği standart silah tercihi kayıt yüklenirken zorla değiştirilmez.

509 yeni kontrol; tüm 100 ödül gövdesinde başlangıç gemisine ve diğer ödül gemisine geçiş, kayıt yükleme, ayrı güç/hız/çekirdek/modül yatırımı, standart silah döngüsü ve gerçek özel atışların biçim/etki kimliğini doğrular. Dokunmatik uçtan uca testte gerçek hasarla gemi kaybedilir, bir başlangıç gövdesi alınır, tekrar kaybedilip kayıt yüklenir ve eski ödül gemisi seçilir. Kredi harcama ve sahip olunmayan gövde sınırı korunur. Düzeltmeden önce hata yeniden üretildi. Mevcut testlerle toplam 2358 oyun kontrolü ve 4 PCM testi geçti.

Sürüm 1.0.4/build14; kaynak dalı `codex/final-1-0`. Kayıt şeması, yükseltme maliyetleri ve hasar dengesi değiştirilmedi. Mobil paketler ayrıca doğrulanır; fiziksel Android oynanış testi yapılmadı.
