class_name SpacePainter
extends Node2D

var world: FlightWorld
var mode: String = "menu"
var selected_ship: String = "kestrel"
var clock: float = 0.0
var parallax_enabled: bool = true
var shake_enabled := true
var depth = ParallaxField.new()
var stars: Array = []
var light: GradientTexture2D
var shade: GradientTexture2D
var damage_gradient: GradientTexture2D
var menu_plume: Texture2D
var fireball = preload("res://assets/fx/fireball-v1.png")
var player_thrust := 0.34
const Passage = preload("res://scripts/rock_passage.gd")
const Encounters = preload("res://scripts/encounter_visuals.gd")
const Fittings = preload("res://scripts/ship_fittings.gd")
const Atlas = preload("res://scripts/atlas_ui.gd")
const ENEMY_VISUAL_SCALE := 1.16
const ROCK_IMPACT_SCALE := 1.55
const FLYBY_DUST_COUNT := 25
const FLYBY_DUST := Color("bec9d4")
const ROCK_ATLAS = preload("res://assets/asteroids/rock-atlas-v2.png")
# Frame each complete silhouette, including the two that cross the atlas grid.
const ROCK_REGIONS = [
	Rect2(20, 29, 365, 370), Rect2(445, 44, 361, 342), Rect2(852, 61, 388, 308),
	Rect2(22, 447, 369, 343), Rect2(444, 445, 363, 356), Rect2(849, 437, 389, 360),
	Rect2(3, 894, 415, 291), Rect2(464, 814, 281, 428), Rect2(784, 824, 460, 413),
]
const ROCK_CELLS = {"carbon": [0,1,2], "metal": [3,4,5], "ice": [6,7], "shard": [7,6],
	"top": [0], "diamond": [4], "peanut": [2], "bilobe": [2], "cratered": [1], "ridge": [5]}
const DISTANT_PLANET = preload("res://assets/backgrounds/parallax/ring-world-v1.png")
const ORBITAL_STATION = preload("res://assets/backgrounds/parallax/orbital-ruin-v1.png")
var backgrounds = [preload("res://assets/backgrounds/wreck-v1.png"), preload("res://assets/backgrounds/pulsar-v1.png"), preload("res://assets/backgrounds/supernova-v1.png"), preload("res://assets/backgrounds/nebula-v1.png")]


var font: Font

func _ready() -> void:
	font = ThemeDB.fallback_font
	var rng = RandomNumberGenerator.new()
	rng.seed = 17813
	for i in 230:
		stars.append(Vector4(rng.randf(), rng.randf(), rng.randf_range(0.3, 1.6), rng.randf_range(0.15, 0.65)))
	var gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0, 0.35, 1])
	gradient.colors = PackedColorArray([Color(1, 1, 1, 0.65), Color(1, 1, 1, 0.19), Color(1, 1, 1, 0)])
	light = GradientTexture2D.new()
	light.gradient = gradient; light.width = 128; light.height = 128
	light.fill = GradientTexture2D.FILL_RADIAL; light.fill_from = Vector2(0.5, 0.5); light.fill_to = Vector2(1, 0.5)
	var dark = Gradient.new()
	dark.colors = PackedColorArray([Color("060d16"), Color(0.02, 0.04, 0.07, 0)])
	shade = GradientTexture2D.new(); shade.gradient = dark
	shade.width = 128; shade.height = 8
	var edge = Gradient.new()
	edge.offsets = PackedFloat32Array([0.0, 0.25, 0.60, 1.0])
	edge.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.58), Color(1, 1, 1, 0.18), Color(1, 1, 1, 0)])
	damage_gradient = GradientTexture2D.new()
	damage_gradient.gradient = edge
	damage_gradient.width = 4; damage_gradient.height = 64
	damage_gradient.fill_from = Vector2.ZERO; damage_gradient.fill_to = Vector2.DOWN
	menu_plume = make_menu_plume()

func _process(dt: float) -> void:
	if mode != "paused": clock += dt
	depth.enabled = parallax_enabled
	if mode != "paused":
		var size = get_viewport_rect().size
		var moving = world != null and world.run != null and mode == "flight"
		var target = exhaust_strength(world.velocity.x / maxf(1, world.run.maneuver_speed())) if moving else 0.34
		player_thrust = lerpf(player_thrust, target, 1.0 - exp(-dt * 9.0))
		depth.follow(world.player if world != null and world.run != null and mode in ["flight", "boss_exit"] else size * 0.5, size, dt)
	position = Vector2.ZERO
	if shake_enabled and world != null and mode in ["flight", "boss_exit", "defeat", "game_over"]:
		position = Vector2(sin(clock * 57), cos(clock * 71) * .65) * minf(world.shake * .62, 3.5)
	queue_redraw()

func flight_label(at:Vector2,text:String,base_size:int,color:Color)->void:
	var size=ViewportLayout.flight_label_size(base_size)
	var safe=ViewportLayout.safe_rect(get_viewport()).grow(-12)
	var width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	at.x=clampf(at.x,safe.position.x,maxf(safe.position.x,safe.end.x-width))
	at.y=clampf(at.y,safe.position.y+size,safe.end.y-5)
	draw_string_outline(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4 if ViewportLayout.phone_mode() else 2,Color("06111de6"))
	draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func glow(at: Vector2, radius: float, color: Color, opacity: float = 1.0) -> void:
	draw_texture_rect(light, Rect2(at - Vector2.ONE * radius, Vector2.ONE * radius * 2), false, Color(color, color.a * opacity))

func draw_depth_clouds(size: Vector2, travel: float, tint: Color, galaxy: int, rate: float) -> void:
	var gas = tint.lerp(Color("8d94cf"), 0.48)
	draw_set_transform(depth.offset(1))
	for band in 3:
		var points = PackedVector2Array()
		for i in 35:
			var x = -0.14 + i * 1.28 / 34.0
			var y = 0.20 + band * 0.29 + sin(x * 5.6 + galaxy * 0.71 + band * 1.9 + travel * 0.007) * 0.07
			points.append(Vector2(x * size.x, y * size.y))
		draw_polyline(points, Color(gas, 0.025), 18, true)
		draw_polyline(points, Color(gas, 0.07), 2, true)
	draw_set_transform(Vector2.ZERO)
	if mode in ["flight", "boss_exit", "paused"]: draw_travel_motes(size, travel)
	for i in depth.dust.size():
		var dust: Vector4 = depth.dust[i]
		var at = depth.position_at(Vector2(dust.x, dust.y), 2, size, travel, rate * 1.15)
		draw_line(at, at + Vector2(7 * dust.z, 0), Color("9cc7d2", dust.w), dust.z, true)

