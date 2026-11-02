# 0.10 — Mobil Derinlik

2 Kasım 2026. 0.10.0 / build 8. Önceki kampanya, gövde yatırımları ve kayıt kimlikleri korunur.

## Dokunmatik uçuş

Sol ve sağdaki boş uçuş alanı aynı göreli sürükleme kontrolünü kullanır. Parmağın geminin üstünde olması gerekmez; parmağın yer değiştirmesi gemiye hedef verir, mevcut ivmelenme korunur. İlk hareket parmağı kontrolü tutar; ikinci boş alan parmağı onu çalmaz. Nova/tamir/duraklat düğmeleri kendi dokunuşlarını alır. Bırakma, iptal, duraklama ve uygulamanın arka plana geçmesi hareketi temizler. Masaüstü fare önizlemesinde de iki taraf kullanılabilir.

## Bildirimler

Geçici maden, bakım ve tehlike mesajları ile kaptan konuşmalarının büyük panel arka planı kaldırıldı. Okunurluk için metne küçük koyu kontur/gölge verildi. Stage başlığı üst alanda66piksel, konuşma70/86piksel yüksekliğinde; mesajlar kısa ömürlü ve bütün alt kontrolleri dokunuş geçirir. Konuşma açılınca stage başlığı kapanır; uyarı satırı daha aşağı kayar. Hangar bildirimi en üst satıra yerleşir, düğme ve sekmeleri örtmez. Hikâye sayfaları ve oyuncunun açtığı menüler kendi ekranları olarak sürer.

## Titreşim

`HapticFeedback`: büyük patlama48ms, alınan hasar78ms, Nova120ms. Aynı karede en yüksek öncelik seçilir; patlama zinciri60ayrı titreşim üretmez. Aralıklı kısa darbeler, üst şiddet sınırı ve arka plana/duraklamaya geçişte kuyruk temizliği var. Küçük rutin patlamalar titreşmez. Android paketi yalnız `VIBRATE` izni ister. Cihaz/sistem titreşim ayarları sonucu etkileyebilir.

Duraklatma ekranındaki **TİTREŞİM** ve **DERİNLİK** anahtarları bağımsızdır. Tercihler `preferences.sav` dosyasına yazılır; sefer/maden/upgrade kaydından ayrıdır. Yeni kurulumda ikisi açık başlar.

## Parallax

Mevcut galaksi resmi en uzakta kalır. Orta gaz bulutları/ince filamanlar ve yakın yıldız/toz tabakası farklı hızlarda akar. Gemi hareketine ters yönde, üstel yumuşatma ile tepki verirler. Derinlik katsayıları0,20/0,85/2,10. Uzak resim yüzde12 fazla alanla çizilir; kamera tepkisi kenarda boşluk açmaz. Pulsar/süpernova geometrisi orta katmanı izler. Hareket duraklatılınca donar.

Arka plan için yeni büyük bitmap üretilmedi; mevcut230yıldız,24sınırlı toz izi ve küçük sayıda doku/şerit kullanılır. Kozmetik veri sabit ve oyun/maden rastgele akışından bağımsızdır. Görünür dekorlar çarpışma nesnesi değildir.

## Paketler ve doğrulama

- 34yeni +641önceki = **675 Godot kontrolü** geçti. Dört PCM testi de geçti; mevcut müzikler değiştirilmedi.
- Native telefon oranında iki kamera konumu, konuşma+uyarı, hangar bildirimi ve tercihler görüntülendi (`artifacts/godot-10-*`).
- **iPhone:** Xcode27.1 / SDK27.1 Debug derlemesi ve imza zinciri doğrulandı. 0.10.0/build8 mevcut uygulamanın üzerine fiziksel iPhone Air’e kuruldu ve başlatıldı. Yeni dokunmatik his, titreşim ve yoğun çatışma performansı oyuncu turuyla değerlendirilecek. 0.9 ana menüsünü kullanıcı önceki turda doğrulamıştı.
- **Android:** Godot4.7.2 standart APK dışa aktarma; API24+ / hedefAPI36 / OpenGL ES3 / ARM64+ARMv7. Geliştirme imzalı APK yaklaşık144MB. APK v2/v3 imzaları, ZIP bütünlüğü,16KB hizalama ve manifest kontrolü geçti. Fiziksel Android cihaz testi henüz yok.
- APK SHA-256: `d4083a1d39cc6d01a708b7750e560145917794fda937ef8b36a458a0f228667b`.
- `exports/.gdignore` ve export filtresi, üretilen Xcode/app/SDK dosyalarının Godot tarafından yeniden içe alınmasını ve pakete girmesini engeller. `.keystore/.jks` dosyaları Git dışındadır. Kişisel Apple imza bilgileri kaynak depoya yazılmaz.

Ayrıntılar: [iOS](IOS_BUILD_TR.md), [Android](ANDROID_BUILD_TR.md). Bunlar telefon deneme paketleridir; mağaza yayını ve bütün cihazlarda performans onayı anlamına gelmez.
