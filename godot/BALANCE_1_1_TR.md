# 1.1 ekonomi denemesi ve tasarım gerekçesi

## Ölçüm

`tools/audit_campaign.gd`, gerçek asteroid ganimet fonksiyonundan 20.000 örnek alır. Üç yok etme/toplama/hasar profili, üç rastgele tohum, üç başlangıç gemisi, eski gemi/ödül gövdesi tercihi ve üç zorlukla **162 senaryo, 162.000 stage adımı ve 16.200 galaksi kontrol noktası** projekte edilir. 1.0.4 çıktıları `artifacts/balance-1.0.4`, yeni çıktılar `artifacts/balance-1.1` altında ayrı tutuldu.

Bu bir botun bütün kampanyayı gerçekten oynadığı iddiası değildir. Toplama/isabet/hasar oranları varsayılır; boss süresi potansiyel DPS hesabıdır. Yan görev donanımlarının faydası ve ek görev gelirleri ana karşılaştırmaya dahil değildir. İnsanların öğrenmesi, kaçınması, mobil FPS, elde tutma ve gelir bu modelde ölçülmez.

## Reddedilen ayar

İlk denemede sıradan asteroid geliri çok fazla azaltılıp fiyatlar iki katın üstüne çıkarıldı. Temkinli profillerde son silah kademeleri düşük kaldı, model boss süreleri yaklaşık 2–4 dakikaya uzadı ve tamir açıkları arttı. Bu ayar bırakıldı.

## Uygulanan ayar

Normal kayalarda yaklaşık %25 verimsiz damar, %66 iki birimlik normal damar ve %9 daha zengin damar bulunur. Kırılan küçük parçaların yeniden bol ganimet üretmesi azaltılır. Yavaş büyük ana damar asteroidleri beş paketlik, toplam on birimlik temel ganimet taşır; isimli asteroidlerin ek bonusu ayrıca vardır. Yakın ana damarlar aynı anda sürekli üretilmez. Maden çarpanı ve malzeme türü ayrıca uygulanır.

Silah araştırma bedeline 1,15–1,70 arası kademeli çarpan uygulanır. İlk güç kademeleri daha sık açılır; ilerideki açılımlar son galaksiye yayılır. Böylece oyuncu yalnızca takvime bakmak yerine mineral/rota/donanım tercihi yapar. Bakım ve üç Dünya kargosu aynı bütçeyi kullanır. Eski birikimler silinmez.

Standart zorluktaki 54 senaryonun galaksi sonu medyanları:

| Galaksi | Güç: önce → yeni | Atış: önce → yeni | Ferrit stoku: önce → yeni | Kristal stoku: önce → yeni | Model boss süresi: önce → yeni |
|---|---:|---:|---:|---:|---:|
| 1 | 4 → 11 | 3 → 7 | 444 → 8 | 363 → 149 | 27,6 → 20,4 sn |
| 10 | 26 → 29 | 21 → 24 | 5.694 → 28 | 4.613 → 974 | 20,3 → 21,4 sn |
| 50 | 69 → 69 | 57 → 57 | 56.092 → 162 | 49.201 → 8.112 | 36,0 → 39,5 sn |
| 100 | 120 → 120 | 100 → 100 | 209.137 → 218 | 165.445 → 32.012 | 33,6 → 40,6 sn |

Medyan, her oyuncunun aynı sonuca ulaşacağı anlamına gelmez. Bu model bütün destek/şasi dallarını da satın almaya çalışır; daha az toplayan oyuncu bazı dalları seçmek zorundadır. Kristal fazlası, farklı ana silah veya keşif donanımı geliştirmesine yöneltilebilir.

| Zorluk | Tüm senaryolarda model boss süresi | 1.000 stage boyunca model tamir açığı |
|---|---:|---:|
| Keşif | 12,2–72,4 sn | 0 |
| Standart | 14,6–90,6 sn | 0–15 |
| Usta | 16,8–110,3 sn | 0–91 |

Usta'daki düşük toplama profili hâlâ özellikle stresli bir sınırdır. İlk bilgisayar turunda ilk üç stage, ilk galaksi sonu ve bir mağara/yardım sondası uçuşu ayrı değerlendirilmelidir. Pilotun gerçekten ne zaman kaynak sıkıntısı yaşadığı, bu varsayımlardan daha güçlü kanıttır.

## Oyuncu motivasyonu

Ryan, Rigby ve Przybylski'nin dört araştırması, oyun içi yeterlik ve seçim/özerklik hissini keyif ve ileride oynama isteğiyle ilişkilendiriyor. Buradaki tasarım yorumu; anlaşılır kontrol, riskini seçebildiğin yan rota, görünür gelişim ve anlamlı donanım tercihlerine yatırım yapmaktır. Bu, Galaxy Miner için ölçülmüş bir ticari dönüşüm oranı değildir. [Özgün araştırma, 2006](https://selfdeterminationtheory.org/SDT/documents/2006_RyanRigbyPrzybylski_MandE.pdf).

Bu nedenle bütün oyunculara kalıcı gemi kaybı zorlanmaz; Filo Riski ayrı seçenektir. Her bonus aynı anda çalışmaz ve kaydı yüklemek cezalandırılmaz. Para kazanma hedefi için fiyat/mağaza/ödeme sistemi bu sürümde eklenmedi; önce tekrar oynama isteği ve kontrol hissi gerçek oyuncuyla sınanır.

İsim ve kaba biçim referanslarından bazıları: [NASA Ida/Gaspra görüntüsü](https://science.nasa.gov/resource/ida-and-gaspra/), [NASA Mathilde](https://science.nasa.gov/solar-system/asteroids/253-mathilde/), [NASA PDS Lutetia şekil verisi](https://pds.nasa.gov/ds-view/pds/viewProfile.jsp?dsid=RO-A-OSINAC%2FOSIWAC-5-LUTETIA-SHAPE-V1.0). Oyun şekilleri bilimsel ölçüm modelleri değildir; farklı galaksilerdeki konum ve ödüller kurgudur.
