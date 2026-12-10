class_name RunState
extends RefCounted

var difficulty_id: String = "standard"
var run_id: String = ""
var stage_damage: int = 0
var galaxy_clean_through := 0
var practice: bool = false
var exploration: Dictionary = ExpeditionLog.empty()
var fleet_risk: bool = false
var lost_ships: Array = []

var ship_id: String = "kestrel"
var weapon_id: String = "pulse"
var level: int = 1
var speed_level: int = 1
var weapon_fault: int = 0
var damage_wear: float = 0.0
var weapon_bank: Dictionary = {}
var side_bank: Dictionary = {}
var in_belt: bool = false
var belt_completed: bool = false
var discoveries: Array = []
var credits: int = 3
var deaths: int = 0
var mission_records: Dictionary = {}
var weapon_mods: Dictionary = {}
var mods_enabled: Dictionary = {}
var signature_bank: Dictionary = {}
var story_state: Dictionary = {}
var shield_level: int = 0
var missile_level: int = 0
var magnet_level: int = 0
var reactor_level: int = 0
var hull_refit: int = 0
var engine_level: int = 0
var side_id: String = "pulse"
var side_level: int = 0
var side_spent: Dictionary = Catalog.inventory()
var hull: float = 90.0
var shield: float = 65.0
var cargo: Dictionary = Catalog.inventory()
var spent: Dictionary = Catalog.inventory()
var kits: int = 1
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

static func create(id: String = "kestrel", profile: Dictionary = {}, mode: String = "standard") -> RunState:
	var state = RunState.new()
	state.difficulty_id = Difficulty.valid(mode)
	state.fleet_risk = Difficulty.rules(state.difficulty_id).fleet_risk
	state.run_id = "%d-%d" % [int(Time.get_unix_time_from_system()*1000000),Time.get_ticks_usec()]
	state.ship_id = id if Catalog.valid_ship(id) else "kestrel"
	state.weapon_id = "hybrid" if state.ship().generation > 0 else "pulse"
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
	return weapon_for(weapon_id)

func max_hull() -> float:
	return ship().hull + hull_refit * doctrine().refit

func max_shield() -> float:
	return ShipDoctrine.shield_capacity(ship(), shield_level)

func doctrine() -> Dictionary:
	return ShipDoctrine.profile(ship())

func maneuver_speed() -> float:
	return ship().speed * ShipDoctrine.engine_multiplier(ship(), engine_level)

func maneuver_acceleration(braking: bool = false) -> float:
	return maneuver_speed() * (doctrine().brake if braking else doctrine().accel) * (1.0 + mini(engine_level,doctrine().engine) * 0.004)

func engine_cost() -> Dictionary:
	if engine_level >= doctrine().engine: return {}
	return Economy.fabrication({"ferrite":20+engine_level*8, "crystal":8+engine_level*4, "iridium":engine_level/8},self)

func engine_lock() -> String:
	if engine_level >= doctrine().engine: return "BU GÖVDE İÇİN MAKSİMUM"
	var required = ceili(engine_level * 990.0 / (doctrine().engine - 1))
	return "%d STAGE TAMAMLA" % required if engine_level >= ShipDoctrine.engine_tiers(ship(),total_progress()) else ""

func upgrade_engine() -> bool:
	if not engine_lock().is_empty() or not pay(engine_cost()): return false
	engine_level += 1; return true

func total_progress() -> int:
	return maxi(milestone_base, cleared_stages)

func route_spec() -> Dictionary:
	if ExpeditionLog.active(self):
		var event: Dictionary = exploration.activity
		var objective := ExpeditionText.t("scans") % [0, ExpeditionBiomes.target_count(event)]
		if event.type == "rescue": objective = ExpeditionText.t("rescue_scan")
		if event.type == "probe": objective = ExpeditionText.t("probe")
		return {"title":ExpeditionText.t(event.type),"duration":float(event.duration),"color":Color("c5a6ff"),"station":"ATLAS","objective":objective,"subtitle":ExpeditionText.t(event.type+"_help")}
	if in_belt: return {"title": "GEÇİT KUŞAĞI", "duration": 32.0 + minf(12, galaxy * 0.4), "color": Color("ff9a7d"), "station": "GEÇİT HANGARI", "objective": "ATEŞ KAPALI · SADECE MANEVRA", "subtitle": "Silahlar güvenlik kilidinde. Boş koridorları izle; kuşağı geçince hangarda bakım yap."}
	return Campaign.route(galaxy, stage, route)