func draw_travel_motes(size: Vector2, elapsed: float) -> void:
	if not parallax_enabled: return
	for i in 18:
		var at = depth.travel_mote_position(i, size, elapsed)
		var length = 8.0 + posmod(i * 7, 13)
		var alpha = .16 + (i % 4) * .045
		draw_line(at, at+Vector2(length,0), Color("a5b7c4", alpha), 1.0 + (i % 3) * .35, true)

func draw_flybys(size: Vector2, travel: float, galaxy: int, in_belt: bool) -> void:
	var rate := 1.18 if in_belt else 1.0
	var tails := PackedVector2Array()
	var cores := PackedVector2Array()
	var tail_colors := PackedColorArray()
	var core_colors := PackedColorArray()
	for i in FLYBY_DUST_COUNT:
		var side := -1.0 if i % 2 == 0 else 1.0
		var seed := i + galaxy * FLYBY_DUST_COUNT
		var lane := .13 + float(posmod(seed * 13, 47)) * .0045
		var anchor := Vector2(fposmod(seed * .618033989, 1.0), .5 + side * lane)
		var speed := size.y * (.49 + float(posmod(seed * 7, 19)) * .020) * rate
		var at := depth.flyby_position(anchor, size, travel, speed)
		var is_edge := lane > .24
		var length := 13.0 + float(posmod(seed * 23, 25)) + (6.0 if is_edge else 0.0)
		var tail := at + Vector2(length, -side * 1.6)
		var core := at.lerp(tail, .27)
		tails.append(core)
		tails.append(tail)
		cores.append(at)
		cores.append(core)
		tail_colors.append(Color(FLYBY_DUST, .23 if is_edge else .11))
		core_colors.append(Color(FLYBY_DUST, .53 if is_edge else .24))
	draw_multiline_colors(tails, tail_colors, 1.7, true)
	draw_multiline_colors(cores, core_colors, 2.6, true)

	# Infrequent silhouettes stay near the edges and behind all playable objects.
	for i in 3:
		var side := -1.0 if i % 2 == 0 else 1.0
		var anchor := Vector2(fposmod(.27 + i * .31 + galaxy * .087, 1.0), .5 + side * .37)
		var speed := size.y * (.56 + i * .025) * rate
		var at := depth.flyby_position(anchor, size, travel, speed)
		if at.x < -34.0 or at.x > size.x + 34.0:
			continue
		var width := clampf(size.y * (.022 + i * .004), 12.0, 43.0)
		draw_set_transform(at, sin(travel * .65 + i) * .65)
		var rect := Rect2(-width * .5, -width * .35, width, width * .7)
		var cell: Rect2 = ROCK_REGIONS[(i * 3 + galaxy) % ROCK_REGIONS.size()]
		draw_texture_rect_region(ROCK_ATLAS, rect, cell, Color(.50, .56, .62, .32))
	draw_set_transform(Vector2.ZERO)

func draw_orbital_layers(size: Vector2, course: Dictionary, elapsed: float) -> void:
	# The planet is distant and large. The small station is closer and moves faster.
	var planet_width = size.y * (.72 + course.progress * .13)
	var station_width = planet_width * .40
	var planet_size = Vector2(planet_width, planet_width * .667)
	var station_size = Vector2(station_width, station_width * .667)
	var planet_at = size * Vector2(.75 - course.progress * .16, .34) + depth.offset(0)
	var station_at = depth.object_position(Vector2(.91, .64), 1, size, elapsed, .0017, station_width * .6)
	draw_texture_rect(DISTANT_PLANET, Rect2(planet_at - planet_size * .5, planet_size), false, Color(.60, .70, .79, .93))
	draw_texture_rect(ORBITAL_STATION, Rect2(station_at - station_size * .5, station_size), false, Color(.75, .78, .82, .85))

func draw_edge_debris(size: Vector2, elapsed: float, galaxy: int) -> void:
	for i in 8:
		var radius = size.y * (.017 + .006 * (i % 3))
		var at = depth.object_position(Vector2(fposmod(.23 + .27 * i + galaxy * .097, 1.0), .11 if i % 2 == 0 else .91),
			2, size, elapsed, .0038, radius * 1.8)
		draw_set_transform(at, sin(elapsed * .07 + i * 1.6) * .32)
		draw_texture_rect_region(ROCK_ATLAS, Rect2(-Vector2.ONE * radius, Vector2.ONE * radius * 2), ROCK_REGIONS[i % ROCK_REGIONS.size()], Color(.38, .43, .48, .53))
	draw_set_transform(Vector2.ZERO)

func current_course() -> Dictionary:
	if world == null or world.run == null or mode == "menu": return SceneryCourse.sample(0, 0, 0, 0)
	var state = world.run
	var course = SceneryCourse.sample(state.galaxy, state.stage, state.route, state.route_time / maxf(1, state.route_spec().duration))
	if ExpeditionLog.active(state):
		var type: String = state.exploration.activity.type
		if type == "rescue":
			course.image = 0
			course.landmark = "wreck"
		elif type == "probe":
			course.image = 3
			course.landmark = "baked"
	return course

func poly(points: Array, color: Color, outline: Color = Color.TRANSPARENT, width: float = 1.0) -> void:
	var p = PackedVector2Array(points)
	draw_colored_polygon(p, color)
	if outline.a > 0:
		p.append(p[0]); draw_polyline(p, outline, width, true)

