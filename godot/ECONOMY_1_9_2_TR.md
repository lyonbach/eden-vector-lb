# Uzun sefer ekonomi ve savaş incelemesi

## Güncel denetim · 7 Aralık 2026

Kampanyada sekiz zorluk, üç toplama ve hasar profili ve altı gemi/silah düzeni incelendi. İlk karşılaştırmada aynı tohumla eski ve yeni ekonomide üçer donanım düzeni kullanıldı. Ardından altı donanımla iki bağımsız deneme çalıştırıldı. Yeni örnek havuzunda 40.960 asteroid yok etme örneği ve 3.072 düşman maden ödemesi var. Senaryolar ilk gövde kaybında duruyor. Krediyle gemi değiştirme ve kayıt yükleme, kampanya ve F6 testlerinde ayrı doğrulanıyor.

| Zorluk | Orta profil, önceki ekonomi | Orta profil, yeni ekonomi | Bağımsız deneme, orta profil |
| --- | ---: | ---: | ---: |
| Kolay | 3/3 | 3/3 | 12/12 |
| Normal | 3/3 | 3/3 | 12/12 |
| Zor | 3/3 | 3/3 | 12/12 |
| En Zor | 2/3 | 3/3 | 12/12 |
| Extreme | 1/3 | 3/3 | 11/12 |
| Insane | 0/3 | 1/3 | 6/12 |
| Hell | 0/3 | 0/3 | 3/12 |
| Impossible | 0/3 | 0/3 | 0/12 |

Tablo, gemi kaybetmeden 1.000 stage tamamlayan model koşularını gösteriyor. Bağımsız denemelerde Kolay’ın düşük toplama ve yüksek aşınma profili 12/12 tamamladı. Yüksek toplama ve düşük aşınma profili sekiz zorlukta toplam 96/96 tamamladı. Sayılar modelde gerçekleşen sonuçları gösteriyor.

Normal’de eş tohumlu orta profilde kristal eksikliği, her bakım durağında ortalama 1,33 açık reçeteden 0,45’e indi. Sefer sonu medyan iridyum 19.695’ten 1.639’a, kobalt 12.979’dan 5.993’e geriledi. Kristal rezervi 821’den 7.033’e çıktı. Fark gemiye göre değişiyor. İleri Laser ve Plasma reçeteleri, Pulse’a kıyasla daha sık iridyum istiyor. Yüksek zorlukta hasar aldıkça ferrit, onarımın ve yükseltmenin ortak gideri olarak önemini koruyor.

Normal zorluğun iki bağımsız orta profil denemesinde silah gücü G050’de 68–69, G100’de 101–116 arasındaydı. Atış hızı aynı noktalarda sırasıyla 57 ve 99–100 seviyesindeydi. Altı donanım düzeninin tamamı için G050’den sonra araştırma devam etti.

Üç normal bakım durağında bir kez verilen ferrit ve kristal ikmali, sefer ilerledikçe azalıyor. Kolay’da gövde onarımının ferrit fiyatı daha düşük. Geç oyunda madencilik katsayısı ve boss ganimeti yeniden dağıtıldı. İleri silah kademeleri, ferrit ve kristalin küçük bir bölümünü kobaltla karşılıyor. Mevcut birikimler kayıt yüklenirken korunuyor.

Eski ve yeni ücretli Kestrel/Pulse donanımlarıyla G001, G050 ve G100’de 48’er motor karşılaşması yapıldı. Her grup 24 uçuş ve 24 boss hücumundan oluştu. Yeni donanımla boss hücumları 13,9–214,2 saniye arasında bitti. Önceki Impossible finali 240 saniyede hâlâ %21 can taşıyordu. Her iki ekonomide de basit kaçınma denetleyicisi hasarın açık olduğu uçuşların 6/24’ünde sağ kaldı. Boss hücum deneyi yalnızca saldırı verimini ölçmek için oyuncu hasarını devre dışı bırakır. Ayrıca sekiz modun 8.000 kampanya konumunda boss gücü, eşdeğer asteroid rotaları ve kuşak baskısı kontrol edildi.

Bağımsız ücretli donanımlarla ek 48 motor karşılaşmasında 24 boss’un tamamı yenildi. Impossible finali bu ikinci donanımla 245,5 saniye sürdü. Aynı kaçınma denetleyicisi hasarlı rotalarda yine 6/24 sağ kaldı.

### Üst zorluklarda hasar açıkken final

Her üst mod için ücretli Kestrel/Pulse donanımıyla 100. galaksinin 10. stage’indeki ikinci uçuş ve final boss’u ayrı ayrı tamamlandı. Kaçınma denetleyicisi yaklaşan cisimleri tahmin ederek normal gemi kontrolünü kullandı. Hasar ve silah arızaları açıktı. Onarım, kalkan dolumu ve taşınan tamir kitleri normal fiyatlardan ödendi.

| Zorluk | Rota sonunda gövde | Boss karşılaşması | Boss sonunda gövde |
| --- | ---: | ---: | ---: |
| Extreme | %100 | 2:40 | %100 |
| Insane | %43 | 3:26 | %100 |
| Hell | %61 | 4:51 | %92 |
| Impossible | %79 | 8:53 | %71 |

