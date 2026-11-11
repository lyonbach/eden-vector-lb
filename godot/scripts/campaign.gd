class_name Campaign
extends RefCounted

const GALAXIES = 100
const STAGES = 10
const STOPS = 3
const LEGS = 4
const COLORS = [Color("79d8c9"), Color("b79ee9"), Color("e6a177"), Color("83b9ed"), Color("df87ad"), Color("a6c987")]
const PREFIXES = ["YANKI", "KIZIL", "SESSİZ", "KIRIK", "DONMUŞ", "KAYIP", "KÜL", "DERİN", "SON", "YENİ"]
const REGIONS = ["UFUK", "TAKIMYILDIZI", "SİSİ", "YÖRÜNGESİ", "GEÇİDİ", "KALINTISI", "KUŞAĞI", "KÖRFEZİ", "BOŞLUĞU", "IŞIĞI"]
const TITLES = ["HURDA KRALI", "PULSAR MUHAFIZI", "SİS KÂHİNİ", "KUŞATMACI", "GEÇİT AVCISI", "KÜL AMİRALİ", "SON MUHAFIZ", "SÜRGÜN", "YILDIZ KIRAN", "BOŞLUK EFENDİSİ"]
const STAGE_NAMES = ["İLK İZ", "KIRIK SİNYAL", "TERS AKINTI", "ENKAZ HATTI", "KUŞATMA", "KARANLIK DAMAR", "SON KARAKOL", "FIRTINA GÖZÜ", "KAÇIŞ HATTI", "HESAPLAŞMA"]
const THREATS = [
	"İnsanlığın son umudu mu? Bu koridor benim.",
	"Bir önceki çarpışmayı unutmadım. Bu kez geçemezsin.",
	"Madenlerini bırak. Belki gemini sağlam alırım.",
	"Yan silahların seni her yönden koruyamaz.",
	"Filom uyandı. Şimdi iki cephede savaşacaksın.",
	"Yeni zırh, eski pilot. Seni hâlâ okuyabiliyorum.",
	"İstasyonlarının yerini biliyorum. Yolun daralıyor.",
	"Kaçacak boşluk kalmadı. Şu ışıkları iyi izle.",
	"Sonraki geçitte merhamet bekleme.",
	"Bu son karşılaşmamız. Buradan yalnızca biri çıkacak."
]
const ESCAPES = [
	"Bu yalnızca ilk temastı. Yeniden görüşeceğiz.",
	"Gövdemi çizdin. Sonraki geçitte bunun bedelini ödersin.",
	"Bu madenler seni kurtarmayacak. İzindeyim.",
	"Sistemleri yeniden kurun! Bu hesap kapanmadı.",
	"Filomu dağıttın... Ama beni durduramadın.",
	"Yeni silahların var. Benim de yeni planlarım.",
	"Bir adım daha at. Seni bekliyor olacağım.",
	"Bu kez şanslıydın. Sonraki sefer kaçışın yok.",
	"Yeter! Son geçitte bunu bitireceğiz."
]

static func galaxy_name(galaxy: int) -> String:
	return "%s %s" % [PREFIXES[galaxy % 10], REGIONS[clampi(galaxy / 10, 0, 9)]]

static func stage_name(stage: int) -> String:
	return STAGE_NAMES[clampi(stage, 0, 9)]

static func boss(galaxy: int) -> Dictionary:
	var index = clampi(galaxy, 0, GALAXIES - 1)
	return {"name": "%s · %s" % [BossRoster.NAMES[index], TITLES[(index % 10 + index / 10) % 10]], "short_name": BossRoster.NAMES[index],
		"archetype": index % 10, "weapon": BossRoster.loadout(index), "color": Color.from_hsv(fposmod(.05+index*.071,1),.5,.92), "identity": index,
		"threats": THREATS, "escapes": ESCAPES}

static func route(galaxy: int, stage: int, leg: int) -> Dictionary:
	var color: Color = COLORS[(galaxy + leg) % COLORS.size()]
	var durations = [35.0, 40.0, 45.0, 18.0]
	var variation = (stage % 3) * 3.0 + (galaxy % 4) * 1.5
	var titles = ["MADEN KUŞAĞI", "ENKAZ KORİDORU", "SAVUNMA HATTI", "BOSS YAKLAŞIMI"]
	var stations = ["YANKI İSTASYONU", "ATLAS BAKIM GEMİSİ", "UFUK İKMAL NOKTASI", ""]
	return {"title": titles[clampi(leg, 0, 3)], "duration": durations[clampi(leg, 0, 3)] + variation,
		"station": stations[clampi(leg, 0, 3)], "color": color,
		"objective": "BOSS’U ETKİSİZ HÂLE GETİR" if leg == 3 else "%d. BAKIM DURAĞINA ULAŞ" % (leg + 1),
		"subtitle": ["Maden damarlarını aç. Geliştirmelerin için kaynak biriktir.", "Terk edilmiş filo hareketli. Ateş hatlarının arasından geç.", "Dron devriyelerini aş. Son bakımdan önce gövdeni koru.", "%s seni geçitte bekliyor." % boss(galaxy).short_name][clampi(leg, 0, 3)]}

static func pressure(galaxy: int, stage: int, leg: int) -> float:
	# Linear long-term scaling; enemy speed and density use separate hard caps.
	return 1.0 + galaxy * 0.15 + stage * 0.035 + leg * 0.018

static func damage_scale(galaxy: int, stage: int) -> float:
	return 1.0 + galaxy * 0.035 + stage * 0.025

static func boss_challenge(galaxy: int, stage: int) -> float:
	return smoothstep(19.0, 100.0, galaxy * STAGES + stage)

static func boss_health(galaxy: int, stage: int) -> float:
	# Do not drop back to a tutorial-sized boss at the next galaxy boundary.
	var progress = galaxy * STAGES + stage
	var finale=1.0+clampf((progress-20.0)/979.0,0,1)*.06
	if galaxy==99 and stage==9:finale*=1.10
	var pressure = 1.0 + boss_challenge(galaxy, stage) * .10
	return 1400.0 * (1.0 + progress * 0.045) * research_pressure(progress) * finale * pressure

static func threat(galaxy: int, stage: int) -> int:
	return mini(9, stage + galaxy / 3)

static func reward_id(galaxy: int) -> String:
	return "relic_%03d" % (clampi(galaxy, 0, GALAXIES - 1) + 1)

static func encounter_seed(galaxy: int, stage: int, leg: int) -> int:
	return 17813 + galaxy * 100003 + stage * 1009 + leg * 97

static func position_text(galaxy: int, stage: int) -> String:
	return "GALAKSİ %03d / 100 · STAGE %02d / 10" % [galaxy + 1, stage + 1]

static func research_pressure(progress: int) -> float:
	return 1.0 + clampf((progress - 116.0) / 883.0, 0, 1) * 2.0
