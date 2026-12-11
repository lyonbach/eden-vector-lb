# Eden Vector — Android hazırlığı

## Sürüm durumu

**1.9.29 / build 64** için yerel çıktı `exports/android/EdenVector-1.9.29-test.apk`. Daha sade uçuş ekranı ve daha kısa boss yenilgi konuşmaları bu pakette. Mevcut Android kurulumu üzerine güncellemek için önceki imza ve uygulama kimliği kullanılır.

Bilgisayarda hızlı test **EdenVector-F6-Test.command** (Mac) veya **EdenVector-F6-Test.bat** (Windows) ile açılır. F6 kalan uçuşu tahmini ortalama kaynak/aşınmayla ilerletir; F2 yardım/kayıt menüsüdür. Normal oyun **play-godot.command**. [1.5 değişiklikleri](REVISION_1_5_TR.md), [F6 rehberi](../TEST_MODU_TR.md).

## Genel dışa aktarma adımları

1. Projeyi Godot'a içe aktar. Motor sürümüyle eşleşen resmi dışa aktarma şablonlarını kur.
2. Godot'un Android dışa aktarma gereksinimlerini kendi geliştirme ortamında tamamla. Gerekli sözleşmeler hesap sahibi tarafından kabul edilmelidir.
3. **Project → Export → Android** altında uygulama kimliği ve imzalama ayarlarını kendi hesabına uygun biçimde yerel olarak yapılandır. İmzalama sırlarını veya kişisel ortam bilgilerini kaynak deposuna ekleme.
4. Çıktıyı Git dışında tutulan bir klasöre, eski mobil paketin üzerine yazmadan ayrı sürüm adıyla al.
5. Gerçek Android cihazda yatay yönler, güvenli alan, iki taraftan kontrol, titreşim, ses, kaydırma, kayıt/yükleme ve yoğun çatışma performansını dene.

## Paket kontrolü

Normal mobil paket geçici test panelini, ortalama ekonomi aracını ve regresyon dosyalarını içermemelidir. Bu dalda normal oyun veri paketinin açılması, yeni oyun modüllerinin yüklenmesi ve test araçlarının dışarıda kalması doğrulandı. Bu denetim fiziksel APK oynanış testinin yerini tutmaz.

Dağıtılacak yeni APK, bilgisayar oynanış geri bildirimi ve cihaz kontrollerinden sonra ayrı bir dosya olarak hazırlanmalıdır. Arkadaşlarla test paylaşımı için kökteki `TEST_PAYLASIM_TR.md` rehberine bak.