func _draw() -> void:
	if light == null:
		return
	var size = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ONE * -8, size + Vector2.ONE * 16), Color("060d16"))
	var local_scene=world!=null and world.run!=null and mode!="menu" and mode!="story" and ExpeditionLog.active(world.run) and world.run.exploration.activity.type in ["surface","cave"]
	var cave_scene: bool = local_scene and world.run.exploration.activity.type == "cave"
	if local_scene:ExpeditionArt.background(self)
	else:draw_space(size)
	if mode=="menu":return
	if world == null or world.run == null:
		return
	if mode == "story": return
	draw_set_transform(Vector2.ZERO)
	for entity in world.entities:
		if entity.dead or not entity.has("flock") or entity.get("flock_broken",false): continue
		for neighbor in world.entities:
			if not neighbor.dead and neighbor.id > entity.id and neighbor.get("flock", -1) == entity.flock and neighbor.p.distance_to(entity.p) < 120: draw_line(entity.p,neighbor.p,Color("c9a1ff55"),2,true)
	for entity in world.entities:
		if entity.dead: continue
		if entity.kind == "asteroid": asteroid(entity)
		elif entity.kind == "boss": boss(entity)
		elif CreatureEcology.is_creature(entity.kind): creature(entity)
		else: drone(entity)
	if not world.defeated_boss.is_empty() and (world.defeated_boss.get("retreating",false) or world.defeated_boss.get("breaking",false)):boss(world.defeated_boss)
	if not world.escape_actor.is_empty():
		boss(world.escape_actor)
		glow(world.escape_actor.p + Vector2(-110, 0), 100, Color("ffb56f"), 0.8)
	for blast in world.explosions:
		draw_explosion(blast)
	if world.run.magnet_level > 0 and not world.minerals.is_empty():
		for i in 8:
			var angle = clock * 0.12 + i * TAU / 8
			draw_arc(world.player, world.run.magnet_radius(), angle, angle + 0.30, 10, Color("79d8c916"), 1, true)
	var lamp := ExpeditionArt.cave_lamp(world.player, world.bank).inverse() if cave_scene else Transform2D.IDENTITY
	draw_mineral_tractor(cave_scene, lamp)
	for ore in world.minerals:
		if not ore.dead:
			var exposure := ExpeditionArt.cave_ore_light(lamp * Vector2(ore.p)) if cave_scene else 1.0
			mineral(ore, exposure)
	for missile in world.missiles:
		if missile.trail.size() > 1:
			draw_polyline(PackedVector2Array(missile.trail), Color("8bd9dca0"), 3.2, true)
			draw_polyline(PackedVector2Array(missile.trail), Color("e0fcffb0"), 1.1, true)
		draw_set_transform(missile.p, missile.angle)
		glow(Vector2(-8, 0), 25, Color("7ef4cc"), 0.59)
		poly([Vector2(12, 0), Vector2(-8, -4), Vector2(-5, 0), Vector2(-8, 4)], Color("e0eee3"))
		draw_set_transform(Vector2.ZERO)
	draw_mission()
	for mine in world.player_mines:
		glow(mine.p, 27, Color("ff9b55"), 0.5)
		draw_arc(mine.p, 10 + sin(clock * 8) * 2, 0, TAU, 16, Color("ffd486"), 2, true)
		draw_circle(mine.p, 4, Color("fff1ce"))
	for hazard in world.hazards:
		if hazard.get("kind") == "gate":
			draw_rock_passage(hazard, size)
			continue
		var pulsar = hazard.get("kind") == "pulsar"
		var color = Color("a4cbff") if pulsar else Color("ff967d")
		if hazard.warning > 0:
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color(color, 0.25 + sin(clock * 20) * 0.12), 2, true)
			flight_label(Vector2(size.x*.52,hazard.p.y-12),Loc.t("PULSAR ATIMI · HATTAN ÇIK" if pulsar else "HIZLI ENKAZ → KAÇIN"),14,color)
		elif pulsar:
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color(color, 0.18), hazard.r * 4, true)
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color(color, 0.8), hazard.r * 2, true)
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color("f0f7ff"), 6, true)
		else:
			var variant = posmod(hash(Vector2i(roundi(hazard.p.y), roundi(hazard.v.x))), 3)
			draw_line(hazard.p + Vector2(85, 0), hazard.p, Color("c7b29b33"), 6, true)
			draw_set_transform(hazard.p, float(hazard.get("age", 4.0-hazard.life)) * (.9 + variant * .35))
			draw_texture_rect(Encounters.debris(variant), Rect2(-35, -29, 70, 58), false)
			draw_set_transform(Vector2.ZERO)
	for shot in world.shots:
		if shot.get("delay",0) > 0: continue
		if shot.get("source") == "signature": draw_signature_mark(shot)
		var length = minf(shot.length, shot.travel)
		var tail = shot.p - shot.v.normalized() * length
		var color = shot.get("color", Color("b5f5ff") if shot.kind == "laser" else Color("8df8d4"))
		if shot.kind == "microwave":
			for ripple in 3:
				var center: Vector2 = shot.p - shot.v.normalized() * ripple * 16
				draw_arc(center, shot.width, -0.9, 0.9, 16, Color("f5d36c2c"), 5, true)
				draw_arc(center, shot.width, -0.9, 0.9, 16, Color("f5d36cbb"), 2, true)
			continue
		if shot.kind == "magma":
			glow(shot.p, shot.width * 3.3, Color("ff803d"), 0.92)
			draw_circle(shot.p, shot.width, Color("fb6a3d")); draw_circle(shot.p + Vector2(2, -2), shot.width * 0.55, Color("ffe9a3"))
			draw_line(tail, shot.p, Color("ff7c3d66"), shot.width * 0.7, true)
			continue
		if shot.kind == "plasma":
			glow(shot.p, shot.width * 3.8, color if shot.get("source") == "signature" else Color("bd9aff"), 0.90)
			draw_line(tail, shot.p, Color(color,.55) if shot.get("source") == "signature" else Color("9b6aff88"), shot.width * 1.6, true)
			draw_circle(shot.p, shot.width * 0.7, Color("f2d9ff"))
			continue
		if shot.kind == "laser":
			draw_line(tail, shot.p, Color(color, 0.14), shot.width * 5, true)
			draw_line(tail, shot.p, Color(color, 0.30), shot.width * 2.2, true)
		else:
			glow(shot.p, clampf(shot.width*2.5, 10, 24), color, .53)
			draw_line(tail, shot.p, Color(color,.12), shot.width+4.5, true)
		draw_line(tail, shot.p, color, shot.width, true)
		draw_line(tail, shot.p, Color("f2fff4"), 1.2, true)
	for shot in world.enemy_shots:
		if shot.dead:continue
		if shot.has("organic"):
			CreatureEcology.draw_shot(self, shot)
			continue
		var c:Color=shot.get("color",Color("ff657c"))
		draw_set_transform(shot.p,shot.v.angle())
		if shot.get("delay",0)>0:
			draw_arc(Vector2.ZERO,13,clock*5,clock*5+4.5,18,Color(c,.65),2,true)
			draw_set_transform(Vector2.ZERO);continue
		draw_line(Vector2(-30,0),Vector2.ZERO,Color(c,.27),4,true);glow(Vector2.ZERO,23,c,.51)
		match shot.get("look","bolt"):
			"orb":draw_circle(Vector2.ZERO,shot.r,c);draw_arc(Vector2.ZERO,shot.r+5,0,TAU,18,Color(c,.5),1.2,true)
			"mine":
				draw_circle(Vector2.ZERO,7,c)
				for i in 6:draw_line(Vector2.from_angle(i*TAU/6)*7,Vector2.from_angle(i*TAU/6)*13,c,2,true)
			"needle":draw_line(Vector2(-22,0),Vector2(17,0),c,3,true);draw_line(Vector2(-16,0),Vector2(14,0),Color("ffece7"),1,true)
			"torpedo":poly([Vector2(13,0),Vector2(-9,-5),Vector2(-4,0),Vector2(-9,5)],c,Color("ffd4cd"))
			"arc":draw_arc(Vector2(-5,0),11,-1.0,1.0,16,c,3,true)
			_:poly([Vector2(10,0),Vector2(-4,-5),Vector2(-7,0),Vector2(-4,5)],c,Color("331021"),1.2)
		draw_circle(Vector2(1,0),2,Color("ffe8d9"))
		if shot.get("pulse",false):draw_arc(Vector2.ZERO,16+sin(clock*8)*2,0,TAU,18,Color(c,.4),1,true)
		draw_set_transform(Vector2.ZERO)
	if mode not in ["defeat", "game_over"]:
		ship(world.run.ship_id, world.player, 0.43, world.bank, 0.5 if world.invulnerable > 0 and sin(clock * 32) > 0 else 1.0, player_thrust)
		draw_set_transform(Vector2.ZERO)
		if cave_scene:
			ExpeditionArt.draw_headlamps(self, world.player, world.bank)
		for ore in world.minerals.slice(0, 24):
			var distance = world.player.distance_to(ore.p)
			if distance < 150:
				var surface = world.player + (ore.p - world.player).normalized() * 18
				var exposure := ExpeditionArt.cave_ore_light(lamp * Vector2(ore.p)) if cave_scene else 1.0
				glow(surface, 38, Catalog.MINERALS[ore.type].color, (1 - distance / 150) * .28 * exposure)
		if world.run.side_level > 0:
			var spec = world.run.side_weapon()
			for side in [-1, 1]:
				var anchor = Fittings.at(world.run.ship_id, world.player, world.bank, side)
				draw_set_transform(anchor, side * spec.angle)
				draw_texture_rect(Encounters.module(spec.id), Rect2(-6, -10, 30, 20), false)
				glow(Vector2(Fittings.MUZZLE, 0), 6 + world.run.side_level, spec.color, .25)
			draw_set_transform(Vector2.ZERO)
		if world.shield_delay > 4.5 and world.run.shield > 0:
			draw_arc(world.player, 65, -1.3, 1.3, 40, Color("79edcb88"), 2, true)
	for particle in world.particles:
		var opacity = clampf(particle.life / particle.get("total", 1.0), 0, 1)
		if particle.get("boss_plate",false):
			BossDamage.draw_plate(self, particle, opacity)
		elif particle.get("rock_chip",false):
			var p:Vector2=particle.p;var axis=Vector2.from_angle(particle.angle)*particle.size
			poly([p+axis,p-axis*.7+axis.orthogonal()*.6,p-axis*.7-axis.orthogonal()*.5],Color(particle.color,opacity))
		elif particle.get("rock_dust",false):draw_circle(particle.p,particle.size*(1.1-opacity*.3),Color(particle.color,opacity*.12))
		elif particle.get("mote",false):draw_circle(particle.p,particle.size*(.6+opacity),Color(particle.color,opacity*.6))
		elif particle.get("shard_fx",false):
			var axis:Vector2=particle.v.normalized()*particle.size*3
			draw_line(particle.p-axis,particle.p+axis,Color(particle.color,opacity),1.2,true)
		elif particle.get("spark", false):
			var tail: Vector2 = particle.p - particle.v.normalized() * particle.size * (2.0 + opacity * 4.0)
			draw_line(tail, particle.p, Color(particle.color, opacity), maxf(1, particle.size * 0.5), true)
			draw_circle(particle.p, particle.size * 0.4, Color(Color("fff4d4"), opacity))
		else: draw_rect(Rect2(particle.p, Vector2.ONE * particle.size), Color(particle.color, opacity))
	ExpeditionArt.objectives(self)
	for floater in world.floaters:
		flight_label(floater.p,Loc.t(floater.text),15,Color(floater.color,minf(1,floater.life*2)))
	if world.shock >= 0:
		draw_arc(world.shock_origin, maxf(1, world.shock * 1450), 0, TAU, 180, Color(0.6, 1, 0.84, maxf(0, 1 - world.shock / 1.4)), 4, true)
	draw_set_transform(Vector2.ZERO)
	for entity in world.entities:
		if not entity.dead and entity.kind != "boss" and entity.hit > 0 and entity.has("impact_normal"):
			draw_target_impact(entity)
	if mode == "flight" and world.dragging:
		var knob = world.drag_start + (world.drag_current - world.drag_start).limit_length(55)
		draw_arc(world.drag_start, 65, 0, TAU, 48, Color("79edcb33"), 2, true)
		draw_circle(knob, 17, Color("79edcb33"))
		draw_arc(knob, 17, 0, TAU, 32, Color("b8ffdd66"), 1, true)
	if world.flash > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(world.flash_color, world.flash))
	if world.damage_pulse > 0 and mode in ["flight", "defeat", "game_over"]:
		draw_damage_edges(size)

