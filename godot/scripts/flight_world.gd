class_name FlightWorld
extends Node2D

const AlienHull = preload("res://scripts/enemy_hull.gd")
const Hull = preload("res://scripts/player_hull.gd")
const Encounters = preload("res://scripts/encounter_visuals.gd")
const Passage = preload("res://scripts/rock_passage.gd")
const Fittings = preload("res://scripts/ship_fittings.gd")
const Obstacles=preload("res://scripts/flight_obstacles.gd")
const TouchDrive=preload("res://scripts/touch_steering.gd")

signal route_finished
signal victory
signal defeat
signal notice(message: String)
signal mission_receipt(message: String)
signal sound(name: String)
signal comms(speaker: String, line: String)
signal tactile(kind: String)

const DAMAGE_PULSE_DURATION := 0.36
const TARGET_HIT_DURATION := 0.15
const ROCK_HEAT_DURATION := 0.48
const FIRST_GATE_DELAY := 13.0
const GATE_INTERVAL := 16.0
const GATE_SPEED := 145.0
const ENEMY_CRUISE_SPEED := 120.0
const RELAY_RADIUS := 120.0
const RELAY_LINK_SECONDS := 4.0

var obstacles=Obstacles.new()
var obstacle_fx_cooldown=0.0
var run: RunState
var active: bool = false
var player: Vector2 = Vector2(285, 450)
var velocity: Vector2 = Vector2.ZERO
var hazards: Array = []
var hazard_timer: float = 12.0
var special_delay: float = 35.0
var motherlode_spawned := false
var repair_cooldown: float = 0.0
var belt_gap: float = 0.5
var bank: float = 0.0
var mission: Dictionary = {}
var status_effects: Array = []
var signature_hits: int = 0
var gate_timer: float = FIRST_GATE_DELAY
var gates_spawned := 0
var player_mines: Array = []
var invulnerable: float = 0.0
var shield_delay: float = 0.0
var entities: Array = []
var shots: Array = []
var enemy_shots: Array = []
var minerals: Array = []
var missiles: Array = []
var particles: Array = []
var floaters: Array = []
var explosions: Array = []
var escape_actor: Dictionary = {}
var effects_paused: bool = false
var shock: float = -1.0
var shock_origin: Vector2
var shake: float = 0.0
var flash: float = 0.0
var flash_color: Color = Color("79edcb")
var damage_pulse: float = 0.0
var damage_to_hull := false
var next_id: int = 1
var fire_timer: float = 0.0
var missile_timer: float = 1.0
var auto_fire := true
var fire_held := false
var missile_held := false
var fire_requested := false
var missile_requested := false
var side_timer: float = 0.5
var spawn_timer: float = 1.0
var drone_timer: float = 22.0
var pickup_sound_timer: float = 0.0
var boss_spawned: bool = false
var defeated_boss: Dictionary = {}
var salvage_left:float=-1.0
var cleanup_announced: bool = false
var rng = RandomNumberGenerator.new()
var fx = RandomNumberGenerator.new()
var dragging: bool = false
var drag_index: int = -1
var drag_start: Vector2
var drag_current: Vector2
var drag_origin: Vector2
var support_timer: float = 0.0
var lattice_cooldown: float = 0.0

func _ready() -> void:
	rng.seed = 17813
	fx.seed = 7813

func bounds() -> Vector2:
	return get_viewport_rect().size

func begin(state: RunState) -> void:
	run = state
	rng.seed = Campaign.encounter_seed(state.galaxy, state.stage, state.route)
	next_id = 1
	reset_field()
	for i in 5:
		if not run.in_belt and not ExpeditionLog.active(run): spawn_asteroid(900.0 + i * 190.0)
	active = true

func reset_field() -> void:
	entities.clear(); shots.clear(); enemy_shots.clear(); minerals.clear(); missiles.clear()
	motherlode_spawned = false
	hazards.clear(); player_mines.clear(); mission.clear(); status_effects.clear(); signature_hits = 0; gate_timer = FIRST_GATE_DELAY; gates_spawned = 0; velocity = Vector2.ZERO; hazard_timer = 12.0; repair_cooldown = 0.0
	particles.clear(); floaters.clear(); explosions.clear(); escape_actor.clear()
	support_timer=0; lattice_cooldown=0
	rng.seed = Campaign.encounter_seed(run.galaxy, run.stage, run.route)
	player = Vector2(285, bounds().y * 0.5)
	belt_gap = .5
	cancel_drag()
	clear_fire_input()
	invulnerable = 2.0
	fire_timer = 0.0
	missile_timer = 1.0
	side_timer = 0.5
	spawn_timer = 1.0
	drone_timer = 3.0 if Difficulty.rank(run)>0 else 22.0 if run.galaxy == 0 and run.stage == 0 and run.route == 0 else 7.0
	shield_delay = 0.0
	boss_spawned = false; defeated_boss.clear(); cleanup_announced = false; salvage_left=-1.0
	shock = -1.0; flash = 0.0; shake = 0.0
	damage_pulse = 0.0
	setup_mission()
	obstacles.refresh(self)
	obstacle_fx_cooldown=0

func cancel_drag() -> void:
	dragging = false
	drag_index = -1

func set_weapon_trigger(missile: bool, held: bool) -> void:
	if missile:
		missile_requested = missile_requested or (held and not missile_held)
		missile_held = held
	else:
		fire_requested = fire_requested or (held and not fire_held)
		fire_held = held

func clear_fire_input() -> void:
	fire_held = false
	missile_held = false
	fire_requested = false
	missile_requested = false

func _input(event: InputEvent) -> void:
	# Release even when a finger ends over a GUI button instead of the flight area.
	if event is InputEventScreenTouch and event.index == drag_index and (not event.pressed or event.canceled):
		cancel_drag()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and drag_index == -1:
		cancel_drag()

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled and not dragging:
			start_drag(event.index, event.position)
		elif not event.pressed and event.index == drag_index:
			cancel_drag()
	elif event is InputEventScreenDrag:
		# iOS may deliver the first motion after focus/flight begins without its
		# original press. Only unhandled motion can acquire flight control: GUI
		# buttons and dialogs keep their own fingers, and a second finger cannot
		# replace the pilot's current finger.
		if not dragging:
			start_drag(event.index, event.position - event.relative)
		if event.index == drag_index:
			drag_current = event.position
			drag_start = TouchDrive.anchor(drag_start,drag_current,TouchDrive.radius(get_viewport()))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if event.pressed and not dragging:
			start_drag(-1, event.position)
		elif not event.pressed and drag_index == -1:
			cancel_drag()
	elif event is InputEventMouseMotion and dragging and drag_index == -1:
		drag_current = event.position

func start_drag(index: int, at: Vector2) -> void:
	dragging = true; drag_index = index; drag_start = at; drag_current = at; drag_origin = player

func spawn_asteroid(x: float = -1.0, extra: Dictionary = {}) -> void:
	if entities.size() >= 42: return
	var scheduled = EncounterRates.motherlode_time(run) if not motherlode_spawned and not extra.has("r") else -1.0
	var motherlode = scheduled >= 0 and run.route_time >= scheduled
	var radius = float(extra.get("r", rng.randf_range(98,126) if motherlode else rng.randf_range(25,65)))
	var ore = extra.get("ore", Economy.ore_type(run,rng))
	var special = int(extra.get("special", -1))
	if special < 0 and not run.in_belt and not motherlode and not extra.get("split", false) and special_delay <= 0 and rng.randf() < 0.035: special = AsteroidCatalog.pick(rng,run.discoveries)
	var rock_type = ["carbon", "metal", "ice", "shard"][rng.randi_range(0, 3)]
	if special >= 0:
		rock_type = AsteroidCatalog.SPECIAL[special].shape; ore = AsteroidCatalog.SPECIAL[special].ore
		radius = 68; special_delay = 65.0
		notice.emit("ARŞİV İZİ · " + AsteroidCatalog.SPECIAL[special].name)
	var shape = AsteroidCatalog.outline(rock_type, 20, rng)
	var y = extra.get("y", rng.randf_range(150 + radius, maxf(150 + radius, bounds().y - 145 - radius)))
	var health = EncounterRates.asteroid_health(run,radius) * (2.5 if special >= 0 else 1)
	if motherlode:
		health *= 3.4
		motherlode_spawned = true
		special_delay = maxf(special_delay, 24.0)
		notice.emit(ExpeditionText.t("motherlode"))
	var vx := -rng.randf_range(55,75) if motherlode else -rng.randf_range(115, 205) * (1.0 + minf(0.35, run.stage * 0.018 + run.galaxy * 0.004))
	entities.append({"id": next_id, "kind": "asteroid", "p": Vector2(x if x >= 0 else bounds().x + 100, y),
		"v": Vector2(extra.get("vx", vx), extra.get("vy", rng.randf_range(-12, 12))),
		"r": radius, "hp": health, "max_hp": health, "angle": rng.randf() * TAU,
		"spin": rng.randf_range(-0.45, 0.45), "ore": ore, "shape": shape, "rock_type": rock_type, "special": special,
		"detail_seed": rng.randi(), "vein":3 if motherlode or special>=0 else Economy.grade(rng),"motherlode":motherlode,"hit": 0.0, "dead": false, "split": extra.get("split", false)})
	next_id += 1

