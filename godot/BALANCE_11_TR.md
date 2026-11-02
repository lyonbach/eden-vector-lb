# 0.11 denge denetimi

Bu otomatik bir model ve fizik kontrolüdür;80saatlik seferin insan tarafından oynanması değildir. Önceki0.8 raporu o sürümün tarihsel ölçümüdür.

## Gemi uzmanlıkları

| Başlangıç gövdesi | Temel hız | İlk kalkan | Motor sınırı | Kalkan sınırı | Reaktör sınırı | Temel atış yönü | Refit/gövde |
|---|---:|---:|---:|---:|---:|---:|---:|
| Kestrel / İzci |530|29,25|50|36|220|4|+5|
| Aegis / Muhafız |390|56,25|30|50|201|3|+6,5|
| Ravager / Taarruz |460|22,5|36|30|250|6|+5|

Ravager G2 ile ve×1,18gövde ateş katsayısıyla başlar; ilk Pulse hasarı İzci’den yaklaşık%26fazladır. Canı85, Muhafız145. İzci530/390hız yanında daha güçlü ivmelenme ve daha geniş temel magnet alanı taşır.

100ödül gemisi bu üç aileden birini devralır. Taban ateş katsayısı artık yeni gövde hesabında silinmez. Her geminin kendi nesil katsayısı, görseli, adı ve özel çekirdeği sürer;103ayrı elle dengelenmiş sınıf yaratıldığı iddia edilmez.

Temel silah G120/H100 araştırması ortaktır. İlave yönler İzci’de G90; Taarruz’da G60/G90/G115’te açılır. Üçten sonraki yönlerin açısı sıkılaştırılır ve mermi başına hasar toplam çıktı bütçesine bölünür. Özel çekirdeklerin3yönlü yayıcı mimarisi korunur; rol avantajı gövde ateşi/reaktörden gelir. İlk üç kalkan adımı+8, sonrası+2,5kapasitedir. Muhafız50adım sonunda197,75kalkan ve102refitle808gövdeye çıkar; Taarruz114kalkan/595gövde. Bu, uzun vadede savunma farkının ortak refitlerle silinmesini önler.

Motor hız ve ivmeyi yükseltir; kazancı yumuşak, üst sınırı gövdeye bağlıdır. Maksimum başlangıç gövdesi hızları yaklaşık709/483/584. Motor/kalkan adımları stage ilerlemesiyle100.galaksiye yayılır; başlangıç gövdesi kullanılmaya devam edilebilir.

## Kaynak projeksiyonu

`tools/audit_campaign.gd`:100galaksi için200’er gerçek asteroid ganimeti,20.000örnek. Üç yok etme/toplama/onarım profili × üç tohum × üç başlangıç gemisi × iki filo tercihi =54sefer,54.000stage,5.400galaksi kontrol noktası. Ücretli tamir, kalkan dolumu, silahlar, destekler, motor, reaktör, refit ve yardım ödemeleri gerçek satın alma fonksiyonlarını kullanır. Ölüm/kargo kaybı ve manevra simüle edilmez; hasar profil başına kapasite yüzdesi olarak varsayılır.

- Onarım bütçesi açığı: 0.
- Model boss süresi: 16.9–55.3sn. Atış kaçırma, düşmanın geri ateşi ve oyuncu hareketi dahil değildir.
- 52/54senaryoda G120/H100 birlikte ilk100.galakside tamamlanır; daha erken bitmez. 2temkinli ödül rotası G120/H99’da kalır; boss modeli yaklaşık34sn. Bu, her oyuncunun her yükseltmeyi alacağı garantisi değildir.

## Gerçek atış fiziği

`tools/audit_fleet_fire.gd`:3gövde ×5temel silah ×2mod ×2mesafe(350/700)=60durum. Maksimum araştırma, yan silah ve güdümlü füze takılı;2sn ısınma+6sn ölçüm,60Hz. Sabit108yarıçaplı boss boyutunda hedef, karşı ateş/manevra yok.

- Çalışmayan düzen0; en düşük gerçek çıktı ana silah+füze modelinin%94,9’u. Modların ek etkileriyle oran en çok1,366.
- Tepe80/200ana/yan mermi. Silah döngülerine ek sınır kondu;200’e yakın havuza altı yeni atışla taşma yok.
- 700menzilde modsuz Taarruz/Muhafız hasar oranı beş ailede yaklaşık1,33. Buna karşı Muhafız’ın son sefer dayanıklılığı yaklaşık%42yüksektir; İzci en çevik gövdedir.
- Özel çekirdeklerin100eşleşmesi ve kayıt uyumu mevcut testlerde doğrulandı; altılı temel atış, tam özel yayıcıları altıya çoğaltmaz.

Ham CSV/JSON: `tests/.tmp/economy11`.820oyun kontrolü geçti. İnsan oynanışı, özellikle yavaş Muhafız’la kuşak/pulsar geçişleri, ayrıca değerlendirilmelidir.