Boss süresi çatışma sonrasındaki temizliği de içerir. Yüksek toplama ve düşük aşınma modelinde her üst mod iki bağımsız tohumda toplam 12/12 seferi tamamladı. Motor denemeleri G100 örneklerini, tam sefer denemeleri ekonomi ve yıpranma modelini kapsar.

### Yeniden çalıştırma

```sh
godot --headless --path godot --script tools/audit_campaign192.gd
godot --headless --path godot --script tools/audit_combat192.gd
godot --headless --path godot --script tests/test_depth_audio192.gd -- --phone-preview --with-audit
```

Varsayılan çalışma 144 senaryo üretir ve raporları `artifacts/revision192` altına yazar. Ekonomi aracına `-- /tmp/eden-balance 40991` verilerek çıktı yeri ve tohum değiştirilir. Aynı dizini motor aracına `-- /tmp/eden-balance/combat-snapshots.json /tmp/eden-balance/combat-balance.json`, test aracına `-- --with-audit --audit-dir /tmp/eden-balance` ile verilebilir.

## 1.9.2 sürümünün tarihsel sonuçları

### Yöntem

Bu denetimde sekiz zorluk × üç toplama/hasar varsayımı × altı gemi/silah tercihiyle **144 deterministik ekonomi senaryosu** çalıştırıldı. 32.768 asteroid yok etme örneği (parçaları dahil) ve 3.072 düşman maden ödemesi kullanıldı. Normal uçuş, boss yardımcıları, kuşak, isteğe bağlı görevler, Dünya talepleri, motor/reaktör/refit, yan silah/füze/magnet ve açılan ekipman giderleri hesaba katıldı.

Toplama, nişan ve kalkan sonrası gövde aşınması **model girdileridir**, oyunculardan ölçülmüş istatistikler değildir. `casual/regular/adept` yalnızca bu üç varsayım kümesinin adıdır. Sayılar araçta açıktır. Gövde sıfırlanırsa senaryo durur; bedava canlandırma yapılmaz. Bu durum gerçek oyundaki kredi/yeniden yükleme döngüsünü modellemez. Nadir asteroid ve şanslı keşif ödülleri dışarıda tutulur.

O zamanki motor denetimi 1., 10., 50. ve 100. galaksi donanımlarıyla 24 normal hasarlı rota ve 24 boss hücumu yürüttü. Rotalarda 0,15 saniyede karar veren bir kaçınma ve toplama denetleyicisi kullanıldı. Boss denemelerinde saldırı verimi ölçüldü.

### Normal zorluk, orta varsayım

| Düzen | G50 güç / hız | G100 güç / hız | Ücretli yükseltme | G100 boss hücum süresi |
| --- | --- | --- | --- | --- |
| Kestrel / Pulse | 69 / 57 | 111 / 100 | 653 | 65.6 sn |
| Aegis / Laser | 64 / 57 | 90 / 95 | 606 | 69.0 sn |
| Ravager / Plasma | 69 / 57 | 113 / 99 | 642 | 55.4 sn |
| Ravager / Magma | 69 / 57 | 96 / 99 | 622 | 53.9 sn |
| Kestrel / Microwave | 68 / 57 | 94 / 99 | 617 | 100.5 sn |
| Ödül gemileriyle değişim | 69 / 57 | 106 / 100 | 929 | 49.5 sn |

Altı düzen de 1.000 stage’lik ekonomik senaryoyu tamamladı. Araştırma 50. galakside tükenmedi; ileride yeni kademeler için ödeme sürdü. Darboğaz kullanılan silaha göre değişiyor: örneğin Pulse sonunda ferrite, Laser kristal bekleyebiliyor. Bir başka mineralin stokta bulunması her yükseltmenin bedava olduğu anlamına gelmiyor. Gemi değişimi ve farklı silah yatırımı da biriken rezervi kullanabiliyor.

144 senaryonun 76’sı tamamlandı, 68’i varsayılan gövde kaybında durdu. Düşük toplama/yüksek aşınma grubunda 3/48, orta grupta 25/48, yüksek toplama/düşük aşınmada 48/48 tamamlandı. **Bu oranlar oyuncu kazanma olasılıkları değildir.** Tüm boss hücum örnekleri 17,95–100,50 saniyede bitti; normal hasarlı rota botu 15/24 örnekte hayatta kaldı. Bu bot insan reflekslerini, alışmayı veya tüm 100 galaksinin birebir oyun testini temsil etmez.

### Karar

Bu sürümde üretim maliyetleri, maden düşüşleri, hasar veya düşman HP’si değiştirilmedi. `economy.gd`, `run_state.gd`, `armory.gd`, `campaign.gd`, `encounter_rates.gd`, `ship_doctrine.gd` 1.9.1 ile byte düzeyinde aynı. Önceki yalnızca temel harcamaları kapsayan bir tahmine dayanarak toplu gelir azaltmak, az mineral toplayan oyuncuyu gereksiz sıkıştırabilir. Yüksek toplama ve düşük hasarda rezerv birikimi sürer; bu, ileride gerçek oyun geri bildirimiyle izlenecek bir noktadır. Bu inceleme kusursuz evrensel denge veya 50–80 saat insan testi iddiası değildir.

Bu sürümün model sonuçları `analysis/economy192.json` ve `analysis/combat192.json` içindedir. Varsayılan `test_depth_audio192.gd` çalışması, denetim raporlarına ihtiyaç duymadan görsel ve ses kontrollerini yürütür.
