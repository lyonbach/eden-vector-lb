# Galaxy Miner 1.8.5 · Bitirme sonrası zorluklar

21 Kasım 2026 · `codex/postgame-difficulty-1-8-5` · 1.8.5 / build 33.

## Oyun düzeni

Başlangıçta Easy / Normal / Hard / Hardest seçilebilir; adlar altı dilde çevrilir. Önceden Extreme adıyla oynanan son seçenek artık Hardest'tır. Bu dört seçeneğin sayısal kuralları korunur.

Bir oyuncu 100 galaksilik kampanyayı gerçek bir seferde tamamlayınca Extreme, Insane, Hell ve Impossible seçeneklerinin dördü de açılır. Dört ayrı tam kampanyayı sırayla bitirme zorunluluğu yoktur. Kilit oyuncu profiline bağlıdır. Açılan gemi sayısı, birikmiş puan, yalnızca stage sayısı veya F6 denemesi bu koşulun yerine geçmez.

İleri bir ödül gemisiyle Normal'e dönmek hâlâ başlangıç gemisinden daha rahattır. Kazanılmış gemi teknolojisi korunur. Düşmanlar seçtiğin geminin seviyesine gizlice uyarlanmaz; seçilen zorluğun sabit kampanya eğrisi kullanılır. Daha güçlü gemilerle yeniden mücadele etmek için bitirme sonrası seçenekler vardır. Zorluk yalnızca yeni seferde seçilir; yüklenen sefer kendi kurallarıyla devam eder.

Hard ve üstünde yok edilen gemi o seferin filosundan çıkar. Easy ve Normal'de krediyle geri alınabilir. Elle tutulan eski kayıtlar, kaydedildikleri sefer durumunu korur.

## Yeni modların baskısı

Çarpanlar Normal'e göredir. Boss dayanıklılığı ayrı ayarlanır; zorluk yalnızca uzun bir can çubuğundan oluşmaz.

| Mod | Gelen hasar | Normal hedef canı | Boss canı | Ateş temposu | Asteroid sıklığı | Devriye sıklığı | Dalga başına ek gemi |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Hardest | 1,68 | 1,55 | 1,55 | 1,38 | 1,00 | 1,00 | 0 |
| Extreme | 1,85 | 2,05 | 1,85 | 1,50 | 1,12 | 1,18 | 0 |
| Insane | 2,05 | 2,60 | 2,10 | 1,67 | 1,24 | 1,38 | 1 |
| Hell | 2,25 | 3,10 | 2,40 | 1,85 | 1,38 | 1,62 | 1 |
| Impossible | 2,50 | 3,60 | 2,60 | 2,05 | 1,54 | 1,90 | 2 |

Yeni modlarda devriyeler ilk uçuşta daha erken gelir; boss yaklaşımındaki takviyeler sıklaşır. Keşif görevlerinin can ve ateş kuralları da seçilen modu kullanır; yaratık ve asteroid gelişleri sıklaşır. Galaksi/stage ilerledikçe mevcut kampanya artışı bu çarpanlarla birlikte sürer.

Meteor kuşaklarında hız ve dalga sıklığı yükselir, koridorlar daralır; üst seçeneklerde bir ek kaya vardır. Koridor kayması geminin manevra kapasitesine göre sınırlanır. 42 varlık, 32 düşman gemisi üretim eşiği, 200 oyuncu mermisi ve 160 düşman mermisi bütçeleri korunur.

## Güdümlü özel silah

İlk araştırma seviyesinde güdümlü avcı çekirdeğinin çarpanı 0,70'tir; silah gücü 60'a kadar kademeli artıp 1,00 olur. Bu bir galaksi numarası değildir. Önceki 1.8.4 düzenindeki ileri seviyede kalan 0,92 sınırı kaldırıldı. Böylece ilk safhadaki otomatik hedefleme avantajı sınırlandırılırken ileri araştırmaya kalıcı hasar cezası taşınmaz. Yardımcı füze yuvasının hasarı bu değişiklikten etkilenmez.

## Kayıt ve menü uyumu

- Eski sefer şeması 8 ve öncesindeki `extreme`, `hardest` olarak yüklenir. Yeni sefer şeması 9'dur; yeni Extreme farklı kimliğini korur.
- Profil şeması 4, eski Extreme rekorunu ve bitirme başarımını Hardest'a taşır. Toplam puan, rekor, mineral bankası ve kazanılmış kademeler silinmez. Geçiş tekrar çalıştırıldığında aynı sonucu verir.
- Tercih kayıtlarında `difficulty_version=2` iki Extreme anlamını ayırır; ilk oyuncuya eski kayıt aktarımı da bu bilgiyi korur.
- Zorluklar iki sayfada, dörder büyük dokunmatik düğmeyle gösterilir. Seçilen düğme belirgindir; kilitli seçeneğe dokunmak bitirme koşulunu açıklar.
- Dört yeni bitirme başarımı ve eski son mod için Hardest başarımı vardır. Mod adları, açıklamalar, kilit mesajı ve rehber altı dilde güncellendi.
- Bölüm sonundaki Dünya yardım raporunun dinamik sayaç çevirisi düzeltildi. Hikâye kaydı özgün metni korur; dil değiştirmek kayda önceden çevrilmiş bir paragraf yerleştirmez.

## F6 ile deneme

