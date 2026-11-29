class_name Story
extends RefCounted

const IMAGES = [preload("res://assets/story/earth-v1.png"), preload("res://assets/story/fleet-v1.png"), preload("res://assets/story/hope-v1.png"), preload("res://assets/story/arrival-v1.png"), preload("res://assets/story/colony-v1.png"), preload("res://assets/backgrounds/wreck-v1.png"), preload("res://assets/backgrounds/pulsar-v1.png"), preload("res://assets/backgrounds/supernova-v1.png"), preload("res://assets/backgrounds/nebula-v1.png")]
const STAGE_CINEMATICS = {
	Vector2i(0, 1): "pod_map",
	Vector2i(0, 4): "atlas_news",
	Vector2i(0, 8): "beyond_gate",
	Vector2i(1, 1): "orvex_signal",
	Vector2i(1, 4): "distant_colony",
	Vector2i(1, 8): "quarantine_code",
	Vector2i(3, 1): "mining_cost",
	Vector2i(4, 1): "colony_lights",
}
const COLONY_TRANSPORT_REPLY = "Atlas, ilk nakil gemimiz geçti."
const COLONY_RELAY_KEY = "4:2"
const CHAPTER_CINEMATICS = {
	9: "earth_reply",
	19: "last_order",
	29: "nera_voice",
	39: "nera_legacy",
	49: "fifty_galaxies",
}
const INTRO = [
	{"title": "17.813 · SON DÜNYA", "text": "Büyük savaşlar Dünya’yı yaşanamaz hâle getirdi. İnsanlığın %97’si savaşlarda, kaynak kıtlığında ve zehirli atmosferde kayboldu. Hayatta kalanlar, gökyüzüne son kez umutla bakıyor.", "image": 0},
	{"title": "GALAXY MINER PROJESİ", "text": "Kalan kaynaklarla üç keşif gemisi inşa edildi. Görevin: asteroidlerden maden topla, gemini geliştir ve insanlığın yaşayabileceği yeni bir dünya bul. Her mineral, Dünya’da bekleyenler için bir gün daha demek.", "image": 1},
	{"title": "YÜZ GALAKSİLİK YOL", "text": "Geçitleri koruyan kaptanlar, yabancı yaşam ve karanlık kuşaklar yolunu kesecek. Duraklarda kaynaklarını dikkatle kullan. Kaybettiğin gövdeyi onarmak da yeni silahlar kadar pahalı. İnsanlığın son umudu artık senin ellerinde.", "image": 2}
]

