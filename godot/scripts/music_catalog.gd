class_name MusicCatalog
extends RefCounted
const FLIGHT_PLAYLIST=["sector_0","digital_dojo","sector_1","sector_7_glitch","sector_2","hyperspace","sector_3","sector_4","sector_5"]
const IDS=["menu","hangar","boss","belt","sector_0","sector_1","sector_2","sector_3","sector_4","sector_5","digital_dojo","sector_7_glitch","hyperspace"]
static func path(id:String) -> String:
	return "res://assets/audio/music_ogg/"+(id if IDS.has(id) else "menu")+".ogg"

static func flight(state,boss:bool=false) -> String:
	if state.in_belt:return "hyperspace" if state.galaxy%2==0 else "belt"
	if boss:return "sector_7_glitch" if CosmicRegions.dyson(state.galaxy) else "boss"
	if ExpeditionLog.active(state):
		var type=str(state.exploration.activity.type)
		if type=="surface":return "digital_dojo"
		if type=="cave":return "sector_7_glitch" if state.galaxy%2==0 else "hyperspace"
		return "sector_1"
	if CosmicRegions.dyson(state.galaxy):return "sector_7_glitch"
	return FLIGHT_PLAYLIST[(state.galaxy*3+state.stage/2)%FLIGHT_PLAYLIST.size()]