func spawn_drone(forced: String = "", entry: Vector2 = Vector2.INF) -> void:
	if entities.size() >= 32: return
	if not entry.is_finite():
		entry = Vector2(bounds().x + 90, rng.randf_range(170, bounds().y - 170))
	var pool = Scenario.enemy_pool(run.galaxy, run.stage)
	var kind = forced if not forced.is_empty() else pool[rng.randi_range(0, pool.size() - 1)]
	if forced.is_empty() and run.route == 1:
		var focus = {"scavengers": "scavenger", "snipers": "sniper", "shield": "bulwark", "swarm": "manta", "siege": "carrier"}.get(Scenario.mission(run.galaxy, run.stage), "")
		if not focus.is_empty() and rng.randf() < 0.65: kind = focus
	var health = Difficulty.rules(run.difficulty_id).health * {"carrier": 100.0, "bulwark": 80.0, "sniper": 40.0, "scavenger": 45.0, "interceptor": 35.0}.get(kind, 45.0) * Campaign.pressure(run.galaxy, run.stage, run.route) * EncounterRates.resilience(run)
	entities.append({"id": next_id, "kind": kind, "p": entry, "base_y": entry.y,
		"r": 39.0 if kind == "carrier" else 28.0, "hp": health, "max_hp": health, "age": 0.0, "phase": rng.randf() * TAU,
		"cooldown": 3.0 if kind == "sniper" else 2.4, "hit": 0.0, "dead": false, "stolen": {}})
	Encounters.normalize_size(entities[-1])
	if CreatureEcology.is_creature(kind):
		entities[-1].cooldown += float(entities[-1].phase) / TAU * .8
	if CosmicRegions.dyson(run.galaxy) and not ExpeditionLog.active(run) and not CreatureEcology.is_creature(kind):
		entities[-1].technology="solar";entities[-1].hp*=1.12;entities[-1].max_hp=entities[-1].hp
	next_id += 1

func spawn_boss() -> void:
	cleanup_announced = false; drone_timer = 10.0/float(Difficulty.rules(run.difficulty_id).get("drones",1.0))
	var spec = Campaign.boss(run.galaxy)
	var health = Campaign.boss_health(run.galaxy, run.stage) * Difficulty.boss_multiplier(run)
	entities.append({"id": next_id, "kind": "boss", "p": Vector2(bounds().x + 180, bounds().y * 0.5), "r": 108.0,
		"hp": health, "max_hp": health, "age": 0.0, "cooldown": 3.5, "hit": 0.0, "dead": false,
		"archetype": spec.archetype, "identity": run.galaxy, "volley":0, "color": spec.color, "rank": run.stage})
	next_id += 1; boss_spawned = true
	sound.emit("warning")
	comms.emit(spec.name, BossDialogue.arrival(run.galaxy, run.stage))

func get_boss() -> Dictionary:
	for entity in entities:
		if entity.kind == "boss" and not entity.dead:
			return entity
	return {}

func burst(at: Vector2, color: Color, count: int = 18, speed: float = 180.0) -> void:
	for i in count:
		if particles.size() >= 450:
			break
		var life = fx.randf_range(0.25, 1.0)
		particles.append({"p": at, "v": Vector2.from_angle(fx.randf() * TAU) * fx.randf_range(20, speed), "life": life, "total": life, "spark": count > 8, "color": color, "size": fx.randf_range(1.5, 4.0)})

func explosion(at: Vector2, radius: float, heavy: bool = false, effect: String = "") -> void:
	ExplosionDesign.create(self,at,radius,heavy,effect if not effect.is_empty() else "capital" if heavy else "fighter")

func loot(at: Vector2, type: String, value: int, scale_yield: bool = true) -> void:
	if minerals.size() >= 200: return
	minerals.append({"p": at + Vector2(rng.randf_range(-15, 15), rng.randf_range(-15, 15)), "v": Vector2(rng.randf_range(-110, -45), rng.randf_range(-45, 45)), "type": type, "value": value * (run.mineral_yield() * (2 if mission.get("type") == "ore" else 1) if scale_yield else 1), "age": 0.0, "spin": rng.randf() * TAU, "dead": false})

func destroy(entity: Dictionary, split: bool = true) -> void:
	if entity.dead:
		return
	entity.dead = true
	if CreatureEcology.is_creature(entity.kind):
		for shot in enemy_shots:
			if shot.get("owner", -1) == entity.id and shot.get("delay", 0) > 0:
				shot.dead = true
	if entity.get("formation",-1) == 0:
		for follower in entities:
			if follower.get("flock",-1) == entity.get("flock",-2): follower.flock_broken = true
	run.kills += 1
	if entity.kind == "boss":
		run.score += 4000
		notice.emit("BOSS YENİLDİ · GERİ ÇEKİLİYOR" if run.stage < 9 else MissionAftermath.t("collapse"))
		flash = 0.16; flash_color = Color("ffd89a"); shake = 9.0
		defeated_boss = entity.duplicate(true)
		if run.stage < Campaign.STAGES - 1:
			defeated_boss.retreating=true
			BossDamage.shed(self, defeated_boss, entity.max_hp)
			sound.emit("impact");sound.emit("warning")
		else:
			BossCollapse.begin(self,entity)
		for shot in enemy_shots:
			if shot.get("owner",-1)==entity.id and shot.get("delay",0)>0:shot.dead=true
		for hazard in hazards:
			if hazard.get("owner",-1)==entity.id and hazard.warning>0:hazard.life=0
		announce_cleanup()
		finish_transition_if_clear()
		return
	if entity.kind == "asteroid":
		rock_blast(entity, 1.4)
		if run.in_belt: return
		run.score += int(entity.r * 3)
		var special = int(entity.get("special", -1))
		if special >= 0:
			var record = AsteroidCatalog.SPECIAL[special]
			for key in record.bonus: loot(entity.p, key, record.bonus[key])
			if not run.discoveries.has(record.id): run.discoveries.append(record.id)
			run.score += 1500; notice.emit(record.name + " · NADİR NUMUNE / BONUS MADEN")
		Economy.asteroid_loot(self,entity)
		if split and entity.r > 55 and not entity.split and not entity.get("motherlode",false):
			for side in [-1, 1]:
				spawn_asteroid(entity.p.x + 20, {"r": entity.r * 0.37, "y": entity.p.y + side * entity.r * 0.45, "vy": side * 45, "ore": entity.ore, "split": true})
		if entity.r > 45 and run.novas < 2 and rng.randf() < 0.007:
			run.novas += 1
			notice.emit("NADİR NOVA ÇEKİRDEĞİ · +1 NOVA")
	else:
		sound.emit("explosion_large" if entity.kind == "carrier" else "explosion_medium" if entity.r > 40 else "explosion_small")
		explosion(entity.p, entity.r * 1.4, entity.kind == "carrier", ExplosionDesign.for_entity(entity))
		for key in entity.get("stolen", {}): loot(entity.p, key, entity.stolen[key], false)
		run.score += 350 if entity.kind == "carrier" else 200
		if not ExpeditionFlight.salvage_allowed(self):return
		Economy.enemy_loot(self,entity)

func can_target(entity: Dictionary, area: Vector2) -> bool:
	if entity.dead: return false
	var r: float = entity.r
	var inset = minf(96.0, area.x * .08)
	if run.galaxy == 0 and run.stage < 2: inset = minf(inset, 24.0)
	if entity.kind == "boss": inset = minf(inset, 44.0)
	var p: Vector2 = entity.p
	return p.x >= -r * .25 and p.x <= area.x - inset and p.y >= -r * .25 and p.y <= area.y + r * .25

