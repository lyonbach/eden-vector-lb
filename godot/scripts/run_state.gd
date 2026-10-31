class_name RunState
extends RefCounted

var ship_id: String = "kestrel"
var weapon_id: String = "pulse"
var level: int = 1
var shield_level: int = 0
var missile_level: int = 0
var magnet_level: int = 0
var reactor_level: int = 0
var hull_refit: int = 0
var side_id: String = "pulse"
var side_level: int = 0
var side_spent: Dictionary = Catalog.inventory()
var hull: float = 90.0
var shield: float = 65.0
var cargo: Dictionary = Catalog.inventory()
var spent: Dictionary = Catalog.inventory()
var kits: int = 2
var novas: int = 1
var route: int = 0
var galaxy: int = 0
var stage: int = 0
var stage_resolved: bool = false
var campaign_complete: bool = false
var cleared_stages: int = 0
var route_time: float = 0.0
var time: float = 0.0
var score: int = 0
var mined: int = 0
var kills: int = 0
var cleared_routes: int = 0
var milestone_base: int = 0

static func create(id: String = "kestrel", profile: Dictionary = {}) -> RunState:
	var state = RunState.new()
	state.ship_id = id if Catalog.valid_ship(id) else "kestrel"
	state.level = state.ship().starting_level
	state.hull = state.max_hull()
	state.shield = state.max_shield()
	state.milestone_base = int(profile.get("stages", int(profile.get("routes", 0)) / 3))
	var bank = profile.get("bank", {})
	for key in Catalog.MINERALS:
		state.cargo[key] = clampi(int(bank.get(key, 0)), 0, 2000000)
	state.cargo.ferrite += 12
	state.cargo.crystal += 5
	state.cargo.iridium += 2
	return state

func ship() -> ShipSpec:
	return Catalog.ship_spec(ship_id)

func weapon() -> WeaponSpec:
	return Catalog.WEAPONS[weapon_id]

func max_hull() -> float:
	return ship().hull + hull_refit * 5.0

func max_shield() -> float:
	return ship().shield + shield_level * 25.0

func total_progress() -> int:
	return maxi(milestone_base, cleared_stages)

func route_spec() -> Dictionary:
	return Campaign.route(galaxy, stage, route)

func damage_power() -> float:
	return ship().weapon_power + reactor_level * 0.06

func magnet_radius() -> float:
	return minf(420, ship().magnet + magnet_level * 35)

func mineral_yield() -> int:
	return 1 + galaxy / 16

func next_weapon_id() -> String:
	var available = ["pulse", "laser", "hybrid"] if ship().generation > 0 else ["pulse", "laser"]
	return available[(available.find(weapon_id) + 1) % available.size()]

func advance_stage() -> bool:
	if not stage_resolved or stage >= Campaign.STAGES - 1 or campaign_complete: return false
	stage += 1; route = 0; route_time = 0; stage_resolved = false
	return true

func advance_galaxy() -> bool:
	if not stage_resolved or stage != Campaign.STAGES - 1 or galaxy >= Campaign.GALAXIES - 1 or campaign_complete: return false
	galaxy += 1; stage = 0; route = 0; route_time = 0; stage_resolved = false
	return true

func equip_ship(id: String) -> bool:
	if not Catalog.valid_ship(id): return false
	ship_id = id
	if weapon_id == "hybrid" and ship().generation == 0:
		weapon_id = "pulse"; level = 1; spent = Catalog.inventory()
	hull = max_hull(); shield = max_shield()
	return true

func affordable(cost: Dictionary) -> bool:
	for key in cost:
		if not cargo.has(key) or float(cost[key]) < 0.0 or cargo[key] < cost[key]:
			return false
	return true

func pay(cost: Dictionary) -> bool:
	if not affordable(cost):
		return false
	for key in cost:
		cargo[key] -= cost[key]
	return true

func weapon_cost() -> Dictionary:
	return weapon().costs[level - 1] if level < 5 else {}

func upgrade_lock() -> String:
	if level >= 5:
		return "EN YÜKSEK SEVİYE"
	var required = weapon().milestones[level - 1]
	if total_progress() < required:
		return "%d STAGE GEREKİR (%d/%d)" % [required, total_progress(), required]
	return ""

func upgrade_weapon() -> bool:
	if not upgrade_lock().is_empty() or not pay(weapon_cost()):
		return false
	for key in spent:
		spent[key] += weapon_cost().get(key, 0)
	level += 1
	return true

