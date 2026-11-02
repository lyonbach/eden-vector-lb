# Galaxy Miner1.0.2 — Dokunmatik metin kaydırma

Rehber, Kaptan Sicili, hikâye ve uzun modül metinleri parmakla yukarı/aşağı kaydırılabilir. Masaüstünde sol düğmeyle sürükleme eklenir; fare tekerleği, kaydırma çubuğu ve trackpad hareketi korunur. Tarayıcı prototipinin rehberi açıkça dikey dokunmatik kaydırma kullanır.

İki neden giderildi: motorun metin kaydırması emüle fare hareketi bekliyordu; uçuşun çoklu dokunması için bu emülasyon kapalıdır. Ayrıca eski düğme yakalaması, rehberin altındaki menü düğmelerinin dokunuş almasına izin veriyordu. `TextDragScroll` yalnızca isabet testinden geçen metin alanındaki parmağı izler; `TouchActionButton` ilk dokunuşu artık gerçek GUI isabetiyle alır. Genel fare emülasyonu açılmaz. Bırakma/iptal, panelin kapanması ve odak kaybı sahipliği bırakır.

Yeni153 kontrol:iki telefon boyutunda altı dil, rehber/sicil sonuna erişim, ikinci parmak, iptal/kapatma, arka menüye geçmeyen dokunuşlar, fare/trackpad, hikâye ve modül metni. Mevcut testlerle birlikte1695 oyun kontrolü ve4PCM testi geçti. Native görüntüde rehberin son paragrafına parmak sürüklemesiyle erişim altı dilde doğrulandı. Mobil paketler ayrıca doğrulanır. Sefer biçimi ve oyun dengesi değişmez.

Sürüm1.0.2/build12; kaynak dalı `codex/final-1-0`. Arkadaşlarla paylaşım: [rehber](../TEST_PAYLASIM_TR.md).
