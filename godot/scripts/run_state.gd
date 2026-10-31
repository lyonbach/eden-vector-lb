class_name RunState
extends RefCounted

var ship_id: String = "kestrel"
var weapon_id: String = "pulse"
var level: int = 1
var shield_level: int = 0
var missile_level: int = 0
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
var route_time: float = 0.0
var time: float = 0.0
var score: int = 0
var mined: int = 0
var kills: int = 0
var cleared_routes: int = 0
var milestone_base: int = 0

static func create(id: String = "kestrel", profile: Dictionary = {}) -> RunState:
	var state = RunState.new()
	state.ship_id = id if Catalog.SHIPS.has(id) else "kestrel"
	state.level = state.ship().starting_level
	state.hull = state.max_hull()
	state.shield = state.max_shield()
	state.milestone_base = int(profile.get("routes", 0))
	var bank = profile.get("bank", {})
	for key in Catalog.MINERALS:
		state.cargo[key] = clampi(int(bank.get(key, 0)), 0, 100000)
	state.cargo.ferrite += 12
	state.cargo.crystal += 5
	state.cargo.iridium += 2
	return state

func ship() -> ShipSpec:
	return Catalog.SHIPS[ship_id]

func weapon() -> WeaponSpec:
	return Catalog.WEAPONS[weapon_id]

func max_hull() -> float:
	return ship().hull

func max_shield() -> float:
	return ship().shield + shield_level * 25.0

func total_progress() -> int:
	return milestone_base + cleared_routes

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
		return "%d SEKTÖR TAMAMLAMA GEREKİR (%d/%d)" % [required, total_progress(), required]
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
	weapon_id = "laser" if weapon_id == "pulse" else "pulse"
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
	if kits >= 4 or not pay({"ferrite": 12}):
		return false
	kits += 1
	return true

func use_kit() -> float:
	if kits <= 0 or hull >= max_hull():
		return 0.0
	var before = hull
	hull = minf(hull + 45.0, max_hull())
	kits -= 1
	return hull - before

func missile_cost() -> Dictionary:
	var costs = [{"ferrite": 24, "iridium": 4}, {"ferrite": 36, "iridium": 8}, {"ferrite": 52, "iridium": 14}]
	return costs[missile_level] if missile_level < 3 else {}

func upgrade_missile() -> bool:
	if missile_level >= 3 or not pay(missile_cost()):
		return false
	missile_level += 1
	return true

func side_weapon() -> SideWeaponSpec:
	return Catalog.SIDE_WEAPONS[side_id]

func side_cost() -> Dictionary:
	return side_weapon().costs[side_level] if side_level < 3 else {}

func side_lock() -> String:
	if side_level >= 3:
		return "EN YÜKSEK SEVİYE"
	var required = side_weapon().milestones[side_level]
	return "%d SEKTÖR GEREKİR (%d/%d)" % [required, total_progress(), required] if total_progress() < required else ""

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
	return {"ship_id": ship_id, "weapon_id": weapon_id, "level": level, "shield_level": shield_level,
		"missile_level": missile_level, "side_id": side_id, "side_level": side_level, "side_spent": side_spent.duplicate(),
		"hull": hull, "shield": shield, "cargo": cargo.duplicate(), "spent": spent.duplicate(),
		"kits": kits, "novas": novas, "route": route, "route_time": route_time, "time": time, "score": score,
		"mined": mined, "kills": kills, "cleared_routes": cleared_routes, "milestone_base": milestone_base}

static func restore(data: Dictionary) -> RunState:
	if not Catalog.SHIPS.has(data.get("ship_id", "")) or not Catalog.WEAPONS.has(data.get("weapon_id", "")):
		return null
	var state = create(data.ship_id)
	state.weapon_id = data.weapon_id
	state.level = clampi(int(data.get("level", 1)), 1, 5)
	state.shield_level = clampi(int(data.get("shield_level", 0)), 0, 3)
	state.missile_level = clampi(int(data.get("missile_level", 0)), 0, 3)
	state.side_id = data.get("side_id", "pulse") if Catalog.SIDE_WEAPONS.has(data.get("side_id", "pulse")) else "pulse"
	state.side_level = clampi(int(data.get("side_level", 0)), 0, 3)
	state.hull = clampf(float(data.get("hull", state.max_hull())), 0.0, state.max_hull())
	state.shield = clampf(float(data.get("shield", state.max_shield())), 0.0, state.max_shield())
	for key in Catalog.MINERALS:
		state.cargo[key] = clampi(int(data.get("cargo", {}).get(key, 0)), 0, 100000)
		state.spent[key] = clampi(int(data.get("spent", {}).get(key, 0)), 0, 100000)
		state.side_spent[key] = clampi(int(data.get("side_spent", {}).get(key, 0)), 0, 100000)
	state.kits = clampi(int(data.get("kits", 0)), 0, 4)
	state.novas = clampi(int(data.get("novas", 0)), 0, 2)
	state.route = clampi(int(data.get("route", 0)), 0, Catalog.ROUTES.size() - 1)
	state.route_time = maxf(float(data.get("route_time", 0.0)), 0.0)
	state.time = maxf(float(data.get("time", 0.0)), 0.0)
	state.score = maxi(int(data.get("score", 0)), 0)
	state.mined = maxi(int(data.get("mined", 0)), 0)
	state.kills = maxi(int(data.get("kills", 0)), 0)
	state.cleared_routes = maxi(int(data.get("cleared_routes", 0)), 0)
	state.milestone_base = maxi(int(data.get("milestone_base", 0)), 0)
	return state
