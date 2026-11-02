# Galaxy Miner 0.11 — Uzman Filo

0.11.0 / build9. Kaynak dalı `codex/yeni-ufuk-06`.

## Derinlik

Uzak galaksi fotoğrafı, orta düzlemde halka gezegen ve yakın düzlemde büyük terk edilmiş yörünge yapısı birbirinden bağımsız kayar. Yakın yapı gezegenden yaklaşık beş kat hızlı ilerler; gemi manevrasında katmanlar ters yönde farklı mesafelerde tepki verir. Yıldız/toz/filamentler bunları destekler. Büyük görüntüler bütünüyle ekran dışına çıkmadan sarılmaz, çarpışma veya ganimet rastgeleliğine katılmaz. Duraklatmadaki Derinlik tercihi korunur; kapalıysa yeni katmanlar da kapanır.

İki şeffaf PNG yerleşik imagegen aracıyla üretildi: [dosyalar ve tam istemler](./assets/backgrounds/parallax/GENERATED_ASSETS.md). Çözünürlük1536×1024; toplam yaklaşık12MiB açılmış doku bütçesi. Bu bir fiziksel iPhone FPS ölçümü değildir.

## Gövde uzmanlıkları

| Aile | Motor | Kalkan | Reaktör | Temel atış yönü |
|---|---:|---:|---:|---:|
| İzci / Kestrel |50|36|220|4|
| Muhafız / Aegis |30|50|201|3|
| Taarruz / Ravager |36|30|250|6|

Bunlar sefer boyunca açılabilen üst sınırlardır, başlangıç seviyeleri değildir. İzci daha hızlı ve çeviktir. Muhafız daha fazla kalkan ve her refitte6,5gövde kazanır; diğerleri5kazanır. Taarruz daha zayıf savunmayla daha güçlü ateş ve daha geniş geç dönem temel atış düzeni taşır. Ödül gemileri kendi taban ailesini devralır;100görsel/ad/özel çekirdek korunur. Yeni gövdeler hesaplanırken taban ateş katsayısının silinmesi düzeltildi.

Hangar artık Silahlar / Atış / Manevra / Modül / Destek / Bakım / Refit. Atış silah temposunu; Manevra motor hızını ve ivmeyi geliştirir. Maden bedelleri ve ilerleme kilitleri var. Kalkan ve motor araştırmaları son galaksiye yayılır. Temel silah G120/H100 araştırması ortak kalır. İlave4–6atışın açıları daraltılır ve hasarı toplam bütçeye bölünür; özel çekirdeklerin3yönlü yayıcı yapısı korunur.200ana/yan mermi sınırı her eklemede denetlenir.

Satın alınan kalkan/motor/reaktör araştırması filoya aittir; mevcut gemi kendi sınırına kadar uygular. Gemi değiştirince yatırım silinmez. Eski kayıtlar şema6’ya aktarılır; motor0ile başlar, eski ilk3kalkan yatırımı korunur. Muhafız’ın eski gövde hasar yüzdesi yeni refit kapasitesine taşınır. Devam düğmesi kayıtlı geminin adını gösterir; yeni sefer seçili gemiyle, Devam kayıtlı gemiyle açılır.

## Doğrulama

820oyun kontrolü ve4PCM testi geçti. Üç başlangıç gemisiyle54ekonomi senaryosu,54.000stage ve5.400galaksi kontrol noktası denetlendi; onarım bütçesi açığı0.60gerçek atış senaryosunda çalışmayan düzen0, tepe80/200mermi. Varsayımlar ve sonuçlar [denge raporunda](./BALANCE_11_TR.md); bunlar uzun insan oynanışı yerine geçmez.

iPhone Debug uygulaması mevcut kurulumun üzerine güncellendi ve başlatıldı. Android debug APK imza/CRC/16KB hizalama/manifest denetiminden geçti; fiziksel Android testi yapılmadı. Mağaza/TestFlight yayını yok. Cihaz hissi, sıcaklık ve yoğun çatışma FPS’i ayrıca değerlendirilmelidir.