func hit(entity: Dictionary, amount: float, source: String = "", shot_from: Vector2 = Vector2.INF, shot_to: Vector2 = Vector2.INF) -> void:
	if amount <= 0 or entity.dead or (not source.is_empty() and not can_target(entity, bounds())):
		return
	if Scenario.region(run.galaxy) == "swarm" and CreatureEcology.is_creature(entity.kind) and not entity.get("flock_broken",false) and entities.any(func(e): return not e.dead and e.id != entity.id and e.get("flock", -1) == entity.get("flock", -2) and e.p.distance_to(entity.p) < 120): amount *= .75
	if entity.kind == "bulwark" and sin(entity.get("age", 0.0) * 1.4) > 0 and source not in ["laser", "microwave"]: amount *= 0.4
	if entity.kind=="boss":amount*=BossArsenal.armor(entity)
	var previous_hp: float = entity.hp
	entity.hp -= amount
	if entity.kind == "boss" and entity.hp > 0.0:
		BossDamage.shed(self, entity, previous_hp)
	if entity.hp <= 0:
		destroy(entity)
	else:
		# Rapid weapons share a single local flash instead of piling up particles.
		if entity.hit <= .055:
			var normal = (shot_from - Vector2(entity.p)).normalized() if shot_from.is_finite() else Vector2.LEFT
			if shot_from.is_finite() and shot_to.is_finite() and not shot_from.is_equal_approx(shot_to):
				var contact = Geometry2D.get_closest_point_to_segment(entity.p, shot_from, shot_to)
				var entry = Geometry2D.segment_intersects_circle(shot_from, shot_to, entity.p, entity.r)
				if entry >= 0.0 and entry <= 1.0: contact = shot_from.lerp(shot_to, entry)
				normal = (contact - Vector2(entity.p)).normalized()
			entity.impact_normal = normal if not normal.is_zero_approx() else Vector2.LEFT
			entity.hit = TARGET_HIT_DURATION
			if entity.kind == "asteroid":
				entity.impact_local = entity.impact_normal.rotated(-entity.angle) * entity.r * .85
				entity.impact_heat = ROCK_HEAT_DURATION
		if not source.is_empty() and Rect2(Vector2.ZERO, bounds()).grow(entity.r).has_point(entity.p):
			sound.emit("hit_rock" if entity.kind == "asteroid" else "hit_hull")

func hurt(amount: float) -> void:
	if amount <= 0 or invulnerable > 0 or not active:
		return
	if run.exploration.active_gear=="lattice" and ExpeditionLog.gear_tier(run)>0 and lattice_cooldown<=0:
		amount*=1-(.30+ExpeditionLog.gear_tier(run)*.012);lattice_cooldown=28
		sound.emit("repair")
	invulnerable = 0.85; shield_delay = 8.0
	var previous_fault = run.weapon_fault
	var previous_hull = run.hull
	var destroyed = run.take_damage(amount)
	damage_to_hull = run.hull < previous_hull
	damage_pulse = DAMAGE_PULSE_DURATION
	shake = maxf(shake, 4.5 if damage_to_hull else 3.0)
	sound.emit("impact"); burst(player, Color("ff9479") if damage_to_hull else Color("79edcb"), 12)
	tactile.emit("damage")
	if run.weapon_fault > previous_fault: notice.emit("SİLAH ARIZASI %d/3 · HANGARDA BAKIM YAP" % run.weapon_fault)
	if destroyed:
		active = false
		defeat.emit()

func nova() -> void:
	if not active or run.in_belt or run.novas <= 0 or salvage_left>=0:
		return
	run.novas -= 1; shock = 0.0; shock_origin = player; shake = 11.0; flash = 0.2
	tactile.emit("nova")
	flash_color = Color("79edcb")
	enemy_shots.clear()
	for entity in entities.duplicate():
		if not can_target(entity, bounds()): continue
		if entity.kind == "boss":
			hit(entity, entity.max_hp * 0.12, "nova")
		else:
			destroy(entity, false)
	sound.emit("nova"); notice.emit("NOVA ATEŞLENDİ · KORİDOR TEMİZ")

func repair_kit() -> void:
	if not active:
		return
	if run.in_belt: notice.emit("KUŞAKTA TAMİR KAPALI · GEÇİT HANGARINA ULAŞ"); return
	if repair_cooldown > 0: notice.emit("TAMİR SOĞUMA SÜRESİ · %d sn" % ceili(repair_cooldown)); return
	var repaired = run.use_kit()
	if repaired <= 0:
		notice.emit("GÖVDE SAĞLAM" if run.hull >= run.max_hull() else "KİT VE MADEN GEREKİR · " + Catalog.cost_text(run.field_repair_cost()))
		return
	repair_cooldown = 12.0
	sound.emit("repair"); burst(player, Color("79edcb"), 20, 80)
	notice.emit("TAMİR TAMAMLANDI · +%d GÖVDE" % int(repaired))

func fire_weapon() -> void:
	if not weapons_can_fire() or shots.size() >= 200: return
	if run.weapon_id == "hybrid" and run.ship().generation > 0: SignatureArsenal.emit(self); return
	var stats = run.weapon_stats()
	for angle in Armory.angles(run):
		if shots.size() >= 200: break
		var kind = "laser" if run.weapon_id == "hybrid" else run.weapon_id
		var speed = 2050.0 if kind == "laser" else 650.0 if kind == "magma" else 880.0 if kind == "microwave" else 1150.0 * (1.1 if kind == "pulse" and run.level >= 50 else 1.0)
		var origin = player + Vector2(48, 0)
		shots.append({"p": origin, "previous": origin, "v": Vector2.from_angle(angle) * speed,
			"kind": kind, "damage": stats.damage * ((0.45 if run.mod_active() else 0.55) if run.weapon_id == "hybrid" else 1.0),
			"width": (18.0 + mini(run.level, 40) * 0.5) if kind == "microwave" else (8.0 + mini(run.level, 40) * 0.22) if kind in ["magma", "plasma"] else 2.0 + mini(run.level, 40) * 0.12,
			"length": stats.length, "travel": 0.0, "previous_travel": 0.0,
			"remaining": stats.pierce, "hits": [], "life": 1.7, "dead": false})
		if run.weapon_id == "hybrid":
			if shots.size() >= 200: break
			var plasma = shots[-1].duplicate(true)
			plasma.kind = "plasma"; plasma.v = Vector2.from_angle(angle) * 1100
			plasma.damage = stats.damage * (0.55 if run.mod_active() else 0.45); plasma.width = 7.0; plasma.length = 32.0
			shots.append(plasma)
	sound.emit(run.weapon_id)

func fire_side_weapons() -> void:
	if not weapons_can_fire() or run.side_level <= 0 or shots.size() >= 200:
		return
	var spec = run.side_weapon()
	var tier = run.side_level - 1
	for side in [-1, 1]:
		if shots.size() >= 200: break
		var origin = Fittings.muzzle(run.ship_id, player, bank, side, spec.angle)
		shots.append({"p": origin, "previous": origin, "v": Vector2.from_angle(side * spec.angle) * (1600 if spec.id == "laser" else 1050),
			"kind": spec.id, "source": "side", "color": spec.color, "damage": spec.damage[tier] * run.damage_power(), "width": 2.0 + run.side_level * 0.65,
			"length": spec.lengths[tier], "travel": 0.0, "previous_travel": 0.0,
			"remaining": spec.pierce[tier], "hits": [], "life": 1.2, "dead": false})
	sound.emit("side_" + spec.id)

func nearest_target(at: Vector2) -> Dictionary:
	var closest: Dictionary = {}
	var distance = INF
	var area = bounds()
	for entity in entities:
		if not can_target(entity, area):
			continue
		var candidate = at.distance_squared_to(entity.p)
		if candidate < distance:
			distance = candidate; closest = entity
	return closest

func fire_missiles() -> void:
	if not weapons_can_fire():return
	if run.in_belt or missiles.size() >= 18: return
	var target = nearest_target(player)
	if target.is_empty():
		return
	for i in run.missile_stats().count:
		var direction = -0.35 if i == 0 else 0.35
		missiles.append({"p": player + Vector2(3, -25 if i == 0 else 25), "angle": direction, "target": target.id, "life": 6.0, "dead": false, "trail": []})
	sound.emit("missile")
	missile_timer = run.missile_stats().interval

func _physics_process(dt: float) -> void:
	if not active or run == null:
		return
	tick(dt)

func _process(dt: float) -> void:
	if not effects_paused: tick_effects(minf(dt, 0.05))

