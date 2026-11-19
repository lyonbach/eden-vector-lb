# Galaxy Miner 1.8.2 · Keşif madenleri ve meteor kuşağı

19 Kasım 2026 · iPhone paketi 1.8.2/build 29 · `codex/intro-demo-1-8-0`.

## Keşif madenleri

Keşif düşmanlarının her biri görev süresine ve planlanan dalga sayısına bağlı bir olasılıkla normal maden paketini verir. Görevin başındaki ve sonundaki düşmanların olasılığı aynıdır. Önceki kayıtlardaki `salvage_kills` sayacı kayıtlarla uyumludur ve toplam ödül sınırı olarak kullanılmaz.

Planlanan tüm düşmanlar yok edildiğinde hedef ortalama altı normal düşman maden paketidir. Daha az düşman yok edilmesi ve minerallerin toplanması, oyuncunun gerçek kazancını belirler. Rastgelelik kayda dahil edildiği için aynı noktadan yüklemek düşüş sırasını yeniden çekmez. F6 aracı da aynı olasılığı ve çiftli keşif dalgalarını kullanır.

512 tekrar × 9 görev senaryosunda toplam 4.608 istatistiksel deneme yapıldı. Erken, orta ve son galaksilerde 100, 124 ve 180 saniyelik tam düşman temizliği için ortalama 5,912–6,160 maden paketi çıktı. Her senaryoda ödüller görevin üçte birlik dilimlerine yayıldı.

## Meteor kuşağı

- Daha dar geçişler ve daha büyük, rastgele yukarı/aşağı yön değişimleri.
- Galaksiye ve zorluğa göre artan meteor hızı.
- Dalga aralıklarında yüzde 90–112 arasında değişken zamanlama.
- Farklı boyutlar ve dalga içinde daha düzensiz yatay yerleşim.
- Geçişin yön değişimi seçili geminin manevra hızına göre sınırlanır.

## Kontroller

- Keşif regresyonları ve dağılım taraması — toplam 6.898 başarılı, 0 başarısız.
- F6 ilerleme/ekonomi — 7.153 başarılı, 0 başarısız.
- Kuşak erişilebilirliği — dört zorluk × üç ekran ölçüsü × 99 geçiş × iki rastgele örnek, toplam 2.376 başarılı rota. Her örnekte sabit duran gemi bir meteorla karşılaştı.
- Bölüm temizleme/geçiş — 23 başarılı, 0 başarısız.
- Mobil veri paketi — 0 başarısız.
- Erken ve ileri kuşaklar gerçek OpenGL penceresinde 844×390 telefon ölçüsünde incelendi.

Kuşak hesabı, gemi hızının yüzde 55’iyle genişleyen erişilebilir konum aralıklarını gerçek meteorların çarpışma bölgelerine karşı tarar. F6 aracı ekonomik ilerlemeyi özetler. Refleks ve manevra hissi normal uçuşla değerlendirilir.

## iPhone kurulumu

1.8.2/build 29, aynı `com.setamod.galaxyminer` uygulama kimliğiyle iPhone’a kuruldu ve başlatıldı. Sürüm ve çalışan oyun süreci cihazdan doğrulandı. Güncelleme sonrasında 18 profil/kayıt dosyası kurulum öncesindeki yedekle SHA-256 üzerinden birebir eşleşti.

Son kurulum yedeği yerelde `artifacts/backups/iphone-before-1.8.2-2026-11-19/connected-install-8wvns3z1` klasöründe tutuluyor.

## 20 Kasım · Bilgisayar isabet görünürlüğü

Bilgisayarda asteroid isabet parlaması, kıvılcım ve kor izi de telefondaki 1,55 büyütme ölçeğini kullanır. İki platform aynı çizim sabitini paylaşır. Savaş efektlerinin 41 kontrolü geçti ve bilgisayar görünümü gerçek OpenGL penceresinde incelendi.