func damage_power() -> float:
	return ship().weapon_power + mini(reactor_level,doctrine().reactor) * 0.025

func magnet_radius() -> float:
	return minf(420, ship().magnet + magnet_level * 35)

func mineral_yield() -> int:
	return 1 + galaxy / 17

func next_weapon_id() -> String:
	var available = available_weapons()
	return available[(available.find(weapon_id) + 1) % available.size()]

func advance_stage() -> bool:
	if not stage_resolved or stage >= Campaign.STAGES - 1 or campaign_complete: return false
	stage_damage = 0
	stage += 1; route = 0; route_time = 0; stage_resolved = false
	return true

func advance_galaxy() -> bool:
	if not stage_resolved or stage != Campaign.STAGES - 1 or galaxy >= Campaign.GALAXIES - 1 or campaign_complete: return false
	stage_damage = 0
	galaxy_clean_through = 0
	galaxy += 1; stage = 0; route = 0; route_time = 0; stage_resolved = false; belt_completed = false
	return true

func equip_ship(id: String) -> bool:
	if not Catalog.valid_ship(id): return false
	store_weapon()
	var hull_ratio = hull / max_hull()
	var shield_ratio = shield / max_shield()
	ship_id = id
	# Each reward hull owns its signature. Replacements must mount it too,
	# regardless of the generic weapon carried by the previous hull.
	if ship().generation > 0:
		weapon_id = "hybrid"
	elif weapon_id == "hybrid":
		weapon_id = "pulse"
	load_weapon()
	hull = maxf(1, max_hull() * hull_ratio); shield = max_shield() * shield_ratio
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
	return Armory.cost(self)

func upgrade_lock() -> String:
	return Armory.lock(self)

func upgrade_weapon() -> bool:
	if not upgrade_lock().is_empty() or not pay(weapon_cost()):
		return false
	var cost = weapon_cost()
	for key in cost: spent[key] = spent.get(key, 0) + cost[key]
	level += 1
	store_weapon()
	return true

func switch_weapon() -> Dictionary:
	store_weapon()
	weapon_id = next_weapon_id()
	load_weapon()
	return Catalog.inventory()

func shield_cost() -> Dictionary:
	if shield_level >= doctrine().shield: return {}
	var cost = {"ferrite":8+6*shield_level,"crystal":9+5*shield_level}
	if shield_level >= 8: cost.iridium = shield_level / 4
	if shield_level >= 20: cost.cobalt = shield_level / 12
	return Economy.fabrication(cost,self)

func shield_lock() -> String:
	if shield_level >= doctrine().shield: return "BU GÖVDE İÇİN MAKSİMUM"
	var required = ceili((shield_level - 2) * 990.0 / (doctrine().shield - 3))
	return "%d STAGE TAMAMLA" % required if shield_level >= ShipDoctrine.shield_tiers(ship(),total_progress()) else ""

func upgrade_shield() -> bool:
	if not shield_lock().is_empty() or not pay(shield_cost()):
		return false
	var capacity = max_shield()
	shield_level += 1
	shield = minf(max_shield(), shield + max_shield() - capacity)
	return true

func repair_cost() -> Dictionary:
	var ferrite_rate := float(Difficulty.rules(difficulty_id).get("repair_ferrite", .60))
	return {"ferrite": ceili(maxf(0.0, max_hull() - hull) * ferrite_rate) + weapon_fault * 6, "crystal": weapon_fault * 3}

func repair() -> bool:
	if (hull >= max_hull() and weapon_fault == 0) or not pay(repair_cost()):
		return false
	hull = max_hull()
	weapon_fault = 0; damage_wear = 0
	return true

func buy_kit() -> bool:
	if kits >= 4 or not pay(kit_cost()):
		return false
	kits += 1
	return true

func use_kit() -> float:
	if in_belt or kits <= 0 or hull >= max_hull() or not pay(field_repair_cost()):
		return 0.0
	var before = hull
	hull = minf(hull + minf(30, max_hull() * 0.25), max_hull())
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
	side_bank[side_id] = {"level": side_level, "spent": side_spent.duplicate()}
	var order = ["pulse", "laser", "plasma"]
	side_id = order[(order.find(side_id) + 1) % order.size()]
	var record = side_bank.get(side_id, {})
	side_level = int(record.get("level", 0)); side_spent = record.get("spent", Catalog.inventory()).duplicate()
	return Catalog.inventory()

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
	return mini(doctrine().reactor,2+floori(clampf(total_progress()/999.0,0,1)*(doctrine().reactor-2)))