func tick_effects(dt: float) -> void:
	for particle in particles:
		if particle.has("spin") and particle.has("angle"):particle.angle+=particle.spin*dt
		particle.p += particle.v * dt; particle.v *= exp(-dt * 1.8); particle.life -= dt
	particles = particles.filter(func(p): return p.life > 0)
	for blast in explosions: blast.age += dt
	explosions = explosions.filter(func(e): return e.age < e.duration)
	for floater in floaters: floater.p.y -= dt * 35; floater.life -= dt
	floaters = floaters.filter(func(f): return f.life > 0)
	if not defeated_boss.is_empty() and defeated_boss.get("retreating",false):defeated_boss.age+=dt
	if not escape_actor.is_empty():
		escape_actor.age += dt
		escape_actor.p.x += (110 + escape_actor.age * 700) * dt
		if escape_actor.p.x > bounds().x + 300: escape_actor.clear()
	if shock >= 0: shock += dt
	if shock > 1.4: shock = -1.0
	shake = maxf(0.0, shake - 25 * dt); flash = maxf(0.0, flash - dt)
	damage_pulse = maxf(0.0, damage_pulse - dt)

func enemy_attack(entity: Dictionary) -> void:
	if CreatureEcology.is_creature(entity.kind):
		CreatureEcology.attack(self, entity)
		return
	var aim = (player - entity.p).angle()
	if ExpeditionLog.active(run) and run.exploration.activity.type in ["probe","rescue"] and rng.randf()<.45:aim=(mission.p-entity.p).angle()
	var angles: Array[float] = []
	var speed = 275.0
	if mission.get("type") == "escort" and not mission.get("done", false) and rng.randf() < 0.35: aim = (mission.p - entity.p).angle()
	if entity.kind != "boss":
		var count = 3 if entity.kind == "carrier" else 1
		for i in count: angles.append(aim + (i - (count - 1) * 0.5) * 0.13)
		entity.cooldown = 3.0 if entity.kind == "sniper" else 2.5
		if entity.get("technology","")=="solar":
			angles.clear()
			for side in [-1,1]:angles.append(aim+side*.14)
			entity.cooldown=3.3;speed=300 if entity.kind=="sniper" else 250
		if entity.kind == "sniper" and entity.get("technology","")!="solar": speed = 420.0
	else:
		BossArsenal.fire(self,entity);return
	var challenge_attack=float(entity.get("expedition_attack",1.0))
	entity.cooldown/=challenge_attack
	speed*=sqrt(challenge_attack)
	var factor = Campaign.damage_scale(run.galaxy, run.stage)
	for angle in angles:
		if enemy_shots.size() >= 160: break
		enemy_shots.append({"p": entity.p + Vector2(-entity.r, 0), "v": Vector2.from_angle(angle) * speed,
			"r": 7.0 if entity.kind == "boss" else 6.0, "damage": 14.0 * factor, "life": 9.0, "dead": false,"look":"orb" if entity.get("technology","")=="solar" else "bolt","color":Color("f3cb79") if entity.get("technology","")=="solar" else Color("fa7a85")})