func draw_damage_edges(size: Vector2) -> void:
	var fade = smoothstep(0.0, FlightWorld.DAMAGE_PULSE_DURATION, world.damage_pulse)
	var tint = Color("ff493b", fade * .78) if world.damage_to_hull else Color("54dcff", fade * .68)
	var thickness = minf(size.x, size.y) * .105
	var corners = [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]
	for side in 4:
		draw_set_transform(corners[side], side * PI * .5)
		var length = size.x if side % 2 == 0 else size.y
		draw_texture_rect(damage_gradient, Rect2(0, 0, length, thickness), false, tint)
	draw_set_transform(Vector2.ZERO)

func draw_target_impact(entity: Dictionary) -> void:
	var remaining = clampf(entity.hit / FlightWorld.TARGET_HIT_DURATION, 0.0, 1.0)
	var fade = remaining * remaining
	var impact_scale = 1.0
	if entity.kind == "asteroid": impact_scale = ROCK_IMPACT_SCALE
	var radius = clampf(entity.r * .45, 12.0, 25.0) * impact_scale
	var normal: Vector2 = entity.impact_normal
	var contact: Vector2 = entity.p + normal * entity.r * .79
	if entity.kind == "asteroid" and entity.has("impact_local"):
		normal = Vector2(entity.impact_local).rotated(entity.angle).normalized()
		contact = entity.p + Vector2(entity.impact_local).rotated(entity.angle)
	var color = Color("ffd6a3") if entity.kind == "asteroid" else Color("cbe9ff")
	glow(contact, radius, color, fade * .72)
	draw_circle(contact, 3.6 * remaining * impact_scale, Color(color.lightened(.45), fade), true, -1, true)
	for i in [-1, 0, 1]:
		var direction = normal.rotated(i * .58)
		var spark = contact + direction * (3.0 + (1.0 - remaining) * 13.0)
		draw_line(spark, spark + direction * radius * (.48 if i == 0 else .30), Color(color, fade * .90), 2.8 * impact_scale, true)

static func exhaust_strength(horizontal_speed: float) -> float:
	var speed = clampf(horizontal_speed, -1, 1)
	return lerpf(.34, .82 if speed >= 0 else .12, absf(speed))

