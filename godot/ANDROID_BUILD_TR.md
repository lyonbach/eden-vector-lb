# Galaxy Miner — Android hazırlığı

## Sürüm durumu

Bu dal **1.3.0/build17 bilgisayar denemesidir**. Bu turda yeni Android APK hazırlanmadı veya telefona kurulmadı. Son mobil test paketi1.0.4 olarak ayrı korunur. Bilgisayar kontrollerinin geçmesi Android cihaz performansının doğrulandığı anlamına gelmez.

Bilgisayarda tek test başlatıcısı **GalaxyMiner-Test.command**. F6 kalan uçuşu tahmini ortalama maden/aşınmayla ilerletir; F2 yardım ve kayıt menüsüdür. Normal oyun **play-godot.command** ile açılır. [1.3 sürüm notları](REVISION_1_3_TR.md).

## Genel dışa aktarma adımları

1. Projeyi Godot'a içe aktar. Motor sürümüyle eşleşen resmi dışa aktarma şablonlarını kur.
2. Godot'un Android dışa aktarma gereksinimlerini kendi geliştirme ortamında tamamla. Gerekli sözleşmeler hesap sahibi tarafından kabul edilmelidir.
3. **Project → Export → Android** altında uygulama kimliği ve imzalama ayarlarını kendi hesabına uygun biçimde yerel olarak yapılandır. İmzalama sırlarını veya kişisel ortam bilgilerini kaynak deposuna ekleme.
4. Çıktıyı Git dışında tutulan bir klasöre, eski mobil paketin üzerine yazmadan ayrı sürüm adıyla al.
5. Gerçek Android cihazda yatay yönler, güvenli alan, iki taraftan kontrol, titreşim, ses, kaydırma, kayıt/yükleme ve yoğun çatışma performansını dene.

## Paket kontrolü

Normal mobil paket geçici test panelini, ortalama ekonomi aracını ve regresyon dosyalarını içermemelidir. Bu dalda normal oyun veri paketinin açılması, yeni oyun modüllerinin yüklenmesi ve test araçlarının dışarıda kalması doğrulandı. Bu denetim fiziksel APK oynanış testinin yerini tutmaz.

Dağıtılacak yeni APK, bilgisayar oynanış geri bildirimi ve cihaz kontrollerinden sonra ayrı bir dosya olarak hazırlanmalıdır. Arkadaşlarla test paylaşımı için kökteki `TEST_PAYLASIM_TR.md` rehberine bak.