func tick(dt: float) -> void:
	if not active or run==null:return
	BossCollapse.tick(self,dt)
	if not active:return
	var area = bounds()
	var surface_or_cave: bool = ExpeditionLog.active(run) and run.exploration.activity.type in ["surface", "cave"]
	obstacle_fx_cooldown=maxf(0,obstacle_fx_cooldown-dt)
	run.time += dt
	if salvage_left<0:run.route_time+=dt
	else:salvage_left=maxf(0,salvage_left-dt)
	announce_cleanup()
	var previous_player = player
	tick_mission(dt); tick_player_mines(dt); tick_status(dt)
	if not active: return
	invulnerable = maxf(0.0, invulnerable - dt); shield_delay = maxf(0.0, shield_delay - dt)
	if shield_delay == 0.0 and run.shield < run.max_shield() * 0.35:
		run.shield = minf(run.max_shield() * 0.35, run.shield + 1.1 * dt)
	var movement = Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	var flight_area = ViewportLayout.flight_rect(get_viewport())
	if dragging:
		if drag_index>=0:
			movement=TouchDrive.direction(drag_start,drag_current,TouchDrive.radius(get_viewport()))
		else:
			var wanted=drag_origin+(drag_current-drag_start)*1.35
			var limited=wanted.clamp(flight_area.position,flight_area.end)
			drag_origin+=limited-wanted
			movement=(limited-player)/30.0
	velocity = velocity.move_toward(movement.limit_length(1.0) * run.maneuver_speed(), run.maneuver_acceleration(movement.length() < 0.1) * dt)
	player += velocity * dt
	var before_clamp=player
	player = player.clamp(flight_area.position, flight_area.end)
	if dragging and drag_index>=0:
		# Pressure beyond an edge must not accumulate a reverse-direction dead zone.
		for axis in 2:
			if not is_equal_approx(before_clamp[axis],player[axis]):
				drag_start[axis]=drag_current[axis];velocity[axis]=0
	ExpeditionFlight.after_move(self)
	if not active:return
	ExpeditionFlight.gear_tick(self,dt)
	bank = lerpf(bank, clampf(movement.y, -1, 1) * 0.11, minf(1.0, dt * 9))
	tick_weapons(dt)
	pickup_sound_timer -= dt
	spawn_timer -= dt; drone_timer -= dt; special_delay -= dt; hazard_timer -= dt; repair_cooldown = maxf(0, repair_cooldown - dt)
	tick_hazards(dt,previous_player); tick_gates(dt,previous_player)
	obstacles.refresh(self,dt)
	if not active: return
	if clearing_field():
		pass
	elif run.in_belt:
		if spawn_timer <= 0:
			spawn_belt_wall()
			spawn_timer = BeltCourse.wave_interval(BeltCourse.profile(run, ViewportLayout.flight_rect(get_viewport())), rng)
	elif ExpeditionLog.active(run):
		ExpeditionFlight.spawn(self)
	elif not boss_spawned:
		if hazard_timer <= 0 and (run.stage >= 1 or run.galaxy > 0):
			if run.galaxy % 6 == 1 or mission.get("type") == "pulsar": spawn_pulsar_beam(rng.randf_range(180, area.y - 180))
			else: spawn_hazard()
			hazard_timer = maxf(4.5, 14.0 - run.stage * 0.5 - run.galaxy * 0.1)
		if spawn_timer <= 0:
			spawn_asteroid(); spawn_timer = EncounterRates.asteroids(run)
		if drone_timer <= 0:
			spawn_enemy_wave(); drone_timer = EncounterRates.drones(run)
	elif (run.stage >= 4 or run.galaxy > 0 or Difficulty.rank(run)>0) and drone_timer <= 0 and entities.size() < 8:
		spawn_drone(); drone_timer = 10.0/float(Difficulty.rules(run.difficulty_id).get("drones",1.0))
	for entity in entities.duplicate():
		if entity.dead:
			continue
		var previous_entity: Vector2 = entity.p
		var entity_dt = dt * (0.65 if entity.get("slow", 0) > 0 else 1.0)
		entity.slow = maxf(0, float(entity.get("slow", 0)) - dt)
		entity.hit = maxf(0.0, entity.hit - dt)
		if entity.has("impact_heat"): entity.impact_heat = maxf(0.0, entity.impact_heat - dt)
		if entity.kind == "asteroid":
			entity.p += entity.v * entity_dt; entity.angle += entity.spin * entity_dt
		else:
			entity.age += dt; entity.cooldown -= dt * Difficulty.rules(run.difficulty_id).tempo
			if entity.kind == "boss":
				move_boss(entity, entity_dt);BossArsenal.phase_tick(self,entity,dt)
			else:
				var speed := 85.0 if entity.kind == "carrier" else 180.0 if entity.kind == "interceptor" else ENEMY_CRUISE_SPEED
				entity.p = Vector2(entity.p.x - speed * entity_dt, entity.base_y + sin(entity.age * 1.6 + entity.phase) * (75 if entity.kind == "interceptor" else 45))
				if entity.kind == "scavenger": scavenge(entity, entity_dt)
				if CreatureEcology.is_creature(entity.kind) and not entity.has("species"):
					var swim := sin(float(entity.age) * 3.1 + float(entity.phase))
					entity.p.y += swim * 11.0
					entity.p.x -= maxf(0.0, swim) * 31.0 * entity_dt
				if entity.has("flock"): move_flock(entity)
				if entity.kind == "leech":
					entity.base_y = move_toward(entity.base_y, player.y, 70 * dt)
					entity.p.x -= 45 * dt
			ExpeditionFlight.adjust_enemy(self,entity)
		var body_radius=float(entity.r)
		var is_ship := AlienHull.supports(entity)
		if is_ship:
			var key=Encounters.enemy_key(entity.kind,entity.get("technology","")=="solar")
			body_radius=maxf(body_radius,float(AlienHull.shapes[key].radius)*Encounters.draw_scale(entity))
		if is_ship and not surface_or_cave:
			entity.p = obstacles.steer_ship(previous_entity, entity.p, body_radius, dt)
		else:
			var safe=obstacles.fit(entity.p,body_radius)
			if entity.kind!="asteroid" and entity.has("base_y"):entity.base_y+=safe.y-entity.p.y
			entity.p=safe
		if entity.kind!="asteroid" and entity.cooldown<=0 and entity.p.x>player.x+75 and entity.p.x<area.x:enemy_attack(entity)
		if entity.kind=="asteroid" and ExpeditionFlight.friendly_hit(self,previous_entity,entity.p,22,float(entity.r)):
			entity.dead=true;rock_blast(entity, .7)
		if Hull.collides(run.ship_id, previous_entity-previous_player, entity.p-player, entity.r*(.95 if entity.kind=="asteroid" else .84), bank):
			hurt((38 + entity.r * 0.15 if run.in_belt else 28 if entity.kind == "boss" else 23 if entity.r > 45 else 17) * Campaign.damage_scale(run.galaxy, run.stage))
			if entity.kind != "boss" and not entity.dead:
				entity.dead = true
				if entity.kind == "asteroid":
					rock_blast(entity, .7)
				else:
					explosion(entity.p, entity.r * .7, false, ExplosionDesign.for_entity(entity))
					sound.emit("explosion_small")
		if not active:
			return
	var targets = entities.filter(func(e): return can_target(e, area)) if not shots.is_empty() else []
	for shot in shots.duplicate():
		if shot.get("delay",0) > 0: shot.delay -= dt; continue
		shot.previous = shot.p; shot.previous_travel = shot.travel
		if shot.has("form"): SignatureArsenal.steer(self, shot, dt)
		shot.p += shot.v * dt; shot.travel += shot.v.length() * dt; shot.life -= dt
		if shot.kind == "microwave": shot.width = (18.0 + minf(80 if run.level >= 50 else 65, shot.travel * 0.065)) * (0.6 if run.mod_active() else 1.0)
		var obstacle=obstacles.trace(shot.previous,shot.p,float(shot.width))
		if not obstacle.is_empty():
			shot.p=obstacle.point;shot.travel=shot.previous_travel+shot.previous.distance_to(shot.p)
			if obstacle.t<=0:shot.dead=true;obstacle_impact(shot.p);continue
		var tail = shot.previous
		if shot.kind == "laser":
			tail -= shot.v.normalized() * minf(shot.length, shot.previous_travel)
		var candidates: Array = []
		for entity in targets:
			if entity.dead or shot.hits.has(entity.id):
				continue
			if AlienHull.collides(entity,tail,shot.p,shot.width) if AlienHull.supports(entity) else Geometry2D.get_closest_point_to_segment(entity.p,tail,shot.p).distance_to(entity.p)<entity.r+shot.width:
				candidates.append(entity)
		candidates.sort_custom(func(a, b): return shot.previous.distance_squared_to(a.p) < shot.previous.distance_squared_to(b.p))
		for entity in candidates:
			shot.hits.append(entity.id); hit(entity, shot.damage, shot.kind, tail, shot.p); shot.remaining -= 1
			apply_mod_hit(shot, entity)
			if shot.kind == "microwave" and run.level >= 80 and shot.get("source", "") == "": entity.slow = .85
			if shot.get("source") == "signature": SignatureArsenal.impact(self, shot, entity)
			if shot.kind == "magma":
				for neighbor in entities.duplicate():
					if not neighbor.dead and neighbor.id != entity.id and neighbor.p.distance_to(entity.p) < (95 if run.level >= 50 else 70) and obstacles.trace(entity.p,neighbor.p).is_empty(): hit(neighbor, shot.damage * (.25 if run.level >= 110 else .2), "magma")
			if not active:
				return
			if shot.remaining <= 0:
				shot.dead = true; break
		if not obstacle.is_empty():
			shot.dead=true;obstacle_impact(shot.p)
	for missile in missiles:
		if missile.dead:continue
		missile.life -= dt
		var target: Dictionary = {}
		for entity in entities:
			if entity.id == missile.target and can_target(entity, area):
				target = entity; break
		if target.is_empty():
			target = nearest_target(missile.p)
			if not target.is_empty(): missile.target = target.id
		if not target.is_empty():
			missile.angle = rotate_toward(missile.angle, (target.p - missile.p).angle(), dt * (2.8 + run.missile_level * 0.4))
		missile.trail.push_front(missile.p)
		if missile.trail.size() > 14: missile.trail.pop_back()
		var previous = missile.p
		missile.p += Vector2.from_angle(missile.angle) * (570 + run.missile_level * 35) * dt
		var obstacle=obstacles.trace(previous,missile.p,8)
		if not obstacle.is_empty():missile.p=obstacle.point
		if not target.is_empty() and (AlienHull.collides(target,previous,missile.p,8) if AlienHull.supports(target) else Geometry2D.get_closest_point_to_segment(target.p,previous,missile.p).distance_to(target.p)<target.r+8):
			var ion = run.exploration.active_gear=="ion" and ExpeditionLog.gear_tier(run)>0
			hit(target, run.missile_stats().damage * run.damage_power() * (.80+ExpeditionLog.gear_tier(run)*.005 if ion else 1), "missile", previous, missile.p); missile.dead = true
			if ion:target.slow=.6+ExpeditionLog.gear_tier(run)*.05
			explosion(missile.p, 38, false, "missile");sound.emit("explosion_missile")
		if not obstacle.is_empty() and not missile.dead:
			missile.dead=true;explosion(missile.p,30,false,"missile");sound.emit("explosion_missile")
		if not active:
			return
	for ore in minerals:
		if ore.dead:continue
		if salvage_left<0:ore.age+=dt
		ore.spin += dt*.5
		if salvage_left>=0 and player.distance_to(ore.p)>=run.magnet_radius():ore.v=Vector2(ore.v).move_toward(Vector2.ZERO,dt*300)
		var distance = player.distance_to(ore.p)
		var clear_pull=distance<run.magnet_radius() and obstacles.trace(ore.p,player,2).is_empty()
		if distance < run.magnet_radius() and clear_pull:
			ore.v += (player - ore.p).normalized() * dt * 1450
		var wanted:Vector2=ore.p+ore.v*dt
		var obstruction=obstacles.trace(ore.p,wanted,18)
		if not obstruction.is_empty():
			wanted=obstruction.point
			if not obstruction.normal.is_zero_approx():ore.v=Vector2(ore.v).slide(obstruction.normal)
		var safe=obstacles.fit(wanted,20)
		if not is_equal_approx(safe.y,wanted.y):ore.v.y*= -.15
		ore.p=safe;ore.v.y*=maxf(0.0,1.0-dt*.5)
		if player.distance_to(ore.p)<31 and clear_pull:
			run.collect(ore.type, ore.value); ore.dead = true
			floaters.append({"p": ore.p, "text": "+%d %s" % [ore.value, Catalog.MINERALS[ore.type].symbol], "color": Catalog.MINERALS[ore.type].color, "life": 0.8})
			burst(ore.p, Catalog.MINERALS[ore.type].color, 4, 50)
			if pickup_sound_timer <= 0:
				sound.emit("pickup"); pickup_sound_timer = 0.09
	for shot in enemy_shots.duplicate():
		if shot.dead:continue
		if shot.get("delay",0)>0:shot.delay-=dt;continue
		if shot.has("organic"):
			CreatureEcology.steer(shot, dt)
		elif shot.has("age"):
			BossArsenal.update(self, shot, dt)
		if shot.dead:continue
		var previous: Vector2 = shot.p
		shot.p += shot.v * dt * Difficulty.rules(run.difficulty_id).projectile; shot.life -= dt
		var obstacle=obstacles.trace(previous,shot.p,float(shot.r))
		if not obstacle.is_empty():shot.p=obstacle.point
		if ExpeditionFlight.friendly_hit(self,previous,shot.p,float(shot.get("damage",14))):shot.dead=true
		if mission.get("type") == "escort" and not mission.get("done", false) and Geometry2D.get_closest_point_to_segment(mission.p, previous, shot.p).distance_to(mission.p) < 38:
			mission.hp -= shot.get("damage", 14); shot.dead = true
		if not shot.dead and Hull.collides(run.ship_id, previous-previous_player, shot.p-player, shot.r, bank):
			hurt(shot.get("damage", 14.0)); shot.dead = true
		if not active:
			return
		if not obstacle.is_empty():shot.dead=true;obstacle_impact(shot.p)
	entities = entities.filter(func(e): return not e.dead and e.p.x > -150 and e.p.y > -150 and e.p.y < area.y + 150)
	shots = shots.filter(func(s): return not s.dead and s.life > 0 and s.p.x - s.length < area.x + 50 and s.p.y > -400 and s.p.y < area.y + 400)
	enemy_shots = enemy_shots.filter(func(s): return not s.dead and s.life > 0 and s.p.x > -50 and s.p.x < area.x + 100 and s.p.y > -50 and s.p.y < area.y + 50)
	minerals = minerals.filter(func(m): return not m.dead and m.age < 16 and m.p.x > -70)
	missiles = missiles.filter(func(m): return not m.dead and m.life > 0)
	finish_transition_if_clear()

