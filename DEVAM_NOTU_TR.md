# Galaxy Miner — Devam Notu

Son durum: 31 Ekim 2026. Godot 0.4 ve tarayıcı prototipi aynı proje deposunda korunuyor. İlk hedef cihaz **iPhone** olarak seçildi.

## Çalışan sürüm

- Ana proje: `godot/project.godot`, Godot 4.7.2 / GDScript / Compatibility renderer.
- Mac başlatıcısı: kökte `play-godot.command`. Godot'u Applications, Desktop veya Downloads içinde bulur.
- Düzenleyicide çalıştırma: Mac'te Cmd+B veya üstteki ▶ düğmesi.
- Yerel 0.4 sürümü: üç gemi, üç sektör, iki bakım durağı, muhafız, beş seviyeli Pulse/Laser, üç seviyeli güdümlü füze, Side Pulse/Side Laser, madencilik, tamir, kalkan, Nova, kayıt ve yeniden deneme.
- `preview-iphone.command`: ayrı kayıtlarla telefon hangarını açar. `tools/preview_phone.gd` önizlemesi gerçek oyuncu kayıtlarına dokunmaz.
- Mobil arayüz: güvenli alan, büyük düğmeler, telefon menüsü/HUD'u ve Silahlar/Füze Sistemi/Bakım sekmeleri. Bir parmakla uçarken diğer parmakla Nova/tamir; bırakma, iptal ve duraklatmada hareket temizliği.
- Ayrıntılı çalışma/denge bilgileri: `godot/README_TR.md`.
- Tarayıcı prototipi karşılaştırma için korundu; Godot değişiklikleri tarayıcı sürümüne otomatik uygulanmıyor.

## Kullanıcının korunacak tercihleri

- Telefon yatay; arcade aksiyon ve hafif kaynak stratejisi.
- Laser uzun, aralıklı ışınlarla ve ayrı “ciuv” sesiyle ateş eder.
- Laser aşırı güçlüydü ve çok erken üçlü oluyordu. Yerel sürümde hasar azaltıldı; I–III tek, IV çift, V üçlü ışın. III/IV/V için 2/4/6 toplam sektör ve yükselen maden maliyetleri gerekir. Bu ilk denge geçişidir.
- Madenler düşman atışlarından şekil, boyut, renk, halka ve FE/KR/IR etiketleriyle ayrılır. Düşman atışları küçük ve kırmızı izlidir.
- Yeni ana silah aileleri, Side Plasma, yeni gemiler, çok uzun ama sonu olan hikâye ve sırayla iki kişilik mod ileride korunacak hedeflerdir.
- Füze artık eklendi. Magma/Plasma için Kor taşı gibi yeni madenler, ilgili mekanikleriyle birlikte eklenecek.
- Yan silahlar ayrı yuva kullanır; ana silah ve füze ile birlikte çalışır. Side Pulse I/II/III için 0/1/3 sektör; Side Laser için 2/4/6 sektör. Değişimde yüzde 50 yatırım iadesi ve boş yuvadan yeniden kurulum vardır. Reaktör bütçesi henüz yok.

## Doğrulananlar

- Godot test çalıştırıcısında **41 kontrol geçti**, çıkış kodu 0; kapanış kaynak uyarıları giderildi.
- `tests/test_mobile.gd`: yan silah ekonomisi/hasarı/kayıt uyumu, gerçek viewport üzerinden çoklu dokunma ve beş ekran oranındaki düğme sınırları için **72 kontrol**. Telefon ve masaüstü yerleşiminde çalıştırılır.
- Testler: seviye kilitleri/maliyetler, ücretsiz geliştirmeden maden üretilememe, delici atışın hedef başına tek hasarı ve hedef sınırı, füze hedef değiştirme, dünya kaydı, hangar, zafer, yenilgi ve kontrol noktasına dönüş.
- Mac penceresinde menü, gemi seçimi, gerçek uçuş, klavye hareketi, ilk istasyon, alışveriş, Laser II/III kilidi ve güdümlü füze görüldü.
- Mac başlatıcısı hem Finder'dan gerçek pencereyle hem görüntüsüz komut satırında doğrulandı.
- Önizlemeler: `artifacts/godot-menu.jpg`, `artifacts/godot-hangar.jpg`, `artifacts/godot-flight.jpg`.
- 0.4 önizlemeleri: `artifacts/godot-04-phone-menu.png`, `artifacts/godot-04-phone-weapons.png`, `artifacts/godot-04-phone-flight.png`.
- Test komutu: `Godot --headless --path godot --script res://tests/test_runner.gd` (Mac'te Godot uygulamasının içindeki yürütülebilir dosya kullanılır).
- Testler `godot/tests/.tmp` içine yazar. Gerçek kayıtlar Godot'un `user://galaxy_miner` klasöründedir; silinmemelidir. Web kayıtları ayrıdır.

## Bir sonraki çalışma

1. iPhone dışa aktarma şablonlarını kur ve Apple imzalama seçimini hesap sahibiyle tamamla. Xcode 27.1 ve iOS SDK kurulu; Godot 4.7.2 şablonları henüz yok. `export_presets.cfg` Xcode projesi üretmek için eklendi; gerçek dışa aktarma henüz denenmedi.
2. Gerçek iPhone'da iki parmak kontrolü, güvenli alan, metin/düğme boyutu, ses ve performansı değerlendir. Mac telefon önizlemesi cihaz testinin yerine geçmez.
3. Asteroid dayanıklılığı, kaynak geliri, ana/yan silahlar ve füzenin gücünü birlikte dengele.
4. Ardından diğer ana silah aileleri, yeni bölgeler ve uzun kampanya. İki kişilik mod daha sonra.

Android/iPhone paketleri, gerçek telefon doğrulaması ve uzun kampanya henüz tamamlanmadı. iPhone ayrıntıları `godot/IOS_BUILD_TR.md` içinde.