static func make_menu_plume() -> Texture2D:
	var size := Vector2i(160, 40)
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for x in size.x:
		var distance := 1.0 - float(x) / (size.x - 1)
		var spread := lerpf(.26, .69, sqrt(distance))
		var decay := exp(-distance * 3.8) * (1.0 - smoothstep(.57, 1.0, distance))
		for y in size.y:
			var offset := (float(y) + .5) / size.y * 2.0 - 1.0
			var density := exp(-pow(offset / spread, 2.0) * 2.0)
			var filament := .89 + .11 * sin(distance * 45.0 + offset * 9.0)
			image.set_pixel(x, y, Color(1, 1, 1, density * decay * filament))
	return ImageTexture.create_from_image(image)

func draw_menu_exhaust(engine: Vector2, tint: Color, alpha: float) -> void:
	var beat := clock * 9.0 + engine.y * .09
	var length := 99.0 + sin(beat) * 6.0 + sin(beat * 1.63) * 3.0
	var drift := sin(beat * .62) * 1.8
	var exhaust := Color("7dceff").lerp(tint, .39)
	var throat := Color("d8f4ff").lerp(tint, .15)
	glow(engine - Vector2(8, 0), 19, exhaust, alpha * .36)
	draw_texture_rect(menu_plume, Rect2(engine.x - length, engine.y - 15 + drift, length + 4, 30), false, Color(exhaust, alpha * .56))
	draw_texture_rect(menu_plume, Rect2(engine.x - length * .71, engine.y - 7.5 - drift * .35, length * .71 + 4, 15), false, Color(throat, alpha * .62))
	draw_texture_rect(menu_plume, Rect2(engine.x - 30, engine.y - 3, 34, 6), false, Color("f4fcff", alpha * .92))
	for i in 4:
		var age := fposmod(clock * (1.6 + i * .18) + .31 * i + engine.y * .013, 1.0)
		var at := engine - Vector2(15 + age * length, sin(i * 4.1 + age * 3.0) * (2 + age * 7))
		var lightness := sin(age * PI) * (1.0 - age) * alpha * .38
		draw_texture_rect(menu_plume, Rect2(at.x - 10 - age * 9, at.y - 2, 14 + age * 9, 4), false, Color(exhaust, lightness))

func ship(id: String, at: Vector2, scale_factor: float, rotation: float, alpha: float = 1.0, thrust: float = .34) -> void:
	var spec: ShipSpec = Catalog.ship_spec(id)
	draw_set_transform(at, rotation, Vector2.ONE * scale_factor)
	for engine in (HumanFleet.engines(id) if spec.art.resource_path.ends_with("_v2.webp") else [Vector2(-106,-27),Vector2(-106,27)]):
		if mode == "menu":
			draw_menu_exhaust(engine, spec.accent, alpha)
			continue
		var side=signf(engine.y);var y=engine.y;var rear=engine.x
		var length = 35 + 103 * thrust + sin(clock * 42 + side) * (2.5 + thrust * 4)
		var width = 6 + 6 * thrust
		var accent = Color("9ceaff").lerp(spec.accent, .30)
		glow(Vector2(rear - 20 - length * .18, y), 20 + thrust * 13, accent, .54 * alpha)
		draw_polygon(PackedVector2Array([Vector2(rear, y - width), Vector2(rear - length * .48, y - width * .53),
			Vector2(rear - length, y), Vector2(rear - length * .46, y + width * .6), Vector2(rear, y + width)]),
			PackedColorArray([Color(accent, .90 * alpha), Color(accent, .49 * alpha), Color(accent, 0), Color(accent, .42 * alpha), Color(accent, .90 * alpha)]))
		poly([Vector2(rear-1, y - 3.5), Vector2(rear-6 - length * .56, y), Vector2(rear-1, y + 3.5)], Color("e6faff", .94 * alpha))
	draw_texture_rect(spec.art, Rect2(-160, -100, 330, 200), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)

func draw_space(size: Vector2) -> void:
	var route = world.run.route if world != null and world.run != null and mode != "menu" else 0
	var galaxy = world.run.galaxy if world != null and world.run != null and mode != "menu" else 0
	var stage = world.run.stage if world != null and world.run != null and mode != "menu" else 0
	var travel = world.run.time if world != null and world.run != null and mode != "menu" else clock * 0.1
	var hue = fposmod(0.48 + galaxy * 0.139 + stage * 0.006 + route * 0.004, 1.0)
	var tint = Color.from_hsv(hue, 0.65, 0.65)
	var region = galaxy % 6
	var course = current_course()
	var orbital = parallax_enabled and course.landmark == "wreck" and mode in ["flight", "boss_exit", "paused"]
	var background: Texture2D = backgrounds[0 if mode == "menu" else (3 if orbital else course.image)]
	# Composed orbital scenes and Dyson scenes start from an empty star field.
	var source = Rect2(Vector2.ZERO, background.get_size())
	if orbital or course.landmark == "dyson": source.size.x *= .43
	var art_scale = maxf(size.x / source.size.x, size.y / source.size.y) * course.zoom
	var art_size = source.size * art_scale
	var overscan = (art_size-size)*.5
	var drift = Vector2(course.pan.x/.11*overscan.x*.75,course.pan.y/.025*overscan.y*.35) + Vector2(sin(travel * 0.009) * 20, sin(travel * 0.007) * 7) + depth.offset(0)
	drift = drift.clamp(-overscan+Vector2.ONE,overscan-Vector2.ONE)
	var art_tint = Color("9abfe0") if region == 4 else Color("635c91") if region == 5 else Color.WHITE
	draw_texture_rect_region(background, Rect2((size - art_size) * 0.5 + drift, art_size), source, art_tint * course.tint)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.025, 0.055, 0.43 if mode == "flight" else 0.60))
	# Each baked backdrop has its own scale. Never stack an unrelated wreck behind a planet.
	if course.landmark == "dyson": DysonArt.background(self, size, galaxy, course.progress)
	var elapsed = world.run.route_time if world != null and world.run != null else 0.0
	if orbital: draw_orbital_layers(size, course, elapsed)
	if parallax_enabled and mode in ["flight", "boss_exit", "paused"]:
		OrbitScenery.draw(self, size, galaxy, course.progress, elapsed, tint, course.landmark)
	if parallax_enabled and mode in ["flight", "boss_exit", "paused"]: draw_edge_debris(size, elapsed, galaxy)
	var speed = 0.0008 if mode == "menu" else 0.040 if world != null and world.run != null and world.run.in_belt else 0.016
	# Far image, middle gas filaments, and near stardust react at separate depths.
	if parallax_enabled: draw_depth_clouds(size, travel, tint, galaxy, speed)
	for i in stars.size():
		var star: Vector4 = stars[i]
		var layer = i % 3 if parallax_enabled else 1
		var at = depth.position_at(Vector2(star.x, star.y), layer, size, travel, speed)
		var length = star.z * ([1.2, 2.6, 5.0][layer] if mode == "flight" else 1.0)
		draw_rect(Rect2(at, Vector2(length, maxf(0.7, star.z))), Color(0.65, 0.83, 0.87, star.w * [0.45, 0.72, 1.0][layer]))
	if parallax_enabled and mode in ["flight", "boss_exit", "paused"] and world != null and world.run != null:
		draw_flybys(size, travel, galaxy, world.run.in_belt)
	if mode == "menu":
		draw_menu_deck(size)
		return