func obstacle_impact(at:Vector2)->void:
	if obstacle_fx_cooldown>0:return
	obstacle_fx_cooldown=.07
	burst(at,Color("ffc18b"),4,90);sound.emit("hit_rock")

func snapshot() -> Dictionary:
	return {"salvage_left":salvage_left,"motherlode_spawned":motherlode_spawned,"support_timer":support_timer,"lattice_cooldown":lattice_cooldown,"player": player, "velocity": velocity, "hazards": hazards.duplicate(true), "hazard_timer": hazard_timer, "special_delay": special_delay, "repair_cooldown": repair_cooldown, "belt_gap": belt_gap, "bank": bank, "invulnerable": invulnerable, "shield_delay": shield_delay,
		"entities": entities.duplicate(true), "shots": shots.duplicate(true), "enemy_shots": enemy_shots.duplicate(true),
		"minerals": minerals.duplicate(true), "missiles": missiles.duplicate(true), "next_id": next_id,
		"fire_timer": fire_timer, "missile_timer": missile_timer, "side_timer": side_timer, "spawn_timer": spawn_timer, "drone_timer": drone_timer,
		"defeated_boss": defeated_boss.duplicate(true), "cleanup_announced": cleanup_announced, "gate_timer": gate_timer, "gates_spawned": gates_spawned, "status_effects": status_effects.duplicate(true), "signature_hits": signature_hits, "boss_spawned": boss_spawned, "mission": mission.duplicate(true), "player_mines": player_mines.duplicate(true), "rng_state": rng.state, "escape_actor": escape_actor.duplicate(true)}

func restore(state: RunState, data: Dictionary) -> void:
	run = state
	salvage_left=float(data.get("salvage_left",-1.0))
	support_timer=float(data.get("support_timer",0));lattice_cooldown=float(data.get("lattice_cooldown",0))
	defeated_boss = data.get("defeated_boss", {}).duplicate(true); cleanup_announced = bool(data.get("cleanup_announced", false))
	status_effects = valid_list(data.get("status_effects", [])); signature_hits = int(data.get("signature_hits", 0)); gate_timer = float(data.get("gate_timer", FIRST_GATE_DELAY))
	mission = data.get("mission", {}).duplicate(true); player_mines = valid_list(data.get("player_mines", []))
	velocity = data.get("velocity", Vector2.ZERO); hazards = valid_list(data.get("hazards", []))
	var previous_gate: bool = run.route_time >= FIRST_GATE_DELAY or hazards.any(func(h): return h.get("kind") == "gate")
	gates_spawned = int(data.get("gates_spawned", int(previous_gate)))
	hazard_timer = float(data.get("hazard_timer", 12)); special_delay = float(data.get("special_delay", 35)); repair_cooldown = float(data.get("repair_cooldown", 0)); belt_gap = float(data.get("belt_gap", 0.5))
	player = data.get("player", Vector2(285, bounds().y * 0.5))
	bank = data.get("bank", 0.0); invulnerable = data.get("invulnerable", 1.0); shield_delay = data.get("shield_delay", 0.0)
	entities = valid_list(data.get("entities", []))
	for entity in entities:Encounters.normalize_size(entity)
	motherlode_spawned = bool(data.get("motherlode_spawned", entities.any(func(e): return e.get("motherlode",false))))
	shots = valid_list(data.get("shots", []))
	enemy_shots = valid_list(data.get("enemy_shots", [])); minerals = valid_list(data.get("minerals", [])); missiles = valid_list(data.get("missiles", []))
	next_id = data.get("next_id", 1); fire_timer = data.get("fire_timer", 0.0); missile_timer = data.get("missile_timer", 1.0)
	side_timer = data.get("side_timer", 0.5)
	spawn_timer = data.get("spawn_timer", 1.0); drone_timer = data.get("drone_timer", 10.0); boss_spawned = data.get("boss_spawned", false)
	rng.state = data.get("rng_state", 17813)
	escape_actor = data.get("escape_actor", {}).duplicate(true)
	particles.clear(); floaters.clear(); explosions.clear(); cancel_drag(); clear_fire_input(); active = false; shock = -1; flash = 0; shake = 0
	damage_pulse = 0.0
	obstacles.refresh(self);obstacle_fx_cooldown=0

func valid_list(value) -> Array:
	if not value is Array:
		return []
	return value.filter(func(entry): return entry is Dictionary and entry.get("p") is Vector2).slice(0, 450)

func spawn_hazard() -> void:
	if hazards.size() >= 4: return
	var y = rng.randf_range(170, bounds().y - 145)
	hazards.append({"p": Vector2(bounds().x + 80, y), "v": Vector2(-minf(1100, 750 + run.galaxy * 2), 0), "warning": 1.1, "life": 4.0, "r": 18.0})
	notice.emit("HIZLI ENKAZ · KIRMIZI HATTI BOŞALT")
	sound.emit("warning")

func tick_hazards(dt: float, prior_player: Vector2 = Vector2.INF) -> void:
	for hazard in hazards:
		if hazard.get("kind") == "gate": continue
		if hazard.warning > 0: hazard.warning -= dt; continue
		var previous = hazard.p
		hazard.p += hazard.v * dt; hazard.life -= dt
		var collision: bool
		if hazard.get("kind")=="pulsar":
			var span=Hull.vertical_span(run.ship_id,bank)
			collision=player.y+span.y>hazard.p.y-hazard.r and player.y+span.x<hazard.p.y+hazard.r
		else:
			collision=Hull.collides(run.ship_id,previous-(player if prior_player==Vector2.INF else prior_player),hazard.p-player,hazard.r,bank)
		if collision:
			hurt(28 * Campaign.damage_scale(run.galaxy, run.stage))
			if hazard.get("kind") != "pulsar": hazard.life = 0
	hazards = hazards.filter(func(h): return h.life>0 and (h.get("kind")=="gate" or h.p.x>-150))

func spawn_pulsar_beam(y: float) -> void:
	if hazards.size() >= 4: return
	hazards.append({"kind": "pulsar", "p": Vector2(bounds().x, y), "v": Vector2.ZERO, "warning": 1.25, "life": 0.48, "r": 22.0})
	notice.emit("IŞINIM DARBESİ · İŞARETLİ ŞERİTTEN ÇIK"); sound.emit("warning")

func spawn_belt_wall() -> void:
	var rect = ViewportLayout.flight_rect(get_viewport())
	var course = BeltCourse.profile(run, rect)
	var height = maxf(1, rect.size.y)
	var margin = minf(.48, (course.gap * .5 + 19) / height)
	var direction = 1 if rng.randf() >= .5 else -1
	var change = direction * rng.randf_range(.65, 1.0) * course.shift / height
	if belt_gap + change < margin or belt_gap + change > 1 - margin: change = -change
	belt_gap = clampf(belt_gap + change, margin, 1 - margin)
	var center = lerpf(rect.position.y, rect.end.y, belt_gap)
	# Stagger the boulders across several approach distances, with a narrow
	# speed range so one wave cannot unexpectedly overtake the previous one.
	var speed = -rng.randf_range(course.speed_min, course.speed_max)
	var count: int = course.count
	var first_side = 1 if rng.randf() >= .5 else -1
	for i in count:
		if entities.size() >= 42: break
		var radius = rng.randf_range(20, 68)
		var side = first_side if i % 2 == 0 else -first_side
		var y = BeltCourse.safe_y(rect, center, course.gap, radius, side, rng)
		var spread = clampf((i + rng.randf_range(-.3, 1.3)) / (count - 1), 0, 1)
		var lead = 68 + course.scatter * spread
		spawn_asteroid(bounds().x + lead, {"r":radius, "y":y, "vy":0, "split":true})
		entities[-1].v.x = speed
		entities[-1].spin = rng.randf_range(-1.2, 1.2)

