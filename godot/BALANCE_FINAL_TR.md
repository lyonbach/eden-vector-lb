# Galaxy Miner 1.0 — Denge ve test raporu

## Zorluk

| Yeni sefer | Gelen hasar | Hedef canı | Saldırı temposu | Düşman mermisi hızı | Puan |
|---|---:|---:|---:|---:|---:|
| Keşif | 0,75× | 0,85× | 0,90× | 0,90× | 0,80× |
| Standart | 1× | 1× | 1× | 1× | 1× |
| Usta | 1,20× | 1,15× | 1,10× | 1,08× | 1,25× |

Standart, önceki sürümün ekonomisi ve çatışma tabanını korur. Usta'da can yığınları ve aşırı hızlı mermiler yerine dört küçük baskı birlikte artar. Kaynak kazanımı ve alışveriş fiyatları değişmez; tamir bütün zorluklarda mineral harcar. İlk gemilerin motor/kalkan/ateş uzmanlıkları korunur. Güç120 ve atış100 araştırmaları 100 galaksi boyunca açılır; yeni gövdeye geçmek zorunlu değildir.

## Uzun sefer ekonomisi

`tools/audit_campaign.gd`: 20.000 gerçek asteroid ganimet örneği, üç zorluk, üç tohum, üç toplama/hasar profili, üç başlangıç gemisi ve eski gemi/ödül filosu tercihleri. Toplam **162 senaryo, 162.000 stage adımı, 16.200 galaksi kontrol noktası**. Model satın alma, onarım, Dünya yardımı ve araştırma maliyetlerini gerçek oyun fonksiyonlarından hesaplar.

| Zorluk | Senaryo | Mineral yüzünden yapılamayan model tamiri | Öngörülen boss süresi | G120/H100'e galaksi100'de ulaşan |
|---|---:|---:|---:|---:|
| Keşif | 54 | 0 | 14,4–44,5 sn | 50/54 |
| Standart | 54 | 0 | 16,9–55,3 sn | 52/54 |
| Usta | 54 | 0 | 19,5–66,3 sn | 44/54 |

Hiçbir senaryo çift araştırma tavanına galaksi100'den önce ulaşmadı. Diğer16 senaryo son noktada bir güç/atış kademesi geride kalır; daha çok bakım yapan oyuncunun bütün dalları aynı anda bitirmesi zorunlu değildir. Uzman gövde sınırları nedeniyle araştırılmış bazı ek yönler mevcut gemide etkin olmayabilir; filo yatırımı kaybolmaz.

Bu simülasyon hareket, isabet hatası, gerçek ölüm ve insan alışveriş kararlarını oynatmaz; belirtilen hasar/toplama oranlarını varsayar. Boss süreleri toplam potansiyel ateşten hesaplanan tahminlerdir. 100 galaksinin insan tarafından bitirildiği veya mobil FPS'in ölçüldüğü anlamına gelmez. İlk gerçek 15–30 dakika ve ileri seviye cihaz geri bildirimi hâlâ en değerli denge ölçümüdür.

## İşlevsel doğrulama

Mevcut çekirdek, kampanya, kayıt, satın alma, gemi uzmanlığı, silah, dokunmatik, parallax, son dalga ve test aracı kontrolleri yeniden çalıştırılır. Ek son sürüm testleri zorluk, eski kayıt göçü, puan tekrarını engelleme, kalıcı başarımlar, altı dilde arayüz, çevrilmiş hikâye ve 100 galakside sahne ilerlemesini denetler. **1.542 oyun kontrolü ve4 PCM dosya testi geçti.** Boss denetiminde300 durumun tamamı geçti; tepe66/160 düşman atışı ve en uzun8,05sn son tehdit temizliği. Yoğun ateşte60/60 durum geçti; en düşük çıktı modelin%94,9’u ve tepe80/200 oyuncu mermisi.

`audit_fleet_fire.gd` gerçek dünya atış döngüsünü 60 uç kombinasyonda; `audit_bosses.gd` 100 bossu üç zorlukta son tehdit temizliğiyle sınar. Native telefon oranında altı dilin menü, rehber, hangar ve sicil ekranları, stage1/5/10 ve farklı galaksi görüntüleri ayrıca incelenir. Test/hile kodları mobil paketlerden çıkarılır; dillerin JSON dosyaları pakete alınır.
