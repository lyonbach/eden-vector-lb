# 0.9 — Kaptanlar

2 Kasım 2026. Bu sürüm boss kimlikleri, saldırıları ve kaçış görselini tamamlar; 0.8.1 son dalga temizliği korunur.

## Yüz galaksi, yüz kaptan

- Her galaksiye ayrı kaptan adı, portre dosyası, gemi çizimi ve silah eşleşmesi atanır. İlk hikâye kaptanları Varkon/Orvex aynı kimliklerle kalır.
- 100 portre: 20 farklı insan/robot/uzaylı yüz türü ve beş kişisel görünüm. Baş şekli, gözler, maske, anten, implant ve izler değişir. Aynı yüzün yalnızca rengi değiştirilmez; türler yeniden kullanılır fakat kaptanların dosyası ve kimliği ayrıdır.
- 100 boss gövdesi: 10 ana mimari × 10 yapısal düzen. Aynı galaksinin kaptanı ilk dokuz stagede geri gelir; ilerleyen stagelerde podlar ve baskı artar.
- Özgün SVG kaynakları `assets/bosses/portraits`, `assets/bosses/ships`; üretici `tools/build_boss_roster.py`. Görseller dış servisten alınmadı. Çalışırken yalnızca son altı portre/gövde önbellekte tutulur.

## Boss silahları

10 ana silah × 10 destek sistemi 100 ayrı fizik/zamanlama eşleşmesi oluşturur. Bu, 100 bağımsız elle yazılmış saldırı motoru değildir; ortak sınırlı bileşenlerin farklı birleşimleridir.

| Ana silah | Davranış |
|---|---|
| Kızıl Yelpaze | Hedefe dönük yayılım |
| Pulsar Taraması | Taranan atış dizisi ve uyarılı ışınım şeridi |
| Yörünge Halkası | Güvenli açıklıkları olan radyal atışlar |
| Çift Makas | İki yana ayrılan çatallı atışlar |
| İyon Mızrakları | Hızlı, dar iğneler |
| Avcı Torpidoları | Sınırlı süre hedefe dönen torpidolar |
| Geçit Mayınları | Önce kurulan, yavaş ilerleyen dikenli mayınlar |
| Sarmal Akıntı | Eğrilen enerji atışları |
| Korona Küreleri | Daha yavaş, iri enerji küreleri |
| Ray Yaylımı | Ardışık gecikmelerle gelen hızlı darbeler |

Destekler: standart, ışın, güdüm, spiral, ayrışma, frenleme, şok, çapraz, yankı ve rezonans. İlk on galaksi ana silahları tanıtır; sonraki gruplarda destekler farklılaşır. Güdüm sınırlı süre/çevirme hızına sahiptir. Ayrışan mermi yalnızca bir kez ikiye bölünür. Atış/ışın şarjları önceden gösterilir; boss yenilince henüz ateşlenmemiş kendi şarjları iptal olur. Başlamış atış ve tehlikeler son dalga kuralıyla temizlenir.

Canlı düşman mermisi üst sınırı160, ışın/çevre tehlikesi sınırı4. Mevcut boss canı ve aşama hasar eğrisi değişmedi; yeni saldırı düzenlerinin gerçek oyuncu zorluğu ayrıca incelenecek.

## Kaçış ve son yıkım

İlk dokuz stage’de boss gövdesinde büyük ateş topu/patlama oluşmaz. Küçük kıvılcım, elektrik arkı ve dumanla hasar gösterilir. Korumalar/atışlar temizlenirken hasarlı gövde görünür kalır; sonrasında konuşarak kaçış yapar. **Yalnızca onuncu stage’de** gövde tamamen patlar. Bekleyen hasarlı durum kaydedilip yüklenebilir. Son dalga bitmeden galaksi/stage ödülü verilmez.

## Asteroid kırıntıları ve gemi adları

Asteroid patlaması ve çarpışmasında 8–18 küçük, 0,7–2,3 piksel taş kırıntısı ve dört hafif toz izi çıkar. Ömürleri yaklaşık0,22–0,65sn; mineral halkası, parıltı etiketi veya çarpışması yoktur. Büyük fiziksel asteroid parçaları ve madenler farklı nesnelerdir. Kozmetik parçacıklar ayrı efekt rastgele üreticisini kullanır; maden sırasını değiştirmez. Toplam parçacık üst sınırı450 korunur.

100 ödül gemisinin sayısız, farklı görünen adları vardır: Aurora, Bastion, Prizma, Seren, Anka, Şafak, Poyraz… İlk Sabah. Kaydedilen `relic_NNN` kimlikleri değişmez; eski gövde, yükseltme ve özel silah yatırımları korunur.

## Doğrulama

- Yeni120 kontrol; önceki521 ile toplam641 Godot kontrolü. Önceki testte erken patlama beklentisi hasarlı/patlamasız kaçışa güncellendi.
- 100 öfkeli boss düzeninde mermi ve son dalga denetimi: 0 takılma; tepe66/160 düşman mermisi; son tehdidin temizlenmesi en çok8,05sn (sabit koşullarda).
- 100 kaptan/100 silah eşleşmesi; 200 görselin yüklenmesi ve isimlerin kayıt uyumu doğrulandı. Native masaüstü ve telefon oranında portre, saldırı, kaçış ve final patlaması görüntülendi.
- iOS ayarından oluşturulan veri paketinde 200 boss görseli ve son galaksi sahnesi yüklendi; test/hile araçları paket dışında kaldı. Bu **PCK veri paketi**, kurulur iPhone uygulaması değildir.
- Dört PCM ses testi müzik/efekt kaynaklarını doğrular; `lb/music` müzikleri değiştirilmedi.

## iPhone durumu

Yatay dokunmatik oyun, iki parmak, güvenli alan, kayıt ve telefon arayüzü hazır ve masaüstü girdi/yerleşim testlerinden geçti. Fiziksel iPhone performansı henüz ölçülmedi.

**2 Kasım cihaz güncellemesi:** Resmi Godot4.7.2 iOS şablonu kuruldu; mobil doku içe aktarma ayarı eklendi. Xcode27.1 ile imzalı 0.9.0/build7 üretildi ve fiziksel iPhone Air’e kurulup başlatıldı. Depodaki Team ID boş kalır. Menü/dokunmatik/performans cihaz turu ayrıca takip edilir. Ayrıntılar: `IOS_BUILD_TR.md`.