func switch_weapon() -> Dictionary:
	var refund = Catalog.inventory()
	for key in spent:
		refund[key] = int(spent[key] * 0.5)
		cargo[key] += refund[key]
		spent[key] = 0
	weapon_id = next_weapon_id()
	level = 1
	return refund

func shield_cost() -> Dictionary:
	return {"ferrite": 8 + 6 * shield_level, "crystal": 9 + 5 * shield_level} if shield_level < 3 else {}

func upgrade_shield() -> bool:
	if shield_level >= 3 or not pay(shield_cost()):
		return false
	shield_level += 1
	shield = max_shield()
	return true

func repair_cost() -> Dictionary:
	return {"ferrite": ceili(maxf(0.0, max_hull() - hull) / 4.0)}

func repair() -> bool:
	if hull >= max_hull() or not pay(repair_cost()):
		return false
	hull = max_hull()
	return true

func buy_kit() -> bool:
	if kits >= 4 or not pay(kit_cost()):
		return false
	kits += 1
	return true

func use_kit() -> float:
	if kits <= 0 or hull >= max_hull():
		return 0.0
	var before = hull
	hull = minf(hull + maxf(45, max_hull() * 0.3), max_hull())
	kits -= 1
	return hull - before

func missile_cost() -> Dictionary:
	var costs = [{"ferrite": 24, "iridium": 4}, {"ferrite": 36, "iridium": 8}, {"ferrite": 52, "iridium": 14}]
	return costs[missile_level] if missile_level < 3 else {}

func upgrade_missile() -> bool:
	if not missile_lock().is_empty() or not pay(missile_cost()):
		return false
	missile_level += 1
	return true

func missile_lock() -> String:
	if missile_level >= 3: return "EN YÜKSEK SEVİYE"
	var required = [0, 2, 5][missile_level]
	return "%d STAGE GEREKİR (%d/%d)" % [required, total_progress(), required] if total_progress() < required else ""

func missile_stats() -> Dictionary:
	var tier = clampi(missile_level - 1, 0, 2)
	return {"damage": [24.0, 29.0, 25.0][tier], "interval": [2.65, 2.55, 2.45][tier], "count": 2 if missile_level >= 3 else 1}

func side_weapon() -> SideWeaponSpec:
	return Catalog.SIDE_WEAPONS[side_id]

func side_cost() -> Dictionary:
	return side_weapon().costs[side_level] if side_level < 3 else {}

func side_lock() -> String:
	if side_level >= 3:
		return "EN YÜKSEK SEVİYE"
	var required = side_weapon().milestones[side_level]
	return "%d STAGE GEREKİR (%d/%d)" % [required, total_progress(), required] if total_progress() < required else ""

func upgrade_side() -> bool:
	if not side_lock().is_empty() or not affordable(side_cost()):
		return false
	var cost = side_cost()
	pay(cost)
	for key in side_spent:
		side_spent[key] += cost.get(key, 0)
	side_level += 1
	return true

func switch_side_weapon() -> Dictionary:
	var refund = Catalog.inventory()
	for key in side_spent:
		refund[key] = int(side_spent[key] * 0.5)
		cargo[key] += refund[key]
		side_spent[key] = 0
	side_id = "laser" if side_id == "pulse" else "pulse"
	side_level = 0
	return refund

func kit_cost() -> Dictionary:
	return {"ferrite": 12 + galaxy * 2}

func magnet_cost() -> Dictionary:
	var costs = [{"ferrite": 12, "crystal": 6}, {"ferrite": 20, "crystal": 12}, {"ferrite": 30, "crystal": 20, "iridium": 1}, {"ferrite": 44, "crystal": 28, "iridium": 3}, {"ferrite": 62, "crystal": 40, "iridium": 5}]
	return costs[magnet_level] if magnet_level < 5 else {}

func magnet_lock() -> String:
	if magnet_level >= 5: return "EN YÜKSEK SEVİYE"
	var required = [0, 1, 3, 5, 8][magnet_level]
	return "%d STAGE GEREKİR (%d/%d)" % [required, total_progress(), required] if total_progress() < required else ""

func upgrade_magnet() -> bool:
	if not magnet_lock().is_empty() or not pay(magnet_cost()): return false
	magnet_level += 1
	return true

func reactor_limit() -> int:
	return 2 + galaxy * 2 + stage / 5

func reactor_cost() -> Dictionary:
	return {"ferrite": 26 + reactor_level * 5, "crystal": 12 + reactor_level * 3, "iridium": 2 + reactor_level / 4}

func upgrade_reactor() -> bool:
	if reactor_level >= reactor_limit() or not pay(reactor_cost()): return false
	reactor_level += 1
	return true

