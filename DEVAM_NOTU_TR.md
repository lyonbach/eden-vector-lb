# Galaxy Miner — Devam Notu

Son durum: 31 Ekim 2026. Godot 0.3 prototipi ve tarayıcı prototipi aynı proje deposunda korunuyor.

## Çalışan sürüm

- Ana proje: `godot/project.godot`, Godot 4.7.2 / GDScript / Compatibility renderer.
- Mac başlatıcısı: kökte `play-godot.command`. Godot'u Applications, Desktop veya Downloads içinde bulur.
- Düzenleyicide çalıştırma: Mac'te Cmd+B veya üstteki ▶ düğmesi.
- Yerel 0.3 sürümü: üç gemi, üç sektör, iki bakım durağı, muhafız, beş seviyeli Pulse/Laser, üç seviyeli güdümlü füze, madencilik, tamir, kalkan, Nova, kayıt ve yeniden deneme.
- Ayrıntılı çalışma/denge bilgileri: `godot/README_TR.md`.
- Tarayıcı prototipi karşılaştırma için korundu; Godot değişiklikleri tarayıcı sürümüne otomatik uygulanmıyor.

## Kullanıcının korunacak tercihleri

- Telefon yatay; arcade aksiyon ve hafif kaynak stratejisi.
- Laser uzun, aralıklı ışınlarla ve ayrı “ciuv” sesiyle ateş eder.
- Laser aşırı güçlüydü ve çok erken üçlü oluyordu. Yerel sürümde hasar azaltıldı; I–III tek, IV çift, V üçlü ışın. III/IV/V için 2/4/6 toplam sektör ve yükselen maden maliyetleri gerekir. Bu ilk denge geçişidir.
- Madenler düşman atışlarından şekil, boyut, renk, halka ve FE/KR/IR etiketleriyle ayrılır. Düşman atışları küçük ve kırmızı izlidir.
- Yeni silah aileleri, yan silahlar, yeni gemiler, çok uzun ama sonu olan hikâye ve sırayla iki kişilik mod ileride korunacak hedeflerdir.
- Füze artık eklendi. Magma/Plasma için Kor taşı gibi yeni madenler, ilgili mekanikleriyle birlikte eklenecek.

## Doğrulananlar

- Godot test çalıştırıcısında **41 kontrol geçti**, çıkış kodu 0; kapanış kaynak uyarıları giderildi.
- Testler: seviye kilitleri/maliyetler, ücretsiz geliştirmeden maden üretilememe, delici atışın hedef başına tek hasarı ve hedef sınırı, füze hedef değiştirme, dünya kaydı, hangar, zafer, yenilgi ve kontrol noktasına dönüş.
- Mac penceresinde menü, gemi seçimi, gerçek uçuş, klavye hareketi, ilk istasyon, alışveriş, Laser II/III kilidi ve güdümlü füze görüldü.
- Mac başlatıcısı hem Finder'dan gerçek pencereyle hem görüntüsüz komut satırında doğrulandı.
- Önizlemeler: `artifacts/godot-menu.jpg`, `artifacts/godot-hangar.jpg`, `artifacts/godot-flight.jpg`.
- Test komutu: `Godot --headless --path godot --script res://tests/test_runner.gd` (Mac'te Godot uygulamasının içindeki yürütülebilir dosya kullanılır).
- Testler `godot/tests/.tmp` içine yazar. Gerçek kayıtlar Godot'un `user://galaxy_miner` klasöründedir; silinmemelidir. Web kayıtları ayrıdır.

## Bir sonraki çalışma

1. Kullanıcının oynarken aldığı geri bildirimleri topla; ilk hedef telefonun Android/iPhone olduğunu belirle.
2. Gerçek telefonda kontrol, metin/düğme boyutu, ekran oranı, ses ve performansı değerlendir. Özellikle masaüstü hangarının dört sütunu için mobil yerleşimi gözden geçir.
3. Asteroid dayanıklılığı, kaynak geliri, Pulse/Laser/füzelerin gücü ve geliştirme hızını birlikte dengele.
4. Temel deneyim oturunca yan silahlar ve diğer ana silah ailelerine geç; ardından yeni bölgeler ve uzun kampanya.

Android/iPhone paketleri, gerçek telefon doğrulaması ve uzun kampanya henüz tamamlanmadı.
