class_name MusicCatalog
extends RefCounted
const LAUNCH := "launch_sequence"
const STATION := "lost_signal_hangar"
const GAME_OVER := "game_over_score"
const FLIGHT_PLAYLIST=["sector_0","digital_dojo","sector_1","sector_7_glitch","sector_2","hyperspace","sector_3","sector_4","sector_5"]
const IDS=["menu","hangar","boss","belt","sector_0","sector_1","sector_2","sector_3","sector_4","sector_5","digital_dojo","sector_7_glitch","hyperspace","boss_battle_mode","escape","unknown_planet","unknown_planet_boss","particles","anomaly","lost_signal","lightyears_away","dark_caves",LAUNCH,"the_lone_miner",STATION]
static func path(id:String) -> String:
	if id == GAME_OVER: id = "dark_caves"
	return "res://assets/audio/music_ogg/"+(id if IDS.has(id) else "menu")+".ogg"

# All nine flight songs get one turn in the first nine stages of each
# galaxy. The order changes by voyage and galaxy, and never changes mid-leg.
const FLIGHT_STRIDES = [1, 2, 4, 5, 7, 8]
const BELT_ROTATION = ["hyperspace", "escape", "belt"]
const SURFACE_ROTATION = ["unknown_planet", "digital_dojo", "unknown_planet"]
const CAVE_ROTATION = ["anomaly", "particles", "lightyears_away", "the_lone_miner"]
const RESCUE_ROTATION = ["sector_1", "escape", "lost_signal", "lost_signal"]
const PROBE_ROTATION = ["lost_signal", "sector_1"]
const BOSS_ROTATION = ["boss", "unknown_planet_boss"]

static func flight(state, boss: bool = false, launch_finished: bool = false) -> String:
	if state.in_belt: return BELT_ROTATION[state.galaxy % BELT_ROTATION.size()]
	var dyson = CosmicRegions.dyson(state.galaxy)
	if boss:
		if state.stage == 9 or posmod(state.galaxy + state.stage, 3) == 1: return "boss_battle_mode"
		if dyson: return "sector_7_glitch"
		return BOSS_ROTATION[posmod(state.galaxy + state.stage / 3, BOSS_ROTATION.size())]
	if ExpeditionLog.active(state):
		var activity: Dictionary = state.exploration.activity
		var type: String = activity.type
		if type == "surface": return SURFACE_ROTATION[posmod(state.galaxy + state.stage, SURFACE_ROTATION.size())]
		if type == "cave":
			var biome: String = ExpeditionBiomes.CAVES[ExpeditionBiomes.biome_index(activity, state.galaxy)]
			if biome in ["archive", "magnetic"]: return "dark_caves"
			# Shift every five galaxies so repeated expedition slots do not favor the same songs.
			var rotation_slot: int = state.galaxy + state.stage + state.galaxy / 5
			return CAVE_ROTATION[posmod(rotation_slot, CAVE_ROTATION.size())]
		if type == "rescue": return RESCUE_ROTATION[posmod(state.galaxy + state.stage, RESCUE_ROTATION.size())]
		if type == "probe": return PROBE_ROTATION[posmod(state.galaxy + state.stage / 4, PROBE_ROTATION.size())]
		return "sector_1"
	if state.galaxy == 0 and state.stage == 0 and state.route < Campaign.STOPS and not launch_finished:
		return LAUNCH
	var seed = Campaign.encounter_seed(state.galaxy, 0, 8) ^ state.run_id.hash()
	var start = FLIGHT_PLAYLIST.find("sector_7_glitch") if dyson else posmod(seed, FLIGHT_PLAYLIST.size())
	var stride = FLIGHT_STRIDES[posmod(seed / 13, FLIGHT_STRIDES.size())]
	return FLIGHT_PLAYLIST[posmod(start + state.stage * stride, FLIGHT_PLAYLIST.size())]