func move_boss(entity: Dictionary, dt: float) -> void:
	var area = bounds(); var age: float = entity.age; var type = int(entity.get("archetype", 0))
	var target = Vector2(area.x - 250, area.y * 0.5)
	match type:
		0: target += Vector2(sin(age * 0.27) * 45, sin(age * 0.65) * 100)
		1: target += Vector2(-maxf(0, sin(age * 0.85)) * 310, sin(age * 1.2) * 145)
		2: target += Vector2(sin(age * 0.8) * 100, sin(age * 1.7) * 160)
		3: target += Vector2(-absf(sin(age * 0.45)) * 180, cos(age * 0.5) * 180)
		4: target += Vector2(sin(age * 0.6) * 100, sin(age * 0.6) * cos(age * 0.6) * 310)
		5: target+=Vector2(-90+cos(age*.45)*85,sin(age*.8)*155)
		6: target+=Vector2(-absf(sin(age*.32))*210,sin(age*.43)*180)
		7: target+=Vector2(sin(age*1.3)*65,sin(age*.9)*190)
		8: target+=Vector2(-110+sin(age*.36)*95,cos(age*.7)*145)
		9: target+=Vector2(-maxf(0,cos(age*.55))*180,sin(age*.55)*170)
	entity.p = entity.p.move_toward(target, (150 + (type % 5) * 40 + run.stage * 3) * dt)

func scavenge(entity: Dictionary, dt: float) -> void:
	var nearest: Dictionary = {}; var distance = 340.0
	for ore in minerals:
		if not ore.dead and entity.p.distance_to(ore.p) < distance: nearest = ore; distance = entity.p.distance_to(ore.p)
	if nearest.is_empty(): return
	entity.p = entity.p.move_toward(nearest.p, 170 * dt); entity.base_y = entity.p.y
	if distance < 24:
		nearest.dead = true; entity.stolen[nearest.type] = entity.stolen.get(nearest.type, 0) + nearest.value
		burst(entity.p, Color("ffcc87"), 5); notice.emit("KARTEL MADEN TOPLUYOR · GEMİYİ VURARAK GERİ AL")

func setup_mission() -> void:
	if ExpeditionLog.active(run):ExpeditionFlight.setup(self);return
	if run.in_belt or run.route != 1: return
	var type = Scenario.mission(run.galaxy, run.stage)
	mission = {"type": type, "p": Vector2(bounds().x * 0.64, bounds().y * 0.5), "age": 0.0, "hp": 180.0, "progress": 0.0, "done": false, "failed": false}

func tick_mission(dt: float) -> void:
	if ExpeditionLog.active(run):ExpeditionFlight.tick(self,dt);return
	if mission.is_empty() or mission.done or mission.failed: return
	mission.age += dt
	match mission.type:
		"rescue":
			mission.p.x -= dt * 30
			if player.distance_to(mission.p) < 68: complete_mission()
		"relay":
			var in_range: bool = player.distance_to(mission.p) < RELAY_RADIUS
			mission.progress = clampf(mission.progress + (dt if in_range else -dt * 0.2), 0, RELAY_LINK_SECONDS)
			if mission.progress >= RELAY_LINK_SECONDS: complete_mission()
		"escort":
			mission.p.y = bounds().y * 0.5 + sin(mission.age * 0.3) * 70
			for e in entities:
				if not e.dead and e.kind == "asteroid" and e.p.distance_to(mission.p) < e.r + 28: mission.hp -= dt * 30
			if mission.hp <= 0: mission.failed = true; notice.emit("ATLAS KONVOYU KAYBEDİLDİ · SEFERE DEVAM")
			elif run.route_time >= run.route_spec().duration - 2: complete_mission()

func complete_mission() -> void:
	var reward_before=MissionAftermath.capture(run)
	if mission.is_empty() or mission.done: return
	mission.done = true
	var key = Scenario.mission_key(run)
	if not run.mission_records.has(key):
		run.mission_records[key] = true; run.collect("ferrite", 12 * run.mineral_yield()); run.collect("crystal", 8 * run.mineral_yield())
		if mission.type=="rescue":run.award_credit()
		run.record_story_task(mission.type)
	mission_receipt.emit(MissionAftermath.quick(run, mission.type, reward_before))
	sound.emit("upgrade")

func mission_label() -> String:
	if ExpeditionLog.active(run):
		return MissionBriefing.status(self)
	if mission.is_empty(): return ""
	var suffix = " / TAMAMLANDI" if mission.done else " / KAYBEDİLDİ" if mission.failed else ""
	if mission.type == "rescue": suffix += " · KAPSÜLE YAKLAŞ / +1 KREDİ"
	if mission.type == "relay": suffix += " · YAKININDA KAL %.1f / 4 sn" % mission.progress
	if mission.type == "escort": suffix += " · KONVOY %d%%" % maxi(0, int(mission.hp / 180.0 * 100))
	return Scenario.TITLES[mission.type] + suffix

func apply_mod_hit(shot: Dictionary, entity: Dictionary) -> void:
	if shot.get("source","")=="support":return
	if not run.mod_active() or shot.get("source", "") != "": return
	var candidates = entities.filter(func(e): return not e.dead and e.id != entity.id and not shot.hits.has(e.id) and e.p.distance_to(entity.p) < (260 if run.level >= 50 else 180) and obstacles.trace(entity.p,e.p).is_empty())
	if shot.kind == "pulse" and not candidates.is_empty() and shots.size() < 200:
		var ricochet = shot.duplicate(true); ricochet.p = entity.p; ricochet.previous = entity.p
		ricochet.v = (candidates[0].p - entity.p).normalized() * 1150; ricochet.damage *= (0.55 if run.level >= 80 else 0.45); ricochet.remaining = 1; ricochet.source = "ricochet"
		ricochet.travel = 0; ricochet.previous_travel = 0; ricochet.life = 0.4; ricochet.dead = false; shots.append(ricochet)
		if run.level >= 110 and candidates.size() > 1 and shots.size() < 200:
			var extra = ricochet.duplicate(true); extra.v = (candidates[1].p - entity.p).normalized()*1150; shots.append(extra)
	elif shot.kind == "plasma" and not candidates.is_empty():
		for target in candidates.slice(0, 3 if run.level >= 110 else 2 if run.level >= 80 else 1):
			hit(target, shot.damage * (0.3 if run.weapon_id == "hybrid" else 0.35), "plasma")
			for i in 7: burst(entity.p.lerp(target.p, float(i) / 6), Color("c99aff"), 1, 15)
	elif shot.kind == "magma" and player_mines.size() < (8 if run.level >= 80 else 6):
		player_mines.append({"p": entity.p, "life": 5.0 if run.level >= 80 else 4.0, "arm": 0.35, "damage": shot.damage * 0.4})

func tick_player_mines(dt: float) -> void:
	for mine in player_mines:
		mine.life -= dt; mine.arm -= dt
		if mine.arm > 0: continue
		for e in entities.duplicate():
			if can_target(e, bounds()) and e.p.distance_to(mine.p) < 64 and obstacles.trace(mine.p,e.p).is_empty():
				hit(e, mine.damage, "magma"); mine.life = 0; explosion(mine.p, 40); break
	player_mines = player_mines.filter(func(m): return m.life > 0)

func tick_status(dt: float) -> void:
	for effect in status_effects:
		effect.time -= dt
		if effect.time <= 0:
			for e in entities.duplicate():
				if e.id == effect.target and not e.dead: hit(e, effect.damage, "plasma"); burst(e.p, effect.color, 4); break
	status_effects = status_effects.filter(func(e): return e.time > 0)

func spawn_enemy_wave() -> void:
	for extra in int(Difficulty.rules(run.difficulty_id).get("extra",0)):
		spawn_drone("interceptor" if extra%2==0 else "bulwark")
	if CosmicRegions.dyson(run.galaxy):
		for kind in CosmicRegions.wave(run):spawn_drone(kind)
		return
	var region = Scenario.region(run.galaxy)
	if region == "swarm" and entities.size() < 25:
		var flock := next_id
		var population := CreatureEcology.population(run.galaxy)
		for i in 4:
			spawn_drone(population[i % population.size()])
			var e: Dictionary = entities[-1]
			e.flock = flock
			e.formation = i
			e.p = Vector2(bounds().x + 80 + i * 35, bounds().y * .5 + (i - 1) * 55)
			e.base_y = e.p.y
	elif region == "cartel":
		spawn_drone("scavenger")
		if entities.size() < 30: spawn_drone("interceptor")
	else: spawn_drone()

