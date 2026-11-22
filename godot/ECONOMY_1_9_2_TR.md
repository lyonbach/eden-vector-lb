# 1.9.2 uzun sefer ekonomi ve savaş incelemesi

## Yöntem

`tools/audit_campaign192.gd` sekiz zorluk × üç açık toplama/hasar varsayımı × altı gemi/silah tercihiyle **144 deterministik ekonomi senaryosu** çalıştırır. 32.768 gerçek asteroid yok etme örneği (parçaları dahil), 3.072 gerçek düşman maden ödemesi kullanır. F6 ödüllerini kullanmaz. Normal uçuş, boss yardımcıları, kuşak, isteğe bağlı görevler, Dünya talepleri, motor/reaktör/refit, yan silah/füze/magnet ve açılan ekipman giderleri hesaba katılır. Ana silah değişimi ücretli oyun API’sinden geçer.

Toplama, nişan ve kalkan sonrası gövde aşınması **model girdileridir**, oyunculardan ölçülmüş istatistikler değildir. `casual/regular/adept` yalnızca bu üç varsayım kümesinin adıdır. Sayılar araçta açıktır. Gövde sıfırlanırsa senaryo durur; bedava canlandırma yapılmaz. Bu durum gerçek oyundaki kredi/yeniden yükleme döngüsünü modellemez. Nadir asteroid ve şanslı keşif ödülleri dışarıda tutulur.

`tools/audit_combat192.gd` bu ücretli ilerleyişten alınmış 1,10,50,100. galaksi donanımlarıyla **48 gerçek motor karşılaşması** yürütür: 24 normal hasarlı rota ve 24 boss hücum testi. Rotalarda 0,15 saniyede karar veren basit bir kaçınma/toplama denetleyicisi vardır. Bosslarda yalnızca saldırı verimini ayırmak için oyuncu ölümsüzdür; bunlar hayatta kalma testi değildir. Mermiler, boss hareketleri, yardımcılar ve çarpışmalar gerçektir.

## Normal zorluk, orta varsayım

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

## Karar

Bu sürümde üretim maliyetleri, maden düşüşleri, hasar veya düşman HP’si değiştirilmedi. `economy.gd`, `run_state.gd`, `armory.gd`, `campaign.gd`, `encounter_rates.gd`, `ship_doctrine.gd` 1.9.1 ile byte düzeyinde aynı. Önceki yalnızca temel harcamaları kapsayan bir tahmine dayanarak toplu gelir azaltmak, az mineral toplayan oyuncuyu gereksiz sıkıştırabilir. Yüksek toplama ve düşük hasarda rezerv birikimi sürer; bu, ileride gerçek oyun geri bildirimiyle izlenecek bir noktadır. Bu inceleme kusursuz evrensel denge veya 50–80 saat insan testi iddiası değildir.

## Tekrarlama

Proje kökünde Godot 4.7.2 ile sırayla:

```sh
godot --headless --path godot --script tools/audit_campaign192.gd
godot --headless --path godot --script tools/audit_combat192.gd
godot --headless --path godot --script tests/test_depth_audio192.gd -- --with-audit --phone-preview
```

Raporlar `artifacts/revision192` altına yazılır. Bu sürümün sentetik ham sonuçları `analysis/economy192.json` ve `analysis/combat192.json` içindedir; oyuncu kaydı içermez. Varsayılan `test_depth_audio192.gd`, uzun denetim raporlarına ihtiyaç duymadan görsel/ses kontrollerini çalıştırır. Araçlar ve raporlar mobil pakete dahil edilmez.
