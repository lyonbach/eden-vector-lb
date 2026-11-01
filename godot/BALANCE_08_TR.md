# 0.8 denge denetimi

Bu rapor otomatik bir ekonomik projeksiyondur; 100 galaksinin insan tarafından oynanıp bitirildiği anlamına gelmez. Gerçek düşüş kuralları ve satın alma fonksiyonları kullanıldı. Hareket, nişan kaçırma, ölüm ve kargonun ölümde %25 azalması ekonomik modelde simüle edilmedi.

## Yöntem

- `tools/audit_campaign.gd`: galaksi başına 200 gerçek asteroid üretimi/ganimeti (toplam 20.000 örnek). Rota süreleri ve üretim aralıklarından beklenen asteroid sayısı hesaplanır. Üç rastgele tohum, üç profil ve iki filo tercihi: 18 sefer × 1.000 stage = 18.000 ekonomik adım; 1.800 galaksi kontrol noktası.
- Temkinli: asteroidlerin %35’ini yok etme, düşen madenin %40’ını toplama; stage başına kapasitenin %30’u kadar onarım. Orta: %55 / %60 / %18; usta: %75 / %75 / %10. Yan görev başarı varsayımları sırasıyla %45 / %65 / %85.
- Önce onarım/kalkan dolumu, sonra ana silah güç/hız, destekler, reaktör, refit ve uygun galaksilerde yardım/özel çekirdek satın alınır. Yardım ve tamir bedavadır varsayımı yapılmadı.
- Boss süreleri potansiyel hasar modelidir; atış düzenine göre kapsama payı kullanır. Normal insan hataları bu süreleri uzatır.

## Ekonomik sonuçlar

| Profil | Tohum | Filo | Potansiyel boss süresi (sn) | Onarım bütçesi açığı | Güç/hızın birlikte ilk tamamlandığı galaksi |
|---|---:|---|---:|---:|---:|
| temkinli | 17813 | İlk gemi | 24.4–45.3 | 0 | 100 |
| temkinli | 17813 | Ödül gemileri | 19.7–51.3 | 0 | 100 |
| temkinli | 91441 | İlk gemi | 24.2–45.5 | 0 | 100 |
| temkinli | 91441 | Ödül gemileri | 20.0–51.4 | 0 | 100 |
| temkinli | 77383 | İlk gemi | 23.8–45.4 | 0 | 100 |
| temkinli | 77383 | Ödül gemileri | 20.0–51.6 | 0 | 100 |
| orta | 17813 | İlk gemi | 22.3–45.2 | 0 | 100 |
| orta | 17813 | Ödül gemileri | 18.4–50.6 | 0 | 100 |
| orta | 91441 | İlk gemi | 22.3–45.2 | 0 | 100 |
| orta | 91441 | Ödül gemileri | 18.4–50.6 | 0 | 100 |
| orta | 77383 | İlk gemi | 22.3–45.2 | 0 | 100 |
| orta | 77383 | Ödül gemileri | 18.4–50.6 | 0 | 100 |
| usta | 17813 | İlk gemi | 22.3–45.2 | 0 | 100 |
| usta | 17813 | Ödül gemileri | 18.4–50.6 | 0 | 100 |
| usta | 91441 | İlk gemi | 22.3–45.2 | 0 | 100 |
| usta | 91441 | Ödül gemileri | 18.4–50.6 | 0 | 100 |
| usta | 77383 | İlk gemi | 22.3–45.2 | 0 | 100 |
| usta | 77383 | Ödül gemileri | 18.4–50.6 | 0 | 100 |

Bütün senaryolarda ilk gövdeyle devam etme yolu açık kaldı; güç/hız birlikte 100. galaksiden önce tamamlanmadı. Bu, yukarıdaki hasar/toplama varsayımları içindir. Orta/usta profillerde fazla birikim oluşur; diğer silah ailelerine yatırım veya yeniden deneme için pay bırakır. Kayıp yaşayan bir oyuncunun ekonomisi farklı olacaktır.

| Galaksi sonu | Güç | Hız |
|---:|---:|---:|
| 1 | 4 | 3 |
| 10 | 26 | 21 |
| 25 | 43 | 35 |
| 50 | 69 | 57 |
| 75 | 94 | 78 |
| 99 | 119 | 99 |
| 100 | 120 | 100 |

İlk 30 güç / 24 hızın eski ödenmiş kademeleri korunur. Ardındaki kademeler son galaksiye yayılır; maliyet çarpanı kademe başına %1,6 artar. Boss canı buna bağlı ve kademeli olarak ek ×1–×3 araştırma ölçeği alır. Normal asteroid dayanımı bu ölçeğin karekökünü kullanır. Üçlü atış G23’te kalır; sonsuz mermi yelpazesi açılmaz.

## Canlı atış denetimi

`tools/audit_signatures.gd`: 100 özel silah × 350/700 menzil = 200 gerçek 60 Hz fizik denemesi. Sabit, boss büyüklüğünde hedef; 2 saniye ısınma, 6 saniye hasar ölçümü. Karşı ateş ve manevra yoktur.

- Ateş etmeyen/iki menzilde de hasar veremeyen gövde: **0**.
- Her silahın daha uygun mesafesindeki en düşük çıktı: potansiyelinin yaklaşık **%69,7’si**. Geniş savunma düzenlerinin tek hedef bedeli vardır.
- Tepe canlı ana silah mermisi: **127 / 200**. İkincil parçalar ve etkiler ayrıca sınırlandırılır.
- Kor Alevi yakın menzil silahıdır: 350’de etkilidir, 700’de hedefe ulaşmaz. Diğer silah gibi uzaktan kullanıldığında eşit hasar vermesi beklenmez.
- Denetim, özel silah kaynaklarının ortak dizi üzerinden birbirinin hasar/şarjını değiştirebildiği bir hatayı yakaladı; kaynak dizileri ayrıldı ve 200 durum yeniden geçti.

Ham CSV/JSON dosyaları yeniden çalıştırıldığında `tests/.tmp/economy08` altında oluşur. Üretim koduna test kaynağı veya bedava kaynak kancası eklenmez.

## Doğrulama sınırı

İlk 15–30 dakika, gerçek ölüm oranı, oyuncunun maden peşinde aldığı risk ve fiziksel iPhone performansı hâlâ oyuncu testi gerektirir. Bu rapor uzun kampanyada araştırmanın bitmemesi, kaynakla satın alınabilirlik, eski gövde yolu ve atış düzenlerinin çalışması için bir başlangıç ölçümüdür.
