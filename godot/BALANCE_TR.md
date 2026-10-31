# Galaxy Miner 0.5 — Güç ve ilerleme dengesi

Bu ilk sayısal denge geçişidir. Gerçek oyuncu, isabet oranı ve iPhone performansı testleriyle ayarlanacaktır. Tablodaki süreler sabit hedefe bütün ana atışların ve füzelerin isabet ettiği teorik hesaptır; yan silahlar ve Nova hesaba katılmaz. Oyuncunun gerekli kaynakları bulup tabloda belirtilen donanıma ulaştığı varsayılır. Bu bir kazanma garantisi veya oynanmış 1.000 bölüm ölçümü değildir.

## İlk bölümlerdeki güç sıçraması

- Pulse II: yaklaşık 90 hasar/sn yerine 47,6; ilk yükseltme artık mermi adedini aniden ikiye çıkarmaz. Pulse V toplam potansiyeli yaklaşık 115 hasar/sn.
- Laser I–III tek ışın, IV çift, V üçlü kalır. IV/V aralığı uzatıldı; toplam potansiyel yaklaşık 76/110 hasar/sn.
- Ana silah III/IV/V, 2/4/6 tamamlanan **stage** ister. Üç bakım durağını geçmek bir stage tamamlama sayılmaz.
- Füze I/II/III için 0/2/5 stage gerekir; çift salvo yalnızca III. kademede açılır. Füze hasarı ve ateş aralığı da kademeli ayarlandı.
- Side Pulse/Side Laser eşikleri artık tamamlanan stage üzerinden hesaplanır.

## Uzun kampanya

- Boss canı galaksi sınırında aşağı düşmez. İlk galakside oyuncunun donanım gelişimini izler, sonra toplam stage konumuyla doğrusal artar.
- Reaktör kademesi temel hasara +0,06 ekler; önceki yükseltmeleri tekrar tekrar çarpmaz. Galaksi/stage sınırı gelişimi denetler.
- Gövde refiti +5 azami gövde verir. Magnet beş kademede +175 alan kazanır; toplam alan 420 ile sınırlıdır.
- Yeni gövdelerin kalite, hız, kalkan ve rollerine göre farkları vardır. Ana/yan silah, füze ve refitler galaksi geçişinde taşınır.
- Düşman hızları, salvo sıklığı, mermi sayısı, eşzamanlı patlamalar ve parçacıklar sınırlıdır. Son galaksilere doğru çeşitlenen düzenler ve takviyeler kullanılır.

## Örnek nominal yükler

| Galaksi / Stage | Gövde | Pulse | Reaktör | Boss canı | Ana + füze hasar/sn | Teorik boss süresi |
|---|---|---|---|---:|---:|---:|
| 1 / 1 | kestrel | 2 | 0 | 1300 | 56.7 | 22.9 sn |
| 1 / 5 | kestrel | 4 | 0 | 2820 | 103.0 | 27.4 sn |
| 1 / 10 | kestrel | 5 | 1 | 4949 | 143.9 | 34.4 sn |
| 2 / 1 | relic_001 | 5 | 2 | 5014 | 160.9 | 31.2 sn |
| 10 / 10 | relic_009 | 5 | 19 | 10835 | 370.0 | 29.3 sn |
| 50 / 10 | relic_049 | 5 | 99 | 36995 | 1374.9 | 26.9 sn |
| 100 / 10 | relic_099 | 5 | 199 | 69695 | 2631.0 | 26.5 sn |

Tüm 1.000 konum için aynı modelde yaklaşık 22,9–34,4 saniyelik bir aralık elde edildi. Başlangıç Kestrel gövdesi yüksek reaktör/refit yatırımıyla son galakside teorik olarak kullanılabilir kalır; üstün gövde seçimi özellikle savunma ve manevrada önemini korur.

CSV, `tests/test_campaign.gd` çalıştırıldığında `tests/.tmp/campaign/balance.csv` içinde tekrar üretilir. Kaynak geliri ve gerçek satın alma tercihleri bu hesapta sabitlenmez; sonraki oyuncu turunda özellikle bunlar izlenmelidir.