func move_flock(entity: Dictionary) -> void:
	if entity.formation == 0 or entity.get("flock_broken",false): return
	for leader in entities:
		if not leader.dead and leader.get("flock", -1) == entity.flock and leader.get("formation", -1) == 0:
			entity.p = entity.p.lerp(leader.p + Vector2(entity.formation * 40, (entity.formation - 2) * 48), .18)
			entity.base_y = entity.p.y; return

func tick_gates(dt: float, prior_player: Vector2 = Vector2.INF) -> void:
	if run.in_belt or ExpeditionLog.active(run): return
	if not boss_spawned and not clearing_field() and Scenario.region(run.galaxy) == "wreck" and (run.galaxy > 0 or run.stage >= 2):
		gate_timer -= dt
		if gate_timer <= 0 and hazards.filter(func(h): return h.get("kind") == "gate").size() < 2:
			var area := bounds()
			var margin := Passage.spawn_margin(area)
			var entry := Vector2(area.x + margin, area.y * rng.randf_range(.38,.62))
			hazards.append({
				"kind": "gate", "rock_profile": 2, "rock_seed": Campaign.encounter_seed(run.galaxy, run.stage, int(run.time)),
				"p": entry, "v": Vector2(-GATE_SPEED, 0), "warning": 1.5,
				"life": (area.x + margin * 2 + 180) / GATE_SPEED + 3.0, "r": 30.0, "age": 0.0, "gap": 210.0,
			})
			gates_spawned += 1
			gate_timer = GATE_INTERVAL; notice.emit("DEV ASTEROİDLER · ARADAN GEÇ")
			if gates_spawned > 1:
				# Queue the escort with the passage so it arrives even if the route closes first.
				# A slower drone needs a larger lead when the rocks start farther out.
				var lead := 100.0 + margin * (1.0 - ENEMY_CRUISE_SPEED / GATE_SPEED)
				spawn_drone("drone", entry + Vector2(-lead, 34))
				spawn_asteroid(entry.x - 310, {"r":28.0, "y":entry.y - 34, "vx":-GATE_SPEED, "vy":0.0, "split":true})
			elif run.stage >= 4: spawn_drone("interceptor")
	for gate in hazards:
		if gate.get("kind") != "gate": continue
		var previous = gate.p.x
		gate.age += dt; gate.warning = maxf(0, gate.warning - dt); gate.life -= dt; gate.p += gate.v * dt; gate.gap = 210 + sin(gate.age * 1.2) * 40
		var collision = Passage.collision(gate,bounds(),(player if prior_player==Vector2.INF else prior_player)+Vector2(gate.p.x-previous,0),player,18.0,run.ship_id,bank) if int(gate.get("rock_profile",0))>=1 else absf(player.y-gate.p.y)>gate.gap*.5-18 and player.x>gate.p.x-35 and player.x<previous+35
		if collision:
			hurt(32 * Campaign.damage_scale(run.galaxy, run.stage))
	hazards = hazards.filter(func(h): return h.life>0 and not Passage.fully_left(h,bounds()) if h.get("kind")=="gate" else h.life>0 and h.p.x>-150)

# A route deadline closes the incoming wave; surviving threats must leave or be defeated.
# Threat cleanup is followed by a bounded, optional collection window.
func clearing_field() -> bool:
	return run != null and (not defeated_boss.is_empty() or (not boss_spawned and (run.route_time >= run.route_spec().duration or ExpeditionChallenge.complete(self))))

func field_clear() -> bool:
	return not entities.any(func(e): return not e.dead) and not enemy_shots.any(func(s): return not s.dead and s.life > 0) and not hazards.any(func(h): return h.life > 0)

func weapons_can_fire() -> bool:
	if run==null or run.in_belt:return false
	if salvage_left>=0 or not escape_actor.is_empty():return false
	if not defeated_boss.is_empty():return entities.any(func(e):return not e.dead)
	return not (boss_spawned and run.stage_resolved)

func tick_weapons(dt: float) -> void:
	var guns_wanted := auto_fire or fire_held or fire_requested
	var missiles_wanted := auto_fire or missile_held or missile_requested
	fire_requested = false
	missile_requested = false
	fire_timer -= dt
	missile_timer = maxf(0, missile_timer - dt)
	side_timer = maxf(0, side_timer - dt)
	if fire_timer <= 0:
		if guns_wanted:
			fire_weapon()
			fire_timer = maxf(0, fire_timer + run.weapon_stats().interval)
		else:
			fire_timer = 0
	if missiles_wanted and run.missile_level > 0 and missile_timer <= 0:
		fire_missiles()
	if guns_wanted and run.side_level > 0 and side_timer <= 0:
		fire_side_weapons()
		side_timer = run.side_weapon().intervals[run.side_level - 1]

func calm_ordnance() -> void:
	shots.clear();missiles.clear();player_mines.clear();status_effects.clear()

func announce_cleanup() -> void:
	if not clearing_field() or cleanup_announced or field_clear(): return
	cleanup_announced = true
	notice.emit("SON ASTEROİDLERDEN KAÇIN · YENİ GELİŞ DURDU" if run.in_belt else "SON DALGA · YENİ GELİŞ DURDU / EKRANI TEMİZLE")

func visible_salvage()->Array:
	var screen=Rect2(Vector2.ZERO,bounds())
	return minerals.filter(func(m):return not m.dead and m.age<16 and screen.has_point(m.p))

func finish_salvage()->void:
	if salvage_left<=0:return
	salvage_left=0;finish_transition_if_clear()

func finish_transition_if_clear() -> void:
	if not active or not clearing_field() or not field_clear(): return
	if BossCollapse.active(self): return
	var remaining=visible_salvage()
	if salvage_left<0 and not remaining.is_empty() and not run.in_belt:
		var distance=0.0
		for ore in remaining:distance=maxf(distance,player.distance_to(ore.p));ore.v*=.15
		salvage_left=clampf(distance/maxf(160,run.maneuver_speed())+2,4,10)
		calm_ordnance();notice.emit("ALAN GÜVENDE · MADENLERİ TOPLA");return
	if salvage_left>0 and not remaining.is_empty():return
	if not defeated_boss.is_empty():
		var actor = defeated_boss.duplicate(true); defeated_boss.clear()
		if run.stage < Campaign.STAGES - 1:
			escape_actor = actor; escape_actor.retreating=true; escape_actor.dead = false; escape_actor.age = 0.0
		active = false; cancel_drag(); victory.emit()
	elif run.route == Campaign.LEGS - 1 and not run.in_belt and not ExpeditionLog.active(run):
		salvage_left=-1;spawn_boss()
	else:
		active = false; cancel_drag(); route_finished.emit()

func rock_blast(entity: Dictionary, scale_factor: float) -> void:
	var material = ExplosionDesign.for_entity(entity)
	var radius: float = entity.r
	sound.emit("rock_large" if radius >= 68 else "rock_medium" if radius >= 42 else "rock_small")
	explosion(entity.p, radius * scale_factor, false, material)
	rock_debris(entity.p, radius, material)

func rock_debris(at: Vector2, radius: float, material: String) -> void:
	var tint=Color("83c9e8") if material=="ice" else Color("b89871") if material=="metal" else Color("ad93c7") if material=="crystal" else Color("8f8274")
	for i in clampi(int(radius/4),8,18):
		if particles.size()>=450:break
		var life=fx.randf_range(.22,.65)
		particles.append({"p":at+Vector2.from_angle(fx.randf()*TAU)*radius*.15,"v":Vector2.from_angle(fx.randf()*TAU)*fx.randf_range(80,270),"life":life,"total":life,
			"rock_chip":true,"angle":fx.randf()*TAU,"spin":fx.randf_range(-9,9),"size":fx.randf_range(.7,2.3),"color":tint})
	for i in 4:
		if particles.size()>=450:break
		var life=fx.randf_range(.25,.60)
		particles.append({"p":at+Vector2.from_angle(fx.randf()*TAU)*radius*.18,"v":Vector2(fx.randf_range(-40,40),fx.randf_range(-55,5)),"life":life,"total":life,"rock_dust":true,"size":fx.randf_range(4,9),"color":tint})
