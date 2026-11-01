class_name Armory
extends RefCounted

const MAX_POWER = 30
const MAX_SPEED = 24
const ORDER = ["pulse", "laser", "plasma", "magma", "microwave", "hybrid"]
const COLORS = {"pulse": Color("79edcb"), "laser": Color("7bd7ff"), "plasma": Color("bb87ff"), "magma": Color("ff9864"), "microwave": Color("f5d36c"), "hybrid": Color("ff8edc")}
const RECIPES = {
	"pulse": {"ferrite": 10, "crystal": 4}, "laser": {"crystal": 10, "iridium": 2},
	"plasma": {"crystal": 7, "iridium": 3}, "magma": {"ferrite": 14, "iridium": 2},
	"microwave": {"crystal": 9, "cobalt": 1}, "hybrid": {"crystal": 12, "iridium": 4, "cobalt": 2}
}

static func stats(state) -> Dictionary:
	var spec = state.weapon()
	var rays = 1 + int(state.level >= 11) + int(state.level >= 23)
	var fault = 1.0 - state.weapon_fault * 0.08
	var result = {"damage": spec.damage[0] * (1 + (state.level - 1) * 0.07) / (1 + (rays - 1) * 0.65) * state.damage_power() * fault,
		"interval": spec.intervals[0] / (1 + (state.speed_level - 1) * 0.022) * (1 + state.weapon_fault * 0.06),
		"rays": rays, "pierce": mini(4, spec.pierce[0] + state.level / 12), "length": spec.lengths[0] + state.level * 2.0}
	if state.mod_active():
		if state.weapon_id == "laser": result.damage *= 1.45; result.interval *= 1.35; result.pierce += 1
		if state.weapon_id == "microwave": result.damage *= result.rays * 1.15; result.rays = 1; result.pierce += 1
	return result

static func lock(state, speed: bool = false) -> String:
	var tier = state.speed_level if speed else state.level
	if tier >= (MAX_SPEED if speed else MAX_POWER): return "MAKSİMUM KADEME"
	var required = (tier - 1) * (5 if speed else 4)
	return "%d STAGE GEREKİR (%d/%d)" % [required, state.total_progress(), required] if state.total_progress() < required else ""

static func cost(state, speed: bool = false) -> Dictionary:
	var tier = state.speed_level if speed else state.level
	if tier >= (MAX_SPEED if speed else MAX_POWER): return {}
	var result = {}
	for key in RECIPES[state.weapon_id]: result[key] = ceili(RECIPES[state.weapon_id][key] * (1 + tier * 0.22) * (0.8 if speed else 1.0))
	if tier >= 10: result.cobalt = result.get("cobalt", 0) + 1 + tier / 8
	return result

static func angles(state) -> Array[float]:
	var result: Array[float] = []
	var count = stats(state).rays
	for i in count: result.append((i - (count - 1) * 0.5) * (0.17 if state.weapon_id == "microwave" else 0.085))
	return result