func draw_menu_deck(size: Vector2) -> void:
	var compact := ViewportLayout.phone_mode()
	var safe := ViewportLayout.safe_rect(get_viewport())
	var scale := ViewportLayout.ui_scale(safe, compact)
	var frame := Atlas.menu_ship_frame(safe.size / scale, compact)
	frame = Rect2(safe.position + frame.position * scale, frame.size * scale)
	draw_texture_rect(shade, Rect2(Vector2.ZERO, Vector2(size.x * .69, size.y)), false)
	draw_rect(frame, Color("0a141c46"))
	draw_rect(frame, Color("936f586b"), false, 1.5, true)
	var grid := frame.grow(-11.0 * scale)
	var grid_color := Color("d8a87f20")
	var grid_step := 34.0 * scale
	for column in range(1, int(grid.size.x / grid_step) + 1):
		var x := grid.position.x + column * grid_step
		draw_line(Vector2(x, grid.position.y), Vector2(x, grid.end.y), grid_color, 1.0)
	for row in range(1, int(grid.size.y / grid_step) + 1):
		var y := grid.position.y + row * grid_step
		draw_line(Vector2(grid.position.x, y), Vector2(grid.end.x, y), grid_color, 1.0)
	var center := frame.get_center() + Vector2(frame.size.x * .026, sin(clock * .70) * 4.0 * scale)
	draw_line(Vector2(grid.position.x, center.y), Vector2(grid.end.x, center.y), Color("d8a87f42"), 1.0, true)
	var ship_scale := minf(frame.size.x / 425.0, frame.size.y / 255.0)
	ship(selected_ship, center, ship_scale, -0.045)


func draw_explosion(blast: Dictionary) -> void:
	ExplosionDesign.draw(self,blast)

func asteroid(entity: Dictionary) -> void:
	draw_set_transform(entity.p, entity.angle)
	var type = str(entity.get("rock_type", "carbon"))
	var r: float = entity.r
	var variants: Array = ROCK_CELLS.get(type, ROCK_CELLS.carbon)
	var seed = int(entity.get("detail_seed", entity.get("id", 0)))
	var cell: int = 8 if entity.get("motherlode", false) else variants[posmod(seed, variants.size())]
	var source: Rect2 = ROCK_REGIONS[cell]
	var ratio = source.size / maxf(source.size.x, source.size.y)
	var extent = Vector2.ONE.lerp(ratio, .70) * r * 2.12
	var tint = Color(.77, .91, 1.04) if type == "shard" and cell != 8 else Color.WHITE
	tint = tint.lerp(Color("fff2ce"), clampf(entity.hit * 2.6, 0, .40))
	draw_texture_rect_region(ROCK_ATLAS, Rect2(-extent * .5, extent), source, tint)
	var color: Color = Catalog.MINERALS[entity.ore].color
	if entity.get("vein", 1) >= 2:
		for i in 3:
			var p = Vector2.from_angle(seed % 19 * .33 + i * 1.7) * r * (.18 + .11 * i)
			draw_line(p, p + Vector2(.075, -.04) * r, Color(color, .35), maxf(1, r * .026), true)
	if entity.get("impact_heat", 0.0) > 0 and entity.has("impact_local"):
		var heat = clampf(entity.impact_heat / FlightWorld.ROCK_HEAT_DURATION, 0, 1)
		var at: Vector2 = entity.impact_local
		var impact_scale = ROCK_IMPACT_SCALE
		var radius = clampf(r * .18, 6, 14) * impact_scale
		var tint_heat = Color("7cdbff") if type in ["ice", "shard"] else Color("ff743b")
		glow(at, radius * 2.0, tint_heat, heat * .72)
		draw_circle(at, radius * .40, Color(tint_heat, heat * .60), true, -1, true)
		var inward = -at.normalized()
		var crack = PackedVector2Array([at, at + inward.rotated(.65) * radius * .6, at + inward * radius * 1.2])
		draw_polyline(crack, Color(tint_heat.lightened(.4), heat * .85), 1.5 * impact_scale, true)
	draw_set_transform(Vector2.ZERO)
	var special = int(entity.get("special", -1))
	if special >= 0:
		glow(entity.p, r * 1.5, color, 0.16)
		draw_arc(entity.p, r * 1.18, clock * 0.6, clock * 0.6 + PI * 1.3, 40, Color(color, 0.65), 1.5, true)
		flight_label(entity.p+Vector2(-r,-r-18),AsteroidCatalog.SPECIAL[special].name,13,color)

func draw_mineral_tractor(cave: bool = false, lamp: Transform2D = Transform2D.IDENTITY) -> void:
	var radius = world.run.magnet_radius()
	var links := 0
	for ore in world.minerals:
		var distance = world.player.distance_to(ore.p)
		if ore.dead or distance <= 31 or distance >= radius or not world.obstacles.trace(ore.p,world.player,2).is_empty(): continue
		var tint: Color = Catalog.MINERALS[ore.type].color
		var strength = .50 + .50 * (1.0 - distance / radius)
		if cave: strength *= maxf(.56, ExpeditionArt.cave_ore_light(lamp * Vector2(ore.p)))
		var direction = (ore.p - world.player).normalized()
		var receiver = world.player + direction * 26
		var mineral_at: Vector2 = ore.p - direction * 14
		draw_line(receiver, mineral_at, Color(tint, strength * .35), 1.8, true)
		var pulse = fposmod(clock * 1.45 + ore.spin, 1.0)
		draw_line(mineral_at.lerp(receiver, pulse), mineral_at.lerp(receiver, minf(1, pulse + .16)), Color(tint.lightened(.55), strength * .95), 2.6, true)
		glow(ore.p, 32, tint, strength * .38)
		glow(receiver, 21, tint, strength * .34)
		links += 1
		if links >= 6: break

