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
	return MISSIONS[galaxy][stage] if galaxy < 2 else ["mine", "rescue", "ore", "escort", "relay", "pulsar"][(galaxy + stage) % 6]

static func mission_key(state) -> String:
	return "%d:%d" % [state.galaxy, state.stage]

static func enemy_pool(galaxy: int, stage: int) -> Array:
	var pool = ["drone"]
	if stage >= 1 or galaxy > 0: pool.append("interceptor")
	if stage >= 2 or galaxy > 0: pool.append("carrier")
	if stage >= 3 or galaxy > 0: pool.append("scavenger")
	if stage >= 4 or galaxy > 0: pool.append("bulwark")
	if stage >= 5 or galaxy > 0: pool.append("sniper")
	if galaxy > 0 or stage >= 7: pool.append("manta"); pool.append("leech")
	return pool

static func mod_cost(id: String) -> Dictionary:
	var cost = {}
	for key in Armory.RECIPES[id]: cost[key] = Armory.RECIPES[id][key] * 2
	return cost