func reactor_cost() -> Dictionary:
	return Economy.fabrication({"ferrite":26+ceili(reactor_level*4.5),"crystal":12+reactor_level*3,"iridium":2+ceili(reactor_level*1.6)},self)

func upgrade_reactor() -> bool:
	if reactor_level >= reactor_limit() or not pay(reactor_cost()): return false
	reactor_level += 1
	return true

func refit_cost() -> Dictionary:
	return Economy.fabrication({"ferrite":24+hull_refit*7,"crystal":8+ceili(hull_refit*3.5)},self)

func refit_limit() -> int:
	var progress=total_progress()
	return 1+int(progress>=4) if progress<8 else mini(102,3+(progress-8)/10)

func upgrade_refit() -> bool:
	if hull_refit >= refit_limit() or not pay(refit_cost()): return false
	var capacity = max_hull()
	hull_refit += 1; hull = minf(max_hull(), hull + max_hull() - capacity)
	return true

func take_damage(amount: float) -> bool:
	var incoming = maxf(amount, 0.0) * Difficulty.rules(difficulty_id).damage
	if incoming > 0 and stage_damage >= 0: stage_damage += 1
	var absorbed = minf(shield, incoming)
	shield -= absorbed
	hull = maxf(0.0, hull - incoming + absorbed)
	damage_wear += incoming - absorbed
	if damage_wear >= max_hull() * 0.4:
		weapon_fault = mini(3, weapon_fault + 1); damage_wear = 0.0
	return hull <= 0.0

func collect(type: String, amount: int) -> void:
	if not cargo.has(type) or amount <= 0:
		return
	cargo[type] += amount
	mined += amount
	score += amount * 15

func award_credit() -> bool:
	# Existing saves keep earned credits; new awards do not grow beyond six.
	if credits>=6:return false
	credits+=1;return true