const CHAPTERS = [
	["SON DÜNYANIN İZLERİ", "Dünya’nın çevresindeki enkazdan çıkış yolu arıyoruz. Kaynak kadar, hayatta kalan her insan da önemli. İlk haberleşme rölesi, beklediğimizden çok daha uzakta bir insan sinyali yakaladı."],
	["KARANTİNA FİLOSU", "Yüzyıllardır emir bekleyen savunma makineleri hâlâ geçitleri kapatıyor. Kimlikleri değişmiş, görevleri değişmemiş. İnsan gemilerini tanımayı bırakan bu ağı aşmalıyız."],
	["YAŞAYAN BULUTSU", "Gaz bulutlarının içindeki hareketlilik bir arıza değil. Maden damarlarının çevresinde gelişen yaşam, keşif filomuzu kendi dünyasına girmiş bir yabancı olarak görüyor."],
	["KAYIP KOLONİNİN SESİ", "Eski bir insan kolonisinin sinyali bulundu. Bizi kurtarmaya geleceklerini sanırken, onların da bizim kadar yardıma muhtaç olduğunu öğrendik."],
	["YILDIZ FIRTINASI", "Birbirini izleyen yıldız patlamaları, bilinen rotaları değiştiriyor. Filonun ağır gemileri aynı yolu izleyemiyor. Önce güvenli geçitleri işaretlemeliyiz."],
	["MADEN SAVAŞLARI", "Kıtlığın yalnızca Dünya’ya ait olmadığını öğrendik. Karteller gemilerimizi ve taşıdığımız madenleri izliyor. Bazı yolların bedeli, geri dönmek kadar ağır."],
	["UNUTULMUŞ ARŞİV", "Yaşanabilir dünyaların koordinatlarını taşıyan eski bir arşiv bulundu. Veriler parçalanmış; her yeni kayıt insanlığın evine biraz daha yaklaştırıyor."],
	["FİLONUN BEDELİ", "Uzayan sefer Dünya’daki zamanı tüketiyor. Atlas filosu parçalarını sökerek keşif gemilerini ayakta tutuyor. Artık her kurtarma, sonrakinin mümkün olup olmayacağını belirliyor."],
	["SON GEÇİTLER", "Yeni yurdun atmosferi doğrulandı. Ama aramızdaki son geçitler, keşif çağından kalma güçlü muhafızlar tarafından korunuyor. Filonun tamamı arkamızda bekliyor."],
	["YENİ BİR SABAH", "Yolculuğun sonuna yaklaştık. Dünya’ya gönderilecek son koordinatlar hazırlanıyor. Şimdi yalnızca kendi gemimizi değil, arkamızdaki bütün insanları karşıya geçireceğiz."]
]
const ENDING = [
	{"title": "SON GEÇİT AÇILDI", "text": "Son muhafızın ışıkları söndüğünde, telsizde ilk kez düşman sesi duyulmadı. Atlas filosu karanlıktan birer birer çıktı; gövdeleri yara içindeydi ama motorları hâlâ yanıyordu. Önümüzdeki dünyada sıvı su, solunabilir atmosfer ve verimli toprak vardı. Yüz galaksi boyunca toplanan her mineral, kurtarılan her kapsül ve onarılan her gemi bizi bu ana taşımıştı. Keşif görevi tamamlandı. Şimdi insanlığın geri kalanını eve getirme zamanıydı.", "image": 3},
	{"title": "DÜNYA’YA SON MESAJ", "text": "Dünya, burası Galaxy Miner filosu. Koordinatlar doğrulandı. Yeni bir yurt bulduk. Mesaj, zehirli bulutların altındaki son sığınaklara ulaştığında insanlar ekranların başında toplandı. Bazıları giden pilotların adlarını hatırlıyordu; çocuklar ise Dünya’nın bir zamanlar mavi olduğunu yalnızca hikâyelerden biliyordu. Artık onlara anlatılacak yeni bir hikâye vardı. Kurtarma gemileri hazırlanmaya başladı. Geride bırakılanlar unutulmadı; yolculuk, hayatta kalan herkes için açılmıştı.", "image": 0},
	{"title": "İLK GÜNÜN ŞAFAĞI", "text": "İlk yerleşimin ışıkları kıyıda yandığında savaş gemilerinin silahları sustu. Hangar, bu kez savaşa hazırlık için değil, yeni gelen aileleri karşılamak için açıldı. Geminin çizilmiş zırhı sökülmedi; ilk meydanın yanında, yolun nereden başladığını hatırlatmak için bırakıldı. İnsanlık kaybettiklerini geri getiremedi. Ama gelecek kuşaklara yaşayabilecekleri bir gökyüzü bıraktı. Sefer defterinin son satırına yalnızca şu yazıldı: Vardık. Bundan sonrasını birlikte kuracağız.", "image": 4}
]

static func transmission(galaxy: int, state = null) -> Dictionary:
	var index = clampi(galaxy / 10, 0, 9)
	var chapter = CHAPTERS[index]
	var arc = CampaignStory.ARCS[index]
	var text = "BÖLÜM %d · %s\n\n%s\n\n%s" % [index + 1, chapter[0], arc.open if galaxy % 10 == 0 else chapter[1], Scenario.region_help(galaxy)]
	if state != null:
		var stats = state.chapter_stats(index)
		text += "\n\nSEFER KAYDI: %d yardım · %d kapsül · %d konvoy · %d röle. Dünya / Sefer ekranından kaynak gönderebilirsin." % [stats.aid, stats.rescue, stats.escort, stats.relay]
	return {"title": "G%03d · %s" % [galaxy + 1, Scenario.region_title(galaxy)], "text": text, "image": [5,6,8,7,1,7][galaxy % 6]}

static func belt_warning(state) -> Dictionary:
	return {"title": "ASTEROİD KUŞAĞI / ATEŞ KAPALI", "text": "Bir sonraki galaksiye geçmeden önce yoğun bir asteroid kuşağından geçeceğiz. Bu bölümde ateş edemezsin: yalnızca manevra yap. Farklı hızlarda gelen kayaların arasındaki boşlukları takip et.\n\nÇarpışmalar kalkan ve gövde hasarı verir; gemin patlayabilir. Nova ve saha tamiri de kilitli. Kuşağın çıkışındaki hangarda mineral karşılığında bakım yapabilirsin. Hazır olduğunda DEVAM’a bas. İstersen önce seferini kaydet.", "image": 5}

static func ending_page(index: int, state) -> Dictionary:
	var page = ENDING[index].duplicate()
	if index == 1:
		var aid = 0; var rescues = 0; var convoys = 0
		for chapter in 10:
			var stats = state.chapter_stats(chapter); aid += stats.aid; rescues += stats.rescue; convoys += stats.escort
		page.text += "\n\nSEFERİN DÜNYA’DAKİ İZİ: %d yardım kargosu, %d kurtarma kapsülü, %d korunan konvoy. Bu kayıtlar yeni yurdun ilk arşivine işlendi." % [aid, rescues, convoys]
	return page