`GalaxyMiner-F6-Test.command` / `GalaxyMiner-F6-Test.bat`, ayrı test kaydı kullanır. Yeni seferin zorluk satırındaki sağ ok, bitirme sonrası sayfayı açar. Bu pencerede dört yeni mod, kampanya bitirilmeden de denenebilir. Böyle başlayan sefer deneme sayılır; gerçek bitirme kilidi veya puan/başarım kazandırmaz. Araç mobil paketlere dahil edilmez.

F6 ekonomisi gerçek geliş sıklıklarını ve yeni boss çarpanlarını kullanır. Boss tahmini 180 saniyeyi aşarsa otomatik zafer verilmez. Özellikle zayıf bir gövdeyle en üst seçeneklerde donanım tercihleri önemlidir; F6 gerçek boss manevralarını ölçmez.

## Doğrulama ve sınırlar

İşlev, arayüz, kayıt ve rota regresyonlarında **15.719 başarılı, 0 başarısız** kontrol:

| Kontrol | Başarılı |
| --- | ---: |
| Yeni modlar, gerçek bitirme kilidi, profil/sefer geçişi, altı dil ve kanonik hikâye raporu | 482 |
| Oyuncu profilleri ve skor | 88 |
| Telefon arayüzü / rehber | 689 |
| Genel son sürüm kontrolleri | 733 |
| Kampanya | 53 |
| Füze, boss parçalanması ve görev sonuçları | 98 |
| Özel silahın yeniden seçilmesi | 509 |
| F6 akış/kayıt | 7.155 |
| Keşif ve gerçek dokunmatik menü | 825 |
| Dil senkronizasyonu | 335 |
| Meteor kuşağı geçilebilirliği | 4.752 |

Rota taraması, 99 galaksi geçişi × 8 mod × 3 ekran ölçüsü × 2 tohum kullanır. Başlangıçtaki yavaş Aegis gövdesi ve hızın yalnızca %55'iyle ulaşılabilir alan hesaplanır. Örneklerin tamamında geçilebilir bir yol vardır; tamamı sabit duran gemiyi vurur. Bu geometrik bir kontrol olup insanın her rotayı hatasız geçeceği anlamına gelmez.

100 özel silah çekirdeği, gerçek fabrika başlangıcı/orta/son araştırma ve iki menzilde **600 canlı atış örneğinde** denendi. Ateş etmeyen çekirdek veya ileri güdümlü hasar cezası yoktur. En yüksek canlı mermi sayısı 119'dur; en düşük en-iyi-menzil çıktı oranı yaklaşık 0,678'dir. Testler 2 saniye ısınma ve 6 saniye ölçüm kullanır; düşman karşı ateşi içermez.

Ayrıca iki tohumla 8 mod × 3 ilerleme durumunda **48 gerçek hasar içeren 24 saniyelik baskı örneği** çalıştırıldı. Aynı gelişmiş güdümlü gövde ve aynı otomatik manevra kullanılır; bunlar insan oyuncu denemesi değildir. Yeni zorluklar hedeflerin ekranda kalmasını ve karşı ateşi artırır. 8.000 araştırma tavanı düzeninin teorik boss süreleri de tarandı; bu hesap isabet kaybı, zırh, ekonomi veya kaçınmayı simüle etmez.

Ekonomi için iki sabit gövde ve sekiz modda **16.000 stage projeksiyonu** kullanıldı. 4.096 gerçek kaya düşüşü örneği; en çok %55 yok etme, %60 toplama, sabit aşınma ve tamir öncelikli satın alma varsayılır. İsteğe bağlı görevler/nadir ödüller eklenmez. Model kaybı kaydeder, sonra ileri safhalardaki satın alma gücünü de görmek için gövdeyi sıfırlar; bu, oyunda ücretsiz can verildiği anlamına gelmez.

Bu model ilk ayarda en üst modun başlangıç gövdesini tamir/geliştirme darboğazına soktuğunu gösterdi; gelen hasar ve can çarpanları yeniden ayarlandı. Son projeksiyonda ileri güdümlü gövde sekiz modda da model kaybı/tamir eksiği yaşamaz. Kestrel ile Impossible örneğinde bir model kaybı ve üç tamir eksiği kalır; en üst modda gövde ve kaynak tercihleri önemlidir. Bu sonuçlar sekiz modun tümünün gerçek zamanlı oynanıp bitirildiği iddiası değildir. İnsan oyuncu denemesiyle ince ayar sürmelidir.

Yeni seçim menüsü altı dilde 844×390 telefon önizlemesinde, ayrıca normal bilgisayar arayüzünde gerçek OpenGL penceresinde incelendi.

## Mobil paketler

iPhone ve Android 1.8.5/build 33 paketleri hazırlandı. Paket kontrolleri mod adlarını/açıklamalarını, son sayısal ayarları, eski Extreme kaydının geçişini, bitirme kilidini, güncel rehberi, görselleri, sesleri ve sinematiği denetler. Her paket için 555 başarılı, 0 başarısız kontrol alındı. Geliştirici/test araçları dışarıda tutulur. APK v2/v3 imzası ve iPhone uygulamasının imzası doğrulandı; iPhone uygulamasındaki veri paketi dışa aktarılanla SHA-256 üzerinden aynıdır.

Android fiziksel cihazda bu revizyon denenmedi. iPhone kurulumu için bağlı cihaz ve kurulum öncesi kayıt yedeği gerekir. Kaynak ve test dalı, kurulum durumundan bağımsız olarak bu revizyonu içerir.