func mineral(ore: Dictionary, exposure: float = 1.0) -> void:
	var c: Color = Catalog.MINERALS[ore.type].color
	var shade := Color(exposure, exposure, exposure)
	var p: Vector2 = ore.p + Vector2(0, sin(ore.age * 2.4 + ore.spin) * 2)
	var r = 12.0 + mini(ore.value, 3) * 2
	draw_set_transform(p)
	# Dense lanes keep every crystal and readable label, with fewer halo strokes.
	var crowded=world.minerals.size()>72
	glow(Vector2.ZERO, r * (1.6 if crowded else 2.1), c, (.18 if crowded else .27) * exposure * exposure)
	for i in (1 if crowded else 3):
		var angle = ore.age * 0.45 + i * TAU / 3
		draw_arc(Vector2.ZERO, r + 7, angle, angle + 0.9, 12, Color(c * shade, .55 * exposure), 1, true)
	if ore.type == "ferrite":
		poly([Vector2(-1, -0.32) * r, Vector2(-0.5, -0.85) * r, Vector2(0.55, -0.65) * r, Vector2(1, 0) * r, Vector2(0.35, 0.72) * r, Vector2(-0.55, 0.6) * r], c.darkened(0.14)*shade, Color("f9e4b9")*shade)
		poly([Vector2(-0.5, -0.85) * r, Vector2(-0.12, 0) * r, Vector2(0.55, -0.65) * r], c.lightened(0.5)*shade)
		poly([Vector2(-0.12, 0) * r, Vector2(1, 0) * r, Vector2(0.35, 0.72) * r], c.darkened(0.45)*shade)
	elif ore.type == "crystal":
		poly([Vector2(-0.9, -0.18) * r, Vector2(-0.45, -0.8) * r, Vector2(0, 0.63) * r, Vector2(-0.55, 0.8) * r], c.darkened(0.25)*shade, c.lightened(0.2)*shade)
		poly([Vector2(0.2, -1.05) * r, Vector2(0.7, -0.4) * r, Vector2(0.35, 0.9) * r, Vector2(-0.3, 0.4) * r], c*shade, Color("d4fff1")*shade)
		poly([Vector2(0.2, -1.05) * r, Vector2(0.12, 0.38) * r, Vector2(-0.3, 0.4) * r], c.lightened(0.5)*shade)
		poly([Vector2(0.6, -0.25) * r, Vector2(1.05, 0) * r, Vector2(0.7, 0.7) * r, Vector2(0.35, 0.9) * r], c.darkened(0.3)*shade, c*shade)
	elif ore.type == "cobalt":
		poly([Vector2(0, -1) * r, Vector2(0.8, 0) * r, Vector2(0, 1) * r, Vector2(-0.8, 0) * r], c.darkened(0.1)*shade, Color("ffe2f4")*shade)
		poly([Vector2(0, -1) * r, Vector2.ZERO, Vector2(-0.8, 0) * r], c.lightened(0.45)*shade)
		poly([Vector2(0.8, 0) * r, Vector2.ZERO, Vector2(0, 1) * r], c.darkened(0.45)*shade)
	else:
		var points: Array = []
		for i in 6: points.append(Vector2.from_angle(-PI / 2 + i * TAU / 6) * r)
		poly(points, c*shade, Color("ece3ff")*shade)
		poly([Vector2(0, -0.57) * r, Vector2(0.48, 0) * r, Vector2(0, 0.57) * r, Vector2(-0.48, 0) * r], c.darkened(0.5)*shade, c.lightened(0.3)*shade)
	var label_size=ViewportLayout.flight_label_size(12)
	var label=Catalog.MINERALS[ore.type].symbol
	var width=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size).x
	draw_rect(Rect2(-width*.5-6,r+9,width+12,label_size+7),Color("06131b", .91 * maxf(.62,exposure)))
	draw_string(font,Vector2(-width*.5,r+label_size+10),label,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size,c.darkened(1.0-maxf(.43,exposure)))
	draw_set_transform(Vector2.ZERO)

func drone(entity: Dictionary) -> void:
	var solar = entity.get("technology", "") == "solar"
	var scale_factor = Encounters.draw_scale(entity)
	draw_set_transform(entity.p, sin(entity.age * .7) * .04, Vector2.ONE * scale_factor)
	draw_texture_rect(Encounters.enemy(entity.kind, solar), Rect2(-180, -130, 360, 260), false, Color.WHITE.lerp(Color("fff0ce"), entity.hit * 3))
	draw_set_transform(Vector2.ZERO)
	if entity.kind == "bulwark" and sin(entity.age * 1.4) > 0:
		draw_arc(entity.p, 48 * ENEMY_VISUAL_SCALE * Encounters.SHIP_GROWTH, 1.8, 4.5, 24, Color("a4dfffaa"), 3, true)
	if entity.kind == "sniper" and entity.cooldown < .8:
		draw_line(entity.p, world.player, Color("ff657c44"), 1, true)

func draw_rock_passage(hazard: Dictionary, size: Vector2) -> void:
	if int(hazard.get("rock_profile",0))>=2:
		for side in [-1,1]:
			var body=Passage.pose(hazard,size,side)
			draw_set_transform(body.center,body.angle,body.radii)
			draw_texture_rect(Encounters.passage_asteroid(body.variant),Rect2(-1,-1,2,2),false,Color(.87,.89,.91))
		draw_set_transform(Vector2.ZERO)
		return
	for side in [-1, 1]:
		var points = Passage.face(hazard,size,side)
		var uvs = PackedVector2Array()
		for point in points:
			uvs.append(Vector2(.5+(point.x-hazard.p.x)/768.0,clampf(point.y/768.0,0,1)))
		draw_polygon(points, PackedColorArray([Color(.82,.79,.75)]), uvs, Encounters.rock())
		var rim = points.slice(2)
		draw_polyline(rim, Color("c3b49b66"), 2, true)

