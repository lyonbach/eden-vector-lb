# Galaxy Miner — Geçici test modu

`hileli-deneme.command` dosyasına çift tıkla. Oyun **GEÇİCİ TEST MODU / F2** başlığıyla açılır. Panel otomatik gösterilir; sonra **F2** veya sağ kenardaki **TEST / F2** düğmesiyle aç/kapat. Mac işlev tuşları parlaklığı değiştiriyorsa Fn+F2 kullan veya düğmeye tıkla.

## Panel

**Bölüm / Geçiş:** Galaksi (1–100), stage (1–10) ve uçuş ayağını seç. Rotaya git, hangarı aç, boss getir/bitir, galaksi ödülünü veya ateşsiz kuşağı dene. 5/15/25… galaksi sonları keşfi; 10/20/30… galaksi sonları bölüm sonucu ve Dünya mesajını gösterir. Ardından galaksi sonu gerçek gemi seçimini, kuşak çıkışı gerçek mesaj ve bakım hangarını kullanır. Son galaksiden sonra kuşak yoktur; üç sayfalık resimli final gelir. Kuşağa uçuş başlamadan önce bilgilendirme ekranı açılır; Devam’dan sonra hareket başlar. **Ateşsiz kuşak düğmesi ölümsüzlüğü kapatır**; ilk 2 saniyeden sonra çarpışmalar gerçek hasar verir ve gemiyi patlatabilir.

**Gemi / Silah:** 103 gövdeden birini, ana ve yan silahı, füze kademesini seç. Güç (1–120) ve hız (1–100) bağımsızdır. Donanımı uygula, maksimuma çıkar veya bütün filoyu test profiline aç. Ödül gövdesinin özel silahı listenin sonundadır; başlığı seçilen gövdeye göre değişir. İlk üç gemide özel yuva yoktur. Yeni gövdeler mevcut kalibrasyonla başlar.

**Hikâye / Araçlar:** Ölümsüzlüğü aç/kapat, her madene +10.000 ekle, gemi/kalkan/kitleri yenile. Giriş hikâyesiyle yeni test seferi, seçilen galaksinin mesajı ve gerçek oyun sonunu aç. **Sıradaki ekran / durağa geç**, bulunduğun yerdeki normal akışı hızla tamamlar: hikâye → sonraki sayfa, uçuş → durak/boss, boss → kaçış/sonuç, ödül → kuşak, kuşak → mesaj → hangar.

**Kayıt / Kredi:** Hangar veya bölüm sonunda elle kaydet; sefer kaydını yükle, 3 kredi ekle veya uçuşta gemiyi patlatıp yedek gemi / Game Over akışını test et. Ölüm denemesi ölümsüzlüğü kapatır. Modülleri hangardaki **Modül** sekmesinden dene; ilk satın alma için üç tamamlanmış stage gerekir.

Panel açıkken bütün oyun durur. Test ölümsüzlüğü başlangıçta açıktır. Açıp kapatma tercihi test kaydında saklanır.

## Kayıt ve kaldırma

Test sürümü `user://galaxy_miner_test` altında kendi profil, otomatik oturum ve manuel sefer kaydını tutar. Normal kampanya `user://galaxy_miner` klasöründedir. Bir testte kazanılan filo veya maden normal oyuna aktarılmaz. `play-godot.command` normal oyunu, `hileli-deneme.command` test oturumunu açar.

Normal oyun koduna test kancası eklenmedi. İleride kaldırmak için `hileli-deneme.command`, `godot/tools/cheat_session.gd`, `godot/tools/testbench.gd` ve bunların `.uid` dosyalarını kaldırmak yeterli. İlgili test `godot/tests/test_cheats.gd` ve bu rehber de kaldırılabilir. iOS dışa aktarma ayarındaki mevcut `tools/*,tests/*` filtresi bu araçları pakete almaz.

45 kontrol; konum sınırları, gerçek boss/ödül/kuşak/hikâye akışı, donanım, F2, ayrı kayıt ve farklı ekran oranlarını kapsar. Testler `godot/tests/.tmp` altında çalışır.

## Mevcut kampanya süresi

100 galaksi × 10 stage, 4.000 uçuş ayağı, 3.000 hangar durağı, 1.000 boss ve 99 geçit kuşağı:

| Bileşen | Süre |
|---|---:|
| Sabit rota uçuşları (`Campaign.route`) | 43 saat 50 dk |
| 99 ateşsiz kuşak (`RunState.route_spec`) | 1 saat 9 dk 30 sn |
| Toplam zorunlu uçuş | 44 saat 59 dk 30 sn |
| Boss çıkış animasyonları (1.000 × 2,8 sn) | 46 dk 40 sn |
| Nominal Pulse + füze boss modeli | yaklaşık 8 saat 19 dk |
| Uçuş + boss modeli + çıkışlar | yaklaşık 54 saat 6 dk |

3.000 stage durağına ek olarak 99 kuşak çıkışında bakım hangarı vardır. Bu 3.099 ziyarette ortalama 15–30 saniye harcanırsa yaklaşık 12,9–25,8 saat daha eklenir: toplam yaklaşık **67–80 saat**. Hikâye okuma, gemi seçimi, başarısızlık ve tekrar süreleri buna dahil değildir. Nominal hesap edinilmiş donanım ve tam isabet varsayar; gerçek oyuncu süresi ölçülmedi. Düşük güç veya kaçan atışlar boss sürelerini uzatabilir.

Bu, kurallarla üretilen kampanya akışının uzunluğudur. Resimli giriş üç sayfa; galaksi mesajları 10 ana hikâye bölümüne bağlanır; ilk iki galakside altı kısa olay sahnesi vardır. Bosslar beş gövde, hareket ve saldırı ailesi kullanır. Modüller ve yeni ölüm ekonomisi gerçek oynama süresini değiştirebilir; 67–80 saat önceki nominal modeldir. 67–80 saat boyunca benzersiz el yapımı hikâye/sahne olduğu anlamına gelmez.

## 0.8 gerçek ekonomi turu

`denge-deneme.command` ayrı `user://galaxy_miner_balance08` kaydıyla açılır; ölümsüzlük/bedava maden/F2 paneli içermez. Kaynak ve yükseltme hissini ilk 15–30 dakikada bu sürümle değerlendir. `godot/BALANCE_08_TR.md` üç profil/üç tohum/iki filo projeksiyonunu ve canlı silah ölçümlerini açıklar. 0.8 nominal Pulse+füze modelinde hangarlarla süre yaklaşık67,4–80,3 saattir; okuma, isabet kaçırma ve ölümler hariçtir.