func serialize() -> Dictionary:
	store_weapon()
	return {"schema": 9, "exploration":exploration.duplicate(true),"fleet_risk":fleet_risk,"lost_ships":lost_ships.duplicate(),"difficulty_id":difficulty_id, "run_id":run_id, "stage_damage":stage_damage, "galaxy_clean_through":galaxy_clean_through, "practice":practice, "engine_level": engine_level, "signature_bank": signature_bank.duplicate(), "story_state": story_state.duplicate(true), "credits": credits, "deaths": deaths, "mission_records": mission_records.duplicate(), "weapon_mods": weapon_mods.duplicate(), "mods_enabled": mods_enabled.duplicate(),
		"speed_level": speed_level, "weapon_fault": weapon_fault, "damage_wear": damage_wear,
		"weapon_bank": weapon_bank.duplicate(true), "side_bank": side_bank.duplicate(true), "in_belt": in_belt,
		"belt_completed": belt_completed, "discoveries": discoveries.duplicate(),
		"galaxy": galaxy, "stage": stage, "stage_resolved": stage_resolved, "campaign_complete": campaign_complete,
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
	state.exploration = ExpeditionLog.restore(data.get("exploration",{}))
	state.difficulty_id = Difficulty.legacy_id(str(data.get("difficulty_id","standard")),2 if int(data.get("schema",0))>=9 else 0)
	state.fleet_risk = bool(data.get("fleet_risk", Difficulty.rules(state.difficulty_id).fleet_risk))
	state.lost_ships = data.get("lost_ships",[]).filter(func(id):return id is String and Catalog.valid_ship(id)) if data.get("lost_ships") is Array else []
	state.run_id = str(data.get("run_id","legacy-campaign"))
	state.stage_damage = maxi(-1,int(data.get("stage_damage",-1)))
	state.galaxy_clean_through = clampi(int(data.get("galaxy_clean_through", 0 if int(data.get("stage", 0)) == 0 else -1)), -1, Campaign.STAGES)
	state.practice = bool(data.get("practice",false))
	state.credits = clampi(int(data.get("credits", 3)), 0, 99)
	state.deaths = maxi(0, int(data.get("deaths", 0)))
	state.mission_records = data.get("mission_records", {}).duplicate()
	state.weapon_mods = data.get("weapon_mods", {}).duplicate()
	state.mods_enabled = data.get("mods_enabled", {}).duplicate()
	state.signature_bank = data.get("signature_bank", {}).duplicate()
	state.story_state = data.get("story_state", {}).duplicate(true)
	if int(data.get("schema",1)) < 5:
		var tasks = state.story_state.get("tasks",{})
		for key in state.mission_records:
			var parts = str(key).split(":")
			if parts.size() == 2:
				var g = int(parts[0]); var s = int(parts[1]); tasks[key] = Scenario.mission(g,s) if g < 2 else ["mine","rescue","ore","escort","relay","pulsar"][(g+s)%6]
		state.story_state.tasks = tasks
	state.level = clampi(int(data.get("level", 1)), 1, Armory.MAX_POWER)
	state.speed_level = clampi(int(data.get("speed_level", 1)), 1, Armory.MAX_SPEED)
	state.weapon_fault = clampi(int(data.get("weapon_fault", 0)), 0, 3)
	state.damage_wear = maxf(0, float(data.get("damage_wear", 0)))
	state.weapon_bank = data.get("weapon_bank", {}).duplicate(true)
	state.side_bank = data.get("side_bank", {}).duplicate(true)
	state.in_belt = bool(data.get("in_belt", false)); state.belt_completed = bool(data.get("belt_completed", false))
	state.discoveries = data.get("discoveries", []).duplicate()
	state.shield_level = clampi(int(data.get("shield_level", 0)), 0, ShipDoctrine.MAX_SHIELD)
	state.engine_level = clampi(int(data.get("engine_level", 0)), 0, ShipDoctrine.MAX_ENGINE)
	state.missile_level = clampi(int(data.get("missile_level", 0)), 0, 3)
	state.galaxy = clampi(int(data.get("galaxy", 0)), 0, Campaign.GALAXIES - 1)
	state.stage = clampi(int(data.get("stage", 0)), 0, Campaign.STAGES - 1)
	state.stage_resolved = bool(data.get("stage_resolved", false))
	state.campaign_complete = bool(data.get("campaign_complete", false))
	state.cleared_stages = clampi(int(data.get("cleared_stages", int(data.get("cleared_routes", 0)) / 3)), 0, Campaign.GALAXIES * Campaign.STAGES)
	state.magnet_level = clampi(int(data.get("magnet_level", 0)), 0, 5)
	state.reactor_level = clampi(int(data.get("reactor_level", 0)), 0, ShipDoctrine.MAX_REACTOR)
	state.hull_refit = clampi(int(data.get("hull_refit", 0)), 0, 102)
	state.side_id = data.get("side_id", "pulse") if Catalog.SIDE_WEAPONS.has(data.get("side_id", "pulse")) else "pulse"
	state.side_level = clampi(int(data.get("side_level", 0)), 0, 3)
	state.hull = clampf(float(data.get("hull", state.max_hull())), 0.0, state.max_hull())
	if int(data.get("schema",1)) < 6:
		var legacy_capacity = state.ship().hull + state.hull_refit * 5.0
		state.hull = clampf(float(data.get("hull",legacy_capacity)) / legacy_capacity,0,1) * state.max_hull()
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

func available_weapons() -> Array:
	var result = Armory.ORDER.duplicate()
	if ship().generation == 0: result.erase("hybrid")
	return result

func weapon_key() -> String:
	return ship_id + ":hybrid" if weapon_id == "hybrid" else weapon_id

func store_weapon() -> void:
	weapon_bank[weapon_key()] = {"power": level, "speed": speed_level, "spent": spent.duplicate()}

func load_weapon() -> void:
	var record = weapon_bank.get(weapon_key(), {})
	if record.is_empty() and weapon_id == "hybrid":
		var power_floor = 1; var speed_floor = 1
		for key in weapon_bank:
			power_floor = maxi(power_floor, int(weapon_bank[key].get("power", 1)))
			speed_floor = maxi(speed_floor, int(weapon_bank[key].get("speed", 1)))
		record = {"power": power_floor, "speed": speed_floor}
	level = clampi(int(record.get("power", 1)), 1, Armory.MAX_POWER)
	speed_level = clampi(int(record.get("speed", 1)), 1, Armory.MAX_SPEED)
	spent = record.get("spent", Catalog.inventory()).duplicate()

func weapon_stats() -> Dictionary:
	return Armory.stats(self)

func speed_cost() -> Dictionary:
	return Armory.cost(self, true)

func speed_lock() -> String:
	return Armory.lock(self, true)

func upgrade_speed() -> bool:
	if not speed_lock().is_empty() or not pay(speed_cost()): return false
	speed_level += 1; store_weapon(); return true

func field_repair_cost() -> Dictionary:
	var amount = minf(minf(30, max_hull() * 0.25), max_hull() - hull)
	return {"ferrite": maxi(4, ceili(amount * 0.7)), "crystal": 2}

func recharge_cost() -> Dictionary:
	return {"crystal": maxi(1, ceili((max_shield() - shield) * 0.25))}

func recharge() -> bool:
	if shield >= max_shield() or not pay(recharge_cost()): return false
	shield = max_shield(); return true

func mod_active() -> bool:
	return bool(weapon_mods.get(weapon_key(), false)) and bool(mods_enabled.get(weapon_key(), true))

func toggle_mod() -> bool:
	if weapon_mods.get(weapon_key(), false):
		mods_enabled[weapon_key()] = not mod_active(); return true
	if total_progress() < 3 or not pay(Scenario.mod_cost(weapon_id)): return false
	weapon_mods[weapon_key()] = true; mods_enabled[weapon_key()] = true; return true

func buy_replacement(id: String, owned: Array) -> bool:
	if hull > 0 or credits <= 0 or not ExpeditionLog.fleet(self,owned).has(id) or not Catalog.valid_ship(id): return false
	credits -= 1
	stage_damage = maxi(1,stage_damage) # A lost hull cannot earn a clean-stage badge on retry.
	equip_ship(id)
	for key in cargo: cargo[key] = int(cargo[key] * 0.75)
	hull = max_hull(); shield = max_shield(); weapon_fault = 0; damage_wear = 0
	kits = maxi(1, kits); route_time = 0
	return true

func weapon_for(id: String) -> WeaponSpec:
	return SignatureArsenal.weapon(ship().generation) if id == "hybrid" and ship().generation > 0 else Catalog.WEAPONS[id]

func signature_tier() -> int:
	return int(signature_bank.get(ship_id, 1)) if ship().generation > 0 else 0

func signature_cost() -> Dictionary:
	if ship().generation == 0 or signature_tier() >= 3: return {}
	return {"ferrite": 18 * signature_tier() * mineral_yield(), "crystal": 12 * signature_tier() * mineral_yield(), "iridium": 3 * signature_tier() * mineral_yield(), "cobalt": signature_tier()}

func signature_lock() -> String:
	if ship().generation == 0: return "BU GÖVDE TEMEL SİLAH AR-GE’SİNİ KULLANIR"
	if signature_tier() >= 3: return "ÖZEL ÇEKİRDEK TAMAM"
	var required = mini(1000, ship().generation * 10 + (3 if signature_tier() == 1 else 7))
	return "%d STAGE GEREKİR" % required if total_progress() < required else ""

func upgrade_signature() -> bool:
	if not signature_lock().is_empty() or not pay(signature_cost()): return false
	signature_bank[ship_id] = signature_tier() + 1; return true

func aid_cost() -> Dictionary:
	return ExpeditionLog.contract_cost(self)

func aid_sent() -> bool:
	return ExpeditionLog.contract_done(self)

func send_aid() -> bool:
	if not ExpeditionLog.reserve_contract(self): return false
	return ExpeditionLog.finish_contract(self,ExpeditionLog.contract_key(self),true)

func record_story_task(type: String) -> void:
	var tasks = story_state.get("tasks", {})
	tasks[Scenario.mission_key(self)] = type; story_state.tasks = tasks

func chapter_stats(index: int) -> Dictionary:
	var result = {"aid": 0, "rescue": 0, "escort": 0, "relay": 0}
	for key in story_state.get("aid", {}):
		if int(key) / 10 == index and story_state.aid[key]: result.aid += 1
	for key in mission_records:
		var parts = str(key).split(":")
		if parts.size() != 2 or int(parts[0]) / 10 != index: continue
		var type = story_state.get("tasks", {}).get(key, Scenario.mission(int(parts[0]), int(parts[1])))
		if result.has(type): result[type] += 1
	return result

func calibration_cost() -> Dictionary:
	var result = Catalog.inventory()
	var temporary = RunState.restore(serialize())
	while temporary.upgrade_lock().is_empty():
		for key in temporary.weapon_cost(): result[key] += temporary.weapon_cost()[key]
		temporary.level += 1
	while temporary.speed_lock().is_empty():
		for key in temporary.speed_cost(): result[key] += temporary.speed_cost()[key]
		temporary.speed_level += 1
	return result

func calibrate_weapon() -> bool:
	var power_target = maxi(level, Armory.unlocked_tier(total_progress()))
	var speed_target = maxi(speed_level, Armory.unlocked_tier(total_progress(),true))
	if power_target == level and speed_target == speed_level: return false
	var cost = calibration_cost()
	if not pay(cost): return false
	for key in cost: spent[key] = spent.get(key,0) + cost[key]
	level = power_target; speed_level = speed_target; store_weapon(); return true