static func stage_cinematic(galaxy: int, completed_stage: int) -> String:
	return STAGE_CINEMATICS.get(Vector2i(galaxy, completed_stage), "")

static func transmission_cinematic(galaxy: int) -> String:
	return "living_nebula" if galaxy == 2 else ""

static func chapter_cinematic(galaxy: int) -> String:
	return CHAPTER_CINEMATICS.get(galaxy, "")

static func stage_radio_reply(state: RunState) -> String:
	if Scenario.mission_key(state) == COLONY_RELAY_KEY and state.mission_records.get(COLONY_RELAY_KEY, false):
		return "Koloni karakolu, burası Meridyen. Koordinatlarınızı aldık."
	return ""

static func stage_event(galaxy: int, stage: int) -> Dictionary:
	var events = {
		"0:1": ["KAPSÜLDEKİ HARİTA", "Kurtarma kapsülündeki pilot, bir maden kartelinin Dünya çevresindeki geçitleri kapattığını anlattı. Varkon kaynaklarımızı ele geçirmek istiyor. Pilota ulaşamadıysak da kapsülün otomatik kaydı aynı koordinatları gönderdi. Atlas, sıradaki röleye bir mesaj bırakmamızı istiyor.", 1],
		"0:4": ["ATLAS’TAN HABER", "Konvoyun taşıdığı arıtma parçaları Dünya’daki son sığınaklar için hazırlanıyor. Bu sefer yalnızca bir kaçış değil. Açtığın yollar, kurtarma filosunun da yolu olacak. Varkon’un gemisinde bulunan bir işaret, ilerideki pulsar geçidine uzanıyor.", 0],
		"0:8": ["GEÇİDİN ÖTESİNDE", "Röle, Dünya’dan yıllar önce ayrılmış başka bir filonun sinyalini aldı. Varkon bu rotayı saklıyordu. Son karşılaşmada onu durdurursak pulsar geçidine ulaşacağız. Kuşağa girmeden önce kaydını ve yedek gemi kredilerini kontrol et.", 2],
		"1:1": ["ORVEX’İN İŞARETİ", "Kapsüldeki kayıt, pulsar bölgesini koruyan Orvex’in eski bir insan savunma filosundan geldiğini gösteriyor. Otomatik karantina emri hâlâ yürürlükte. Geçit kilidini çözmek için haberleşme rölelerinden sinyal toplamamız gerekiyor.", 2],
		"1:4": ["UZAKTA BİR KOLONİ", "Atlas konvoyunun tarayıcıları bir insan kolonisinden gelen zayıf bir yardım çağrısı yakaladı. Orvex’in filosu, geçiş yapan bütün gemilere saldırıyor. Koloniye ulaşmak için önce darbeler arasındaki yolu ve karantina kodunu bulmalıyız.", 1],
		"1:8": ["KARANTİNA KODU", "Röle kayıtları ve Atlas’ın uzaktan taraması karantina kodunu tamamladı. Orvex’e dur emri gönderildi ama yıllardır değişen savunma sistemi artık yalnızca kendi kurallarını tanıyor. Geçidi açmak için son kez savaşacağız. Ardından Dünya’ya ilk güvenilir uzak koloni koordinatını gönderebiliriz.", 2],
		"3:1": ["DAMARIN BEDELİ", "Atlas, koloni gemilerinin onarımı için bir yük ayırdı. Kartel gemileri madenleri çalıp Varkon’un eski nakliye hattına yöneldi. Gemileri durdurursan çaldıkları madenleri geri alabilirsin.", 5],
		"4:1": ["KOLONİNİN IŞIKLARI", "Atlas güç ünitesini koloninin karakoluna ulaştırdı. Yerleşim aydınlandı ve verici yeniden çalışıyor. Koloninin sesinin Dünya’ya ulaşması için yörünge rölesini devreye almalıyız.", 4]
	}
	var key = "%d:%d" % [galaxy, stage]
	if not events.has(key):
		if galaxy >= 10 and stage == 4 and galaxy % 10 in [0,4,9]:
			var arc = CampaignStory.ARCS[clampi(galaxy / 10,0,9)]
			return {"title": "ATLAS / " + CHAPTERS[galaxy / 10][0], "text": arc.clue + "\n\n" + Scenario.region_help(galaxy), "image": arc.image}
		return {}
	return {"title": events[key][0], "text": events[key][1], "image": events[key][2]}

static func intro_page(index: int) -> Dictionary:
	var page = INTRO[index].duplicate()
	if index == 2: page.text += "\n\nDÜNYA’DAN İLK GÖREV\n" + CampaignStory.ARCS[0].open + "\n\nHangarda Dünya / Sefer ekranından yardım gönderebilirsin."
	return page
