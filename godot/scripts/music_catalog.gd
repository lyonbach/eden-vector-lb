class_name MusicCatalog
extends RefCounted
const FLIGHT_PLAYLIST=["sector_0","digital_dojo","sector_1","sector_7_glitch","sector_2","hyperspace","sector_3","sector_4","sector_5"]
const IDS=["menu","hangar","boss","belt","sector_0","sector_1","sector_2","sector_3","sector_4","sector_5","digital_dojo","sector_7_glitch","hyperspace","boss_battle_mode","escape"]
static func path(id:String) -> String:
	return "res://assets/audio/music_ogg/"+(id if IDS.has(id) else "menu")+".ogg"

# All nine flight songs get one turn in the first nine stages of each
# galaxy. The order changes by voyage and galaxy, and never changes mid-leg.
const FLIGHT_STRIDES = [1, 2, 4, 5, 7, 8]
const BELT_ROTATION = ["hyperspace", "escape", "belt"]

static func flight(state, boss: bool = false) -> String:
	if state.in_belt: return BELT_ROTATION[state.galaxy % BELT_ROTATION.size()]
	var dyson = CosmicRegions.dyson(state.galaxy)
	if boss:
		if state.stage == 9 or posmod(state.galaxy + state.stage, 3) == 1: return "boss_battle_mode"
		return "sector_7_glitch" if dyson else "boss"
	if ExpeditionLog.active(state):
		var type: String = state.exploration.activity.type
		if type == "surface": return "digital_dojo"
		if type == "cave": return "sector_7_glitch" if state.galaxy % 2 == 0 else "hyperspace"
		return "escape" if type == "rescue" and state.galaxy % 2 == 1 else "sector_1"
	var seed = Campaign.encounter_seed(state.galaxy, 0, 8) ^ state.run_id.hash()
	var start = FLIGHT_PLAYLIST.find("sector_7_glitch") if dyson else posmod(seed, FLIGHT_PLAYLIST.size())
	var stride = FLIGHT_STRIDES[posmod(seed / 13, FLIGHT_STRIDES.size())]
	return FLIGHT_PLAYLIST[posmod(start + state.stage * stride, FLIGHT_PLAYLIST.size())]
