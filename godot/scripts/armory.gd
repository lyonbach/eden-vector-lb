class_name Armory
extends RefCounted

const MAX_POWER = 120
const MAX_SPEED = 100
const ORDER = ["pulse", "laser", "plasma", "magma", "microwave", "hybrid"]
const COLORS = {"pulse": Color("79edcb"), "laser": Color("7bd7ff"), "plasma": Color("bb87ff"), "magma": Color("ff9864"), "microwave": Color("f5d36c"), "hybrid": Color("ff8edc")}
const RECIPES = {
	"pulse": {"ferrite": 10, "crystal": 5}, "laser": {"crystal": 10, "iridium": 2},
	"plasma": {"crystal": 7, "iridium": 3}, "magma": {"ferrite": 14, "iridium": 2},
	"microwave": {"crystal": 9, "cobalt": 1}, "hybrid": {"crystal": 12, "iridium": 4, "cobalt": 2}
}

static func stats(state) -> Dictionary:
	var spec = state.weapon()
	var rays = ShipDoctrine.rays(state)
	var fault = 1.0 - state.weapon_fault * 0.08
	var result = {"damage": spec.damage[0] * (1 + (mini(state.level, 30) - 1) * 0.07 + maxi(0, state.level - 30) * 0.035) / (1 + (rays - 1) * 0.65) * state.damage_power() * fault,
		"interval": spec.intervals[0] / (1 + (mini(state.speed_level, 24) - 1) * 0.022 + maxi(0, state.speed_level - 24) * 0.0115) * (1 + state.weapon_fault * 0.06),
		"rays": rays, "pierce": mini(4, spec.pierce[0] + state.level / 12), "length": spec.lengths[0] + minf(70, state.level * 2.0)}
	if state.weapon_id == "microwave" and state.level >= 110: result.pierce += 2
	if state.weapon_id == "laser": result.pierce += int(state.level >= 50) + int(state.level >= 80) + int(state.level >= 110)
	if state.weapon_id == "hybrid": result.damage *= 1 + maxf(0, state.signature_tier() - 1) * .04
	if state.weapon_id == "hybrid" and state.ship().generation>0 and (state.ship().generation-1)%10==8:
		result.damage *= SignatureArsenal.homing_efficiency(state)
	if state.mod_active():
		if state.weapon_id == "hybrid": result.damage *= 1.06
		if state.weapon_id == "laser": result.damage *= 1.45; result.interval *= 1.35; result.pierce += 1
		if state.weapon_id == "microwave": result.damage *= result.rays * 1.15; result.rays = 1; result.pierce += 1
	return result

static func lock(state, speed: bool = false) -> String:
	var tier = state.speed_level if speed else state.level
	if tier >= (MAX_SPEED if speed else MAX_POWER): return "MAKSİMUM KADEME"
	var required = required_progress(tier, speed)
	return "%d STAGE GEREKİR (%d/%d)" % [required, state.total_progress(), required] if state.total_progress() < required else ""

static func cost(state, speed: bool = false) -> Dictionary:
	var tier = state.speed_level if speed else state.level
	if tier >= (MAX_SPEED if speed else MAX_POWER): return {}
	var result = {}
	var recipe = SignatureArsenal.profile(state.ship().generation).recipe if state.weapon_id == "hybrid" and state.ship().generation > 0 else RECIPES[state.weapon_id]
	var research_cost = 1 + maxi(0, tier - (24 if speed else 30)) * .016
	for key in recipe: result[key] = ceili(recipe[key] * (1 + tier * 0.22) * (0.8 if speed else 1.0) * research_cost * Economy.research_price(tier))
	if tier >= 10: result.cobalt = result.get("cobalt", 0) + ceili((1 + tier / 8) * research_cost)
	if not result.has("ferrite"):result.ferrite=ceili(8*(1+tier*.22)*research_cost*Economy.research_price(tier))
	if not result.has("crystal"):result.crystal=ceili(5*(1+tier*.22)*research_cost*Economy.research_price(tier))
	var fabricated := Economy.fabrication(result, state)
	# Advanced gun research uses cobalt in place of some common stock needed for repairs.
	var substitution := smoothstep(35.0, 100.0, float(tier))
	var ferrite := floori(fabricated.ferrite * .08 * substitution)
	var crystal := floori(fabricated.crystal * .12 * substitution)
	if ferrite + crystal > 0:
		fabricated.ferrite -= ferrite
		fabricated.crystal -= crystal
		fabricated.cobalt = fabricated.get("cobalt", 0) + ceili((ferrite + crystal) * .25)
	return fabricated

static func angles(state) -> Array[float]:
	var result: Array[float] = []
	var count = stats(state).rays
	var spacing = minf(0.17 if state.weapon_id == "microwave" else 0.085, (0.42 if state.weapon_id == "microwave" else 0.22) / maxf(1,count-1))
	for i in count: result.append((i - (count - 1) * 0.5) * spacing)
	return result

static func required_progress(tier: int, speed: bool = false) -> int:
	if speed:
		if tier<10: return ceili((tier-1)*1.5)
		if tier<24:return 14+(tier-10)*6
		var original=98+ceili((tier-23)*901.0/76)
		return 999 if original>=999 else (original/10)*10+5
	if tier<12: return tier-1
	if tier<30:return 10+(tier-11)*5
	var original=100+ceili((tier-29)*898.0/90)
	return 998 if original>=998 else (original/10)*10+(2 if tier%2==0 else 7)

static func unlocked_tier(progress: int, speed: bool = false) -> int:
	var tier = 1
	while tier < (MAX_SPEED if speed else MAX_POWER) and progress >= required_progress(tier, speed): tier += 1
	return tier

static func research_help(state) -> String:
	var names = {"pulse":["Hızlı kapasitör","Güçlü sekme","Çift sekme"],"laser":["Delme +1","Delme +2","Delme +3"],"plasma":["Uzun zincir","Çift zincir","Üçlü zincir"],"magma":["Geniş patlama","Uzun mayın","Sıcak şok"],"microwave":["Geniş dalga","Yavaşlatıcı dalga","Derin delme"],"hybrid":["Özel çekirdek","Özel çekirdek","Özel çekirdek"]}
	var reached = int(state.level >= 50) + int(state.level >= 80) + int(state.level >= 110)
	return Loc.t("AR-GE: ") + Loc.t(names[state.weapon_id][reached-1]) if reached > 0 else Loc.t("Sonraki AR-GE: G50 / ") + Loc.t(names[state.weapon_id][0])