func refit_cost() -> Dictionary:
	return {"ferrite": 24 + hull_refit * 7, "crystal": 8 + hull_refit * 3}

func upgrade_refit() -> bool:
	if hull_refit >= 3 + galaxy or not pay(refit_cost()): return false
	hull_refit += 1; hull = minf(max_hull(), hull + 5)
	return true

func take_damage(amount: float) -> bool:
	var incoming = maxf(amount, 0.0)
	var absorbed = minf(shield, incoming)
	shield -= absorbed
	hull = maxf(0.0, hull - incoming + absorbed)
	return hull <= 0.0

func collect(type: String, amount: int) -> void:
	if not cargo.has(type) or amount <= 0:
		return
	cargo[type] += amount
	mined += amount
	score += amount * 15

func serialize() -> Dictionary:
	return {"schema": 2, "galaxy": galaxy, "stage": stage, "stage_resolved": stage_resolved, "campaign_complete": campaign_complete,
		"cleared_stages": cleared_stages, "magnet_level": magnet_level, "reactor_level": reactor_level, "hull_refit": hull_refit,
		"ship_id": ship_id, "weapon_id": weapon_id, "level": level, "shield_level": shield_level,
		"missile_level": missile_level, "side_id": side_id, "side_level": side_level, "side_spent": side_spent.duplicate(),
		"hull": hull, "shield": shield, "cargo": cargo.duplicate(), "spent": spent.duplicate(),
		"kits": kits, "novas": novas, "route": route, "route_time": route_time, "time": time, "score": score,
		"mined": mined, "kills": kills, "cleared_routes": cleared_routes, "milestone_base": milestone_base}

static func restore(data: Dictionary) -> RunState:
	if not Catalog.valid_ship(data.get("ship_id", "")) or not Catalog.WEAPONS.has(data.get("weapon_id", "")):
		return null
	var state = create(data.ship_id)
	state.weapon_id = data.weapon_id
	state.level = clampi(int(data.get("level", 1)), 1, 5)
	state.shield_level = clampi(int(data.get("shield_level", 0)), 0, 3)
	state.missile_level = clampi(int(data.get("missile_level", 0)), 0, 3)
	state.galaxy = clampi(int(data.get("galaxy", 0)), 0, Campaign.GALAXIES - 1)
	state.stage = clampi(int(data.get("stage", 0)), 0, Campaign.STAGES - 1)
	state.stage_resolved = bool(data.get("stage_resolved", false))
	state.campaign_complete = bool(data.get("campaign_complete", false))
	state.cleared_stages = clampi(int(data.get("cleared_stages", int(data.get("cleared_routes", 0)) / 3)), 0, Campaign.GALAXIES * Campaign.STAGES)
	state.magnet_level = clampi(int(data.get("magnet_level", 0)), 0, 5)
	state.reactor_level = clampi(int(data.get("reactor_level", 0)), 0, 201)
	state.hull_refit = clampi(int(data.get("hull_refit", 0)), 0, 102)
	state.side_id = data.get("side_id", "pulse") if Catalog.SIDE_WEAPONS.has(data.get("side_id", "pulse")) else "pulse"
	state.side_level = clampi(int(data.get("side_level", 0)), 0, 3)
	state.hull = clampf(float(data.get("hull", state.max_hull())), 0.0, state.max_hull())
	state.shield = clampf(float(data.get("shield", state.max_shield())), 0.0, state.max_shield())
	for key in Catalog.MINERALS:
		state.cargo[key] = clampi(int(data.get("cargo", {}).get(key, 0)), 0, 2000000)
		state.spent[key] = clampi(int(data.get("spent", {}).get(key, 0)), 0, 2000000)
		state.side_spent[key] = clampi(int(data.get("side_spent", {}).get(key, 0)), 0, 2000000)
	state.kits = clampi(int(data.get("kits", 0)), 0, 4)
	state.novas = clampi(int(data.get("novas", 0)), 0, 2)
	state.route = clampi(int(data.get("route", 0)), 0, Campaign.LEGS - 1)
	state.route_time = maxf(float(data.get("route_time", 0.0)), 0.0)
	state.time = maxf(float(data.get("time", 0.0)), 0.0)
	state.score = maxi(int(data.get("score", 0)), 0)
	state.mined = maxi(int(data.get("mined", 0)), 0)
	state.kills = maxi(int(data.get("kills", 0)), 0)
	state.cleared_routes = maxi(int(data.get("cleared_routes", 0)), 0)
	state.milestone_base = maxi(int(data.get("milestone_base", 0)) / (3 if int(data.get("schema", 1)) < 2 else 1), 0)
	return state
