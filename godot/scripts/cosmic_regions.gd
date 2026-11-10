class_name CosmicRegions
extends RefCounted

static func dyson(galaxy:int) -> bool:
	return galaxy>=30 and galaxy%30<5

static func wave(state) -> Array:
	return [["interceptor","sniper"],["bulwark","interceptor"],["sniper","drone"]][state.stage%3]