func boss(entity: Dictionary) -> void:
	if BossCollapse.opacity(entity)<=0:return
	var accent: Color = entity.get("color", Color("ee9d69"))
	var identity=int(entity.get("identity",world.run.galaxy if world!=null and world.run!=null else 0))
	var hull_art = BossRoster.ship_art(identity)
	var detailed = hull_art != null and hull_art.resource_path.ends_with("_v2.webp")
	var rotation = BossDamage.rotation(entity)
	draw_set_transform(entity.p, rotation)
	glow(Vector2.ZERO, 190, accent, 0.12)
	if not detailed:
		for side in [-1, 1]:
			glow(Vector2(145, side * 65), 49, accent, 0.35)
			poly([Vector2(143, side * 65 - 8), Vector2(209 + sin(clock * 22) * 10, side * 65), Vector2(143, side * 65 + 8)], Color(accent, 0.6))
	var hull_tint = Color.WHITE
	if entity.get("breaking",false): hull_tint=hull_tint.lerp(Color("6a5450"),clampf(entity.get("collapse_age",0)/2.8,0,.65))
	hull_tint.a=BossCollapse.opacity(entity)
	draw_texture_rect(hull_art, Rect2(-180, -130, 360, 260), false, hull_tint)
	if CosmicRegions.dyson(identity) and not detailed:DysonArt.boss(self,entity)
	if int(entity.get("rank",0))>=3 and not entity.get("retreating",false) and not entity.get("breaking",false):
		var armored=BossArsenal.armor(entity)<1
		for i in 3:
			var angle=PI*.65+i*.3
			var shield_shape = Vector2(168, 58) if detailed else Vector2.ONE * 118
			var shield_points = PackedVector2Array()
			for step in 14: shield_points.append(Vector2.from_angle(angle + .24 * step / 13.0) * shield_shape)
			draw_polyline(shield_points,Color("8cb9ed") if armored else Color("ffd28c55"),5 if armored else 2,true)
	BossDamage.draw(self, entity, identity)
	# Additional gun pods appear as the same captain returns in later stages.
	for i in (0 if detailed else mini(4, int(entity.get("rank", 0)) / 2)):
		for sign_value in [-1, 1]:
			var at = Vector2(20 + i * 25, sign_value * (43 + i * 8))
			draw_rect(Rect2(at - Vector2(14, 5), Vector2(28, 10)), Color("1a2632"))
			draw_line(at - Vector2(18, 0), at + Vector2(2, 0), accent, 3, true)
	if entity.cooldown < 0.70 and not entity.get("retreating",false) and not entity.get("breaking",false):
		glow(Vector2(-115, 0), 44, accent, 0.45 + sin(clock * 25) * 0.25)
	draw_set_transform(Vector2.ZERO)

func draw_mission() -> void:
	var m = world.mission
	if m.is_empty() or m.type not in ["rescue", "relay", "escort"] or m.done or m.failed: return
	var p: Vector2 = m.p
	var color = Color("79dfdc")
	draw_set_transform(p)
	glow(Vector2.ZERO, 75, color, 0.3)
	if m.type == "rescue":
		var art=HumanFleet.support("rescue_transport")
		if art!=null:draw_texture_rect(art,Rect2(-48,-30,96,60),false)
		draw_arc(Vector2.ZERO, 68, clock, clock + 4, 40, Color(color, 0.35), 1.5, true)
	elif m.type == "relay":
		var relay := preload("res://assets/ships/atlas_relay.png")
		draw_texture_rect(relay, Rect2(-48, -48, 96, 96), false)
		var linked := world.player.distance_to(p) < FlightWorld.RELAY_RADIUS
		var guide := Color(color, .45 if linked else .23)
		draw_arc(Vector2.ZERO, FlightWorld.RELAY_RADIUS, 0, TAU, 64, guide, 1.5, true)
		if m.progress > 0:
			draw_arc(Vector2.ZERO, FlightWorld.RELAY_RADIUS, -PI / 2, -PI / 2 + TAU * m.progress / FlightWorld.RELAY_LINK_SECONDS, 64, color, 3, true)
	else:
		var art=HumanFleet.support("atlas_escort")
		if art!=null:draw_texture_rect(art,Rect2(-76,-46,152,92),false)
		draw_rect(Rect2(-58, 41, 116, 5), Color("172d36")); draw_rect(Rect2(-58, 41, 116 * maxf(0, m.hp / 180), 5), color)
	if m.type == "relay":
		var label := Loc.t("RÖLE / YAKININDA KAL")
		var label_width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, ViewportLayout.flight_label_size(14)).x
		draw_set_transform(Vector2.ZERO)
		flight_label(p + Vector2(-label_width * .5, -59), label, 14, color)
	else:
		draw_string(font, Vector2(-65, -45), Loc.t("KURTARMA KAPSÜLÜ" if m.type == "rescue" else "ATLAS KONVOYU"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)
	draw_set_transform(Vector2.ZERO)

func support_ship(kind: String, at: Vector2, scale_factor: float=1.0, rotation: float=0.0, alpha: float=1.0) -> void:
	var art=HumanFleet.support(kind)
	if art==null:return
	draw_set_transform(at,rotation,Vector2.ONE*scale_factor)
	var engines=[Vector2(-46,0)] if kind=="cargo_probe" else [Vector2(-46,-12),Vector2(-46,12)]
	for engine in engines:
		glow(engine+Vector2(-6,0),11,Color("a4e7ef"),.35*alpha)
		draw_line(engine,engine+Vector2(-19-sin(clock*31)*4,0),Color("c7f4f7"),2,true)
	draw_texture_rect(art,Rect2(-64,-39,128,78),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

func creature(entity: Dictionary) -> void:
	if entity.has("species"):
		ExpeditionCreatures.draw(self,entity);return
	if entity.get("formation",-1) == 0 and not entity.get("flock_broken",false):
		draw_arc(entity.p,47,0,TAU,32,Color("dcb1ff77"),1.5,true); draw_string(font,entity.p+Vector2(-20,-51),Loc.t("ÖNCÜ"),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("dfbeff"))
	VoidCreatures.draw(self,entity)

func draw_signature_mark(shot: Dictionary) -> void:
	var p: Vector2 = shot.p; var direction: Vector2 = shot.v.normalized(); var side = direction.orthogonal()
	var c: Color = shot.color
	match int(shot.trait):
		0: draw_line(p-direction*35-side*5,p-direction*12-side*5,Color(c,.30),2,true)
		1:
			var points = PackedVector2Array()
			for n in 6: points.append(p-direction*n*6+side*(3 if n%2==0 else -3))
			draw_polyline(points,Color(c,.75),1.5,true)
		2:
			poly([p+direction*10,p+side*7,p-direction*10,p-side*7],Color("a8edff55"),Color("c3f4ff"))
		3:
			glow(p-direction*12,19,Color("ff9d4d"),.5)
			poly([p-side*4,p-direction*27,p+side*4],Color("ffa86699"))
		4:
			for sign_value in [-1,1]:
				var q=p+side*sign_value*7
				poly([q+direction*5,q-direction*4+side*3,q-direction*4-side*3],Color(c,.65))
		5:
			for n in 2: draw_arc(p,10+n*5,clock*3+n,clock*3+n+3.4,14,Color(c,.6),1,true)
		6: draw_polyline(PackedVector2Array([p-direction*12+side*7,p-direction*5,p-direction*12-side*7]),Color(c,.8),2,true)
		7: draw_line(p-direction*42,p+direction*10,Color("e1fcffbb"),1.2,true)
		8:
			for n in 3: draw_circle(p+Vector2.from_angle(clock*5+n*TAU/3)*11,2,Color("ffd4a3"))
		9:
			draw_arc(p,10+sin(clock*8)*2,0,TAU,18,Color(c,.7),1.2,true)
			draw_arc(p,16,clock*2,clock*2+3.3,18,Color(c,.35),1,true)
