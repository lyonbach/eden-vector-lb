# Galaxy Miner 1.0.3 — Yedek gemi ve ilk dokunuş

Gemi kaybından sonra kullanılan standart açılır liste kaldırıldı. Seçim, dokunmatik filo ekranında gemi resmi, özellikleri ve önceki/sonraki düğmeleriyle yapılır. Kapat veya Escape, seçimi değiştirmeden kayıp ekranına döner. “Bu gemiyi seç” yalnızca tercih belirler; kredi, “Yedek gemi al” ile bir kez harcanır. Maden kaybı ve donanım koruma kuralları aynıdır. Kredisiz Game Over ve sahip olunmayan gemi sınırlamaları korunur. Ekran boyutu değişince bekleyen seçim korunur.

Dokunmatik düğmelerin bırakma olayı artık GUI üzerinden tamamlanır; böylece motorun tuttuğu parmak odağı da temizlenir. Uçuş etkinleşirken başlangıç basışı eksik kalan bir parmak, ilk boş alan sürüklemesinde kontrolü devralabilir. Mevcut pilot parmağı ikinci parmakla değiştirilemez; yetenek düğmeleri ve diyaloglar kendi dokunuşlarını korur. Genel fare emülasyonu kapalı kalır.

154 yeni kontrol; iki telefon boyutu, altı dil, 103 gemiye erişim, vazgeçme/seçme, iptal edilmiş satın alma, tek kredi harcama, Game Over, aynı parmak numarasıyla ilk uçuş hareketi, eksik basıştan toparlanma, gerçek konum değişimi, çoklu dokunma, duraklama sonrası kontrol ve Escape kapsamını içerir. Mevcut testlerle toplam 1849 oyun kontrolü ve 4 PCM testi geçti. Gerçek Godot penceresinde seçim ekranı ve geri dönüş görüntülendi. Android cihazında fiziksel oynanış testi yapılmadı.

Sürüm 1.0.3/build13. Sefer kayıt biçimi ve oyun dengesi değiştirilmedi. Kaynak dalı: `codex/final-1-0`.
