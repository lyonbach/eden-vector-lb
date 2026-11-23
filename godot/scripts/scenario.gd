class_name Scenario
extends RefCounted

const MISSIONS = [
	["mine", "rescue", "ore", "scavengers", "escort", "snipers", "rescue", "ore", "relay", "siege"],
	["pulsar", "rescue", "relay", "shield", "escort", "swarm", "rescue", "scavengers", "relay", "siege"]
]
const TITLES = {"mine": "İLK DAMAR", "rescue": "KAYIP KAPSÜL", "ore": "ZENGİN DAMAR", "scavengers": "MADEN KARTELİ", "escort": "ATLAS KONVOYU", "snipers": "KESKİN NİŞANCI HATTI", "relay": "HABERLEŞME RÖLESİ", "siege": "GEÇİT KUŞATMASI", "pulsar": "DARBELER ARASINDA", "shield": "KALKAN DEVRİYESİ", "swarm": "CANLI İZLER"}
const MOD_NAMES = {"pulse": "SEKEN PULSE", "laser": "ŞARJ KAPASİTÖRÜ", "plasma": "ZİNCİR PLAZMA", "magma": "ERİYİK MAYINI", "microwave": "ODAKLAYICI", "hybrid": "ÇİFT ÇEKİRDEK"}
const MOD_HELP = {
	"pulse": "İlk vuruştan yakındaki ikinci hedefe %45 hasarlı bir atış seker.",
	"laser": "Daha yavaş şarj: atış aralığı +%35, hasar +%45, delme +1.",
	"plasma": "Vuruş, yakındaki ikinci hedefe %35 hasarlı enerji yayı gönderir.",
	"magma": "Vuruş noktasında kısa ömürlü, %40 hasarlı yakınlık mayını bırakır. En çok 6 mayın.",
	"microwave": "Dalga daralır; tek yönde %15 fazla hasar ve +1 delme kazanır.",
	"hybrid": "Plazma payı artar; plazma vuruşu yakındaki hedefe %30 enerji yayı gönderir."
}

static func mission(galaxy: int, stage: int) -> String:
	if galaxy < 2: return MISSIONS[galaxy][stage]
	var missions = {"wreck": ["mine", "snipers", "relay", "ore"], "pulsar": ["pulsar", "relay", "shield", "rescue"], "swarm": ["swarm", "relay", "swarm", "rescue"], "cartel": ["scavengers", "ore", "scavengers", "escort"], "colony": ["rescue", "escort", "relay", "escort"], "storm": ["pulsar", "rescue", "snipers", "ore"]}
	return missions[region(galaxy)][stage % 4]

static func mission_key(state) -> String:
	return "%d:%d" % [state.galaxy, state.stage]

static func enemy_pool(galaxy: int, stage: int) -> Array:
	var pool = ["drone"]
	if stage >= 1 or galaxy > 0: pool.append("interceptor")
	if stage >= 2 or galaxy > 0: pool.append("carrier")
	if stage >= 3 or galaxy > 0: pool.append("scavenger")
	if stage >= 4 or galaxy > 0: pool.append("bulwark")
	if stage >= 5 or galaxy > 0: pool.append("sniper")
	if galaxy > 0:
		pool.append_array(CreatureEcology.population(galaxy))
	elif stage >= 7:
		pool.append_array(["manta", "leech"])
	return pool

static func mod_cost(id: String) -> Dictionary:
	var cost = {}
	for key in Armory.RECIPES[id]: cost[key] = Armory.RECIPES[id][key] * 2
	return cost

static func region(galaxy: int) -> String:
	return ["wreck", "pulsar", "swarm", "cartel", "colony", "storm"][galaxy % 6]

static func region_title(galaxy: int) -> String:
	return {"wreck": "DEV ENKAZ ALANI", "pulsar": "PULSAR BÖLGESİ", "swarm": "CANLI BULUTSU", "cartel": "MADEN KARTELİ", "colony": "KAYIP İNSAN KOLONİSİ", "storm": "YILDIZ FIRTINASI"}[region(galaxy)]

static func region_help(galaxy: int) -> String:
	return {"wreck": "Birbirine yakın geçen iki dev asteroidin arasından geç. Dev kütleler yok edilemez; açık aralıkta manevra yap.", "pulsar": "Mavi uyarı çizgisinden uzaklaş; ışınım darbesi etkin olduğunda bütün şeridi vurur.", "swarm": "Yakın uçan canlılar birbirini korur. Öncüyü düşürüp sürüyü dağıt; tek hedefe saplanma.", "cartel": "Rakip madenciler madenlerini toplar. Çaldıklarını, gemilerini düşürerek geri alabilirsin.", "colony": "Kapsüllere yaklaş, konvoyları koru ve röleleri etkinleştir. Kurtardıklarının sonucu Dünya mesajlarında görünür.", "storm": "Hızlı enkaz ve ışınım uyarılarını izle. Önce güvenli boşluğu seç, sonra madenlere dön."}[region(galaxy)]
