class_name SpacePainter
extends Node2D

var world: FlightWorld
var mode: String = "menu"
var selected_ship: String = "kestrel"
var clock: float = 0.0
var parallax_enabled: bool = true
var depth = ParallaxField.new()
var stars: Array = []
var light: GradientTexture2D
var shade: GradientTexture2D
var planet = preload("res://assets/planet.svg")
var ring_world = preload("res://assets/backgrounds/parallax/ring-world-v1.png")
var orbital_ruin = preload("res://assets/backgrounds/parallax/orbital-ruin-v1.png")
var fireball = preload("res://assets/fx/fireball-v1.png")
var rock_art = {
	"carbon": preload("res://assets/asteroids/carbon.svg"), "metal": preload("res://assets/asteroids/metal.svg"),
	"ice": preload("res://assets/asteroids/ice.svg"), "shard": preload("res://assets/asteroids/shard.svg"),
	"top": preload("res://assets/asteroids/top.svg"), "diamond": preload("res://assets/asteroids/diamond.svg"),
	"peanut": preload("res://assets/asteroids/peanut.svg"), "bilobe": preload("res://assets/asteroids/bilobe.svg")
}
var backgrounds = [preload("res://assets/backgrounds/wreck-v1.png"), preload("res://assets/backgrounds/pulsar-v1.png"), preload("res://assets/backgrounds/supernova-v1.png"), preload("res://assets/backgrounds/nebula-v1.png")]
var enemy_art = {
	"drone": preload("res://assets/enemies/drone.svg"), "interceptor": preload("res://assets/enemies/interceptor.svg"),
	"carrier": preload("res://assets/enemies/carrier.svg"), "scavenger": preload("res://assets/enemies/scavenger.svg"),
	"bulwark": preload("res://assets/enemies/bulwark.svg"), "sniper": preload("res://assets/enemies/sniper.svg")}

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

func _process(dt: float) -> void:
	if mode != "paused": clock += dt
	depth.enabled = parallax_enabled
	if mode != "paused":
		var size = get_viewport_rect().size
		depth.follow(world.player if world != null and world.run != null and mode in ["flight", "boss_exit"] else size * 0.5, size, dt)
	queue_redraw()

func glow(at: Vector2, radius: float, color: Color, opacity: float = 1.0) -> void:
	draw_texture_rect(light, Rect2(at - Vector2.ONE * radius, Vector2.ONE * radius * 2), false, Color(color, color.a * opacity))

func draw_depth_clouds(size: Vector2, travel: float, tint: Color, galaxy: int, rate: float) -> void:
	var gas = tint.lerp(Color("8d94cf"), 0.48)
	for i in 4:
		var point = Vector2(fposmod(0.18 + i * 0.31 + galaxy * 0.17, 1), 0.18 + (i % 3) * 0.28)
		var center = depth.position_at(point, 1, size, travel, rate * 0.09)
		var cloud_size = Vector2(size.y * 0.82, size.y * 0.29)
		draw_texture_rect(light, Rect2(center - cloud_size * 0.5, cloud_size), false, Color(gas, 0.20))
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
	for i in depth.dust.size():
		var dust: Vector4 = depth.dust[i]
		var at = depth.position_at(Vector2(dust.x, dust.y), 2, size, travel, rate * 1.15)
		draw_line(at, at + Vector2(7 * dust.z, 0), Color("9cc7d2", dust.w), dust.z, true)
		if i % 8 == 0: glow(at, 28, gas, 0.10)

func draw_depth_landmarks(size: Vector2, travel: float, galaxy: int) -> void:
	var scale_y = size.y
	var course = current_course()
	var progress: float = course.progress
	var world_size = Vector2(scale_y * (0.77+progress*.22), scale_y * (0.513+progress*.146))
	var at: Vector2 = course.planet * size + depth.offset(1) + Vector2(sin(travel*.004)*12,0)
	var color = Color.from_hsv(fposmod(galaxy * 0.09 + 0.58,1),0.13,0.82,0.65)
	draw_texture_rect(ring_world,Rect2(at-world_size*.5,world_size),false,color)
	var ruin_size = Vector2(scale_y * 1.36,scale_y * 0.907)
	at = course.ruin * size + depth.offset(2) - Vector2(sin(travel*.009)*30,0)
	draw_set_transform(at, -0.12 + (galaxy % 4) * 0.08)
	draw_texture_rect(orbital_ruin,Rect2(-ruin_size*.5,ruin_size),false,Color(0.56,0.65,0.71,0.59))
	draw_set_transform(Vector2.ZERO)

func current_course() -> Dictionary:
	if world==null or world.run==null or mode=="menu": return SceneryCourse.sample(0,0,0,0)
	var state=world.run
	var result = SceneryCourse.sample(state.galaxy,state.stage,state.route,state.route_time/maxf(1,state.route_spec().duration))
	if state.in_belt: result.arena=0.0
	return result

func draw_arena(size: Vector2, course: Dictionary) -> void:
	var strength: float = course.arena
	if strength <= 0: return
	var at = size * Vector2(.85,.52) + depth.offset(0)
	var tint: Color = course.tint.lerp(Color("ffac7a"),.45)
	var radius = size.y*(.36+strength*.10)
	var sides = 6+int(course.kind)*2
	glow(at,radius*1.6,tint,strength*.08)
	for ring in 3:
		var points=PackedVector2Array()
		for i in sides+1: points.append(at+Vector2.from_angle(float(i)*TAU/sides-PI/2)*radius*(1+ring*.10))
		draw_polyline(points,Color(tint,strength*(.20 if ring==0 else .08)),5 if ring==0 else 2,true)
	for i in sides:
		var angle=float(i)*TAU/sides-PI/2
		var point=at+Vector2.from_angle(angle)*radius
		draw_line(point,point+Vector2.from_angle(angle)*size.y*.24,Color(tint,strength*.14),8,true)
		glow(point,14,tint,strength*.4)

func poly(points: Array, color: Color, outline: Color = Color.TRANSPARENT, width: float = 1.0) -> void:
	var p = PackedVector2Array(points)
	draw_colored_polygon(p, color)
	if outline.a > 0:
		p.append(p[0]); draw_polyline(p, outline, width, true)

func _draw() -> void:
	if light == null:
		return
	var size = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color("060d16"))
	var route = world.run.route if world != null and world.run != null and mode != "menu" else 0
	var galaxy = world.run.galaxy if world != null and world.run != null and mode != "menu" else 0
	var stage = world.run.stage if world != null and world.run != null and mode != "menu" else 0
	var travel = world.run.time if world != null and world.run != null and mode != "menu" else clock * 0.1
	var hue = fposmod(0.48 + galaxy * 0.139 + stage * 0.006 + route * 0.004, 1.0)
	var tint = Color.from_hsv(hue, 0.65, 0.65)
	var region = galaxy % 6
	var course = current_course()
	var background: Texture2D = backgrounds[course.image]
	var art_scale = maxf(size.x / background.get_width(), size.y / background.get_height()) * course.zoom
	var art_size = background.get_size() * art_scale
	var overscan = (art_size-size)*.5
	var drift = Vector2(course.pan.x/.11*overscan.x*.75,course.pan.y/.025*overscan.y*.35) + Vector2(sin(travel * 0.012) * 12, sin(travel * 0.007) * 6) + depth.offset(0)
	drift = drift.clamp(-overscan+Vector2.ONE,overscan-Vector2.ONE)
	var art_tint = Color("9abfe0") if region == 4 else Color("635c91") if region == 5 else Color.WHITE
	draw_texture_rect(background, Rect2((size - art_size) * 0.5 + drift, art_size), false, art_tint * course.tint)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.025, 0.055, 0.43 if mode == "flight" else 0.60))
	var second: Texture2D = backgrounds[course.second]
	draw_texture_rect(second,Rect2((size-art_size)*.5-drift*.4,art_size),false,Color(course.tint,course.progress*.18))
	if parallax_enabled: draw_depth_landmarks(size,travel,galaxy)
	draw_arena(size,course)
	var speed = 0.0008 if mode == "menu" else 0.040 if world != null and world.run != null and world.run.in_belt else 0.016
	# Far image, middle gas filaments, and near stardust react at separate depths.
	if parallax_enabled: draw_depth_clouds(size, travel, tint, galaxy, speed)
	for i in stars.size():
		var star: Vector4 = stars[i]
		var layer = i % 3 if parallax_enabled else 1
		var at = depth.position_at(Vector2(star.x, star.y), layer, size, travel, speed)
		var length = star.z * ([1.2, 2.6, 5.0][layer] if mode == "flight" else 1.0)
		draw_rect(Rect2(at, Vector2(length, maxf(0.7, star.z))), Color(0.65, 0.83, 0.87, star.w * [0.45, 0.72, 1.0][layer]))
	if region == 1:
		var center = Vector2(size.x * 0.79, size.y * 0.33) + depth.offset(1)
		glow(center, size.y * 0.18, Color("aad9ff"), 0.30 + sin(clock * 2.6) * 0.10)
	elif region == 2:
		for i in 3:
			var wave = fposmod(clock * 0.025 + i * 0.33, 1)
			draw_arc(Vector2(size.x * 0.79, size.y * 0.43) + depth.offset(1), size.y * (0.12 + wave * 0.65), 0, TAU, 90, Color(1, 0.57, 0.3, (1 - wave) * 0.08), 2, true)
	if mode == "menu":
		draw_texture_rect(shade, Rect2(Vector2.ZERO, Vector2(size.x * 0.72, size.y)), false)
		var phone = ViewportLayout.phone_mode()
		ship(selected_ship, Vector2(size.x * (0.84 if phone else 0.755), size.y * (0.37 if phone else 0.455) + sin(clock * 0.6) * 6), 1.6 if phone else 2.4, -0.12)
		return
	if world == null or world.run == null:
		return
	if mode == "story": return
	ExpeditionArt.background(self)
	var displacement = Vector2(sin(clock * 155), cos(clock * 173) * 0.6) * world.shake
	draw_set_transform(displacement)
	for entity in world.entities:
		if entity.dead or not entity.has("flock") or entity.get("flock_broken",false): continue
		for neighbor in world.entities:
			if not neighbor.dead and neighbor.id > entity.id and neighbor.get("flock", -1) == entity.flock and neighbor.p.distance_to(entity.p) < 120: draw_line(entity.p,neighbor.p,Color("c9a1ff55"),2,true)
	for entity in world.entities:
		if entity.dead: continue
		if entity.kind == "asteroid": asteroid(entity)
		elif entity.kind == "boss": boss(entity)
		elif entity.kind in ["manta", "leech"]: creature(entity)
		else: drone(entity)
	if not world.defeated_boss.is_empty() and world.defeated_boss.get("retreating",false):boss(world.defeated_boss)
	if not world.escape_actor.is_empty():
		boss(world.escape_actor)
		glow(world.escape_actor.p + Vector2(-110, 0), 100, Color("ffb56f"), 0.8)
	for blast in world.explosions:
		draw_explosion(blast)
	if world.run.magnet_level > 0 and not world.minerals.is_empty():
		for i in 8:
			var angle = clock * 0.12 + i * TAU / 8
			draw_arc(world.player, world.run.magnet_radius(), angle, angle + 0.30, 10, Color("79d8c916"), 1, true)
	for ore in world.minerals:
		if not ore.dead: mineral(ore)
	for missile in world.missiles:
		if missile.trail.size() > 1:
			draw_polyline(PackedVector2Array(missile.trail), Color("81bbaa88"), 2, true)
		draw_set_transform(missile.p + displacement, missile.angle)
		glow(Vector2(-8, 0), 20, Color("7ef4cc"), 0.5)
		poly([Vector2(12, 0), Vector2(-8, -4), Vector2(-5, 0), Vector2(-8, 4)], Color("e0eee3"))
		draw_set_transform(displacement)
	draw_mission()
	for mine in world.player_mines:
		glow(mine.p, 27, Color("ff9b55"), 0.5)
		draw_arc(mine.p, 10 + sin(clock * 8) * 2, 0, TAU, 16, Color("ffd486"), 2, true)
		draw_circle(mine.p, 4, Color("fff1ce"))
	for hazard in world.hazards:
		if hazard.get("kind") == "gate":
			var x = hazard.p.x; var top = hazard.p.y - hazard.gap*.5; var bottom = hazard.p.y + hazard.gap*.5
			for rect in [Rect2(x-28,0,56,maxf(1,top)),Rect2(x-28,bottom,56,maxf(1,size.y-bottom))]:
				draw_rect(rect,Color("243e50")); draw_rect(rect,Color("88a6b1"),false,2)
				for n in int(rect.size.y/24): draw_line(rect.position+Vector2(0,n*24),rect.position+Vector2(56,n*24+14),Color("75848b"),3,true)
			glow(Vector2(x,top),30,Color("79edcb"),.55); glow(Vector2(x,bottom),30,Color("79edcb"),.55)
			draw_line(Vector2(x-24,top),Vector2(x+24,top),Color("b3ffe8"),3,true); draw_line(Vector2(x-24,bottom),Vector2(x+24,bottom),Color("b3ffe8"),3,true)
			continue
		var pulsar = hazard.get("kind") == "pulsar"
		var color = Color("a4cbff") if pulsar else Color("ff967d")
		if hazard.warning > 0:
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color(color, 0.25 + sin(clock * 20) * 0.12), 2, true)
			draw_string(font, Vector2(size.x * 0.52, hazard.p.y - 12), Loc.t("PULSAR ATIMI · HATTAN ÇIK" if pulsar else "HIZLI ENKAZ → KAÇIN"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, color)
		elif pulsar:
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color(color, 0.18), hazard.r * 4, true)
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color(color, 0.8), hazard.r * 2, true)
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color("f0f7ff"), 6, true)
		else:
			draw_line(hazard.p + Vector2(160, 0), hazard.p, Color("ff946c44"), 15, true)
			glow(hazard.p, 36, Color("ff975d"), 0.65)
			poly([hazard.p + Vector2(-23, 0), hazard.p + Vector2(18, -13), hazard.p + Vector2(28, 9)], Color("b4a9a1"), Color("ffe5c9"))
	for shot in world.shots:
		if shot.get("delay",0) > 0: continue
		if shot.get("source") == "signature": draw_signature_mark(shot)
		var length = minf(shot.length, shot.travel)
		var tail = shot.p - shot.v.normalized() * length
		var color = shot.get("color", Color("b5f5ff") if shot.kind == "laser" else Color("8df8d4"))
		if shot.kind == "microwave":
			for ripple in 3: draw_arc(shot.p - shot.v.normalized() * ripple * 16, shot.width, -0.9, 0.9, 16, Color("f5d36cbb"), 2, true)
			continue
		if shot.kind == "magma":
			glow(shot.p, shot.width * 3, Color("ff803d"), 0.9)
			draw_circle(shot.p, shot.width, Color("fb6a3d")); draw_circle(shot.p + Vector2(2, -2), shot.width * 0.55, Color("ffe9a3"))
			draw_line(tail, shot.p, Color("ff7c3d66"), shot.width * 0.7, true)
			continue
		if shot.kind == "plasma":
			glow(shot.p, shot.width * 3.5, color if shot.get("source") == "signature" else Color("bd9aff"), 0.85)
			draw_line(tail, shot.p, Color(color,.55) if shot.get("source") == "signature" else Color("9b6aff88"), shot.width * 1.6, true)
			draw_circle(shot.p, shot.width * 0.7, Color("f2d9ff"))
			continue
		if shot.kind == "laser":
			draw_line(tail, shot.p, Color(color, 0.10), shot.width * 5, true)
			draw_line(tail, shot.p, Color(color, 0.25), shot.width * 2.2, true)
		draw_line(tail, shot.p, color, shot.width, true)
		draw_line(tail, shot.p, Color("f2fff4"), 1.2, true)
	for shot in world.enemy_shots:
		if shot.dead:continue
		var c:Color=shot.get("color",Color("ff657c"))
		draw_set_transform(shot.p+displacement,shot.v.angle())
		if shot.get("delay",0)>0:
			draw_arc(Vector2.ZERO,13,clock*5,clock*5+4.5,18,Color(c,.65),2,true)
			draw_set_transform(displacement);continue
		draw_line(Vector2(-30,0),Vector2.ZERO,Color(c,.22),4,true);glow(Vector2.ZERO,19,c,.4)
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
		draw_set_transform(displacement)
	if mode not in ["defeat", "game_over"]:
		ship(world.run.ship_id, world.player + displacement, 0.43, world.bank, 0.5 if world.invulnerable > 0 and sin(clock * 32) > 0 else 1.0)
		draw_set_transform(displacement)
		for ore in world.minerals.slice(0, 24):
			var distance = world.player.distance_to(ore.p)
			if distance < 150:
				var surface = world.player + (ore.p - world.player).normalized() * 18
				glow(surface, 38, Catalog.MINERALS[ore.type].color, (1 - distance / 150) * 0.28)
		if world.run.side_level > 0:
			for side in [-1, 1]:
				draw_set_transform(world.player + displacement + Vector2(-7, side * 30), side * world.run.side_weapon().angle)
				poly([Vector2(-8, -4), Vector2(12, -3), Vector2(16, 0), Vector2(12, 3), Vector2(-8, 4)], Color("466175"), Color("b4cbd2"))
				glow(Vector2(13, 0), 12 + world.run.side_level * 2, world.run.side_weapon().color, 0.6)
				draw_line(Vector2(4, 0), Vector2(14, 0), world.run.side_weapon().color, 2, true)
			draw_set_transform(displacement)
		if world.shield_delay > 4.5 and world.run.shield > 0:
			draw_arc(world.player, 65, -1.3, 1.3, 40, Color("79edcb88"), 2, true)
	for particle in world.particles:
		var opacity = clampf(particle.life / particle.get("total", 1.0), 0, 1)
		if particle.get("rock_chip",false):
			var p:Vector2=particle.p;var axis=Vector2.from_angle(particle.angle)*particle.size
			poly([p+axis,p-axis*.7+axis.orthogonal()*.6,p-axis*.7-axis.orthogonal()*.5],Color(particle.color,opacity))
		elif particle.get("rock_dust",false):draw_circle(particle.p,particle.size*(1.1-opacity*.3),Color(particle.color,opacity*.12))
		elif particle.get("spark", false):
			var tail: Vector2 = particle.p - particle.v.normalized() * particle.size * (2.0 + opacity * 4.0)
			draw_line(tail, particle.p, Color(particle.color, opacity), maxf(1, particle.size * 0.5), true)
			draw_circle(particle.p, particle.size * 0.4, Color(Color("fff4d4"), opacity))
		else: draw_rect(Rect2(particle.p, Vector2.ONE * particle.size), Color(particle.color, opacity))
	ExpeditionArt.objectives(self)
	for floater in world.floaters:
		draw_string(font, floater.p, floater.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(floater.color, minf(1, floater.life * 2)))
	if world.shock >= 0:
		draw_arc(world.shock_origin, maxf(1, world.shock * 1450), 0, TAU, 180, Color(0.6, 1, 0.84, maxf(0, 1 - world.shock / 1.4)), 4, true)
	draw_set_transform(Vector2.ZERO)
	if mode == "flight" and world.dragging:
		var knob = world.drag_start + (world.drag_current - world.drag_start).limit_length(55)
		draw_arc(world.drag_start, 65, 0, TAU, 48, Color("79edcb33"), 2, true)
		draw_circle(knob, 17, Color("79edcb33"))
		draw_arc(knob, 17, 0, TAU, 32, Color("b8ffdd66"), 1, true)
	if world.flash > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(world.flash_color, world.flash))

func ship(id: String, at: Vector2, scale_factor: float, rotation: float, alpha: float = 1.0) -> void:
	var spec: ShipSpec = Catalog.ship_spec(id)
	draw_set_transform(at, rotation, Vector2.ONE * scale_factor)
	for side in [-1, 1]:
		var y = side * 27.0
		glow(Vector2(-107, y), 40, spec.accent, 0.45 * alpha)
		poly([Vector2(-103, y - 5), Vector2(-151 - sin(clock * 34) * 9, y), Vector2(-103, y + 5)], Color(spec.accent, 0.5 * alpha))
		poly([Vector2(-104, y - 2.5), Vector2(-128, y), Vector2(-104, y + 2.5)], Color("e9fff1"))
	draw_texture_rect(spec.art, Rect2(-160, -100, 330, 200), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)

func draw_explosion(blast: Dictionary) -> void:
	var age: float = blast.age
	var progress = age / blast.duration
	var radius: float = blast.r
	var at: Vector2 = blast.p
	var spread = 0.20 + (1 - exp(-age * 13)) * 0.85
	# Smoke is behind fire and bullets; it never covers incoming projectiles.
	if age > 0.06:
		for i in 5:
			var direction = Vector2.from_angle(blast.rotation + i * TAU / 5)
			var center = at + direction * radius * progress * 0.65 + Vector2(0, -age * 18)
			glow(center, radius * (0.30 + progress * 0.42), Color("1b2430"), minf(0.75, age * 8) * (1 - progress))
	var fire_alpha = exp(-age * (5 if blast.heavy else 8))
	glow(at, radius * spread * 1.8, Color("ff7c35"), fire_alpha * 0.7)
	var sprite_radius = radius * (0.35 + spread * 1.05)
	var sprite_alpha = clampf(1 - age / (0.9 if blast.heavy else 0.65), 0, 1)
	draw_set_transform(at, blast.rotation + age * 0.08)
	draw_texture_rect(fireball, Rect2(-Vector2.ONE * sprite_radius, Vector2.ONE * sprite_radius * 2), false, Color(1, 1, 1, sprite_alpha))
	draw_set_transform(Vector2.ZERO)
	for i in 7:
		var direction = Vector2.from_angle(blast.rotation + i * TAU / 7)
		var center = at + direction * radius * spread * 0.42
		glow(center, radius * (0.30 + sin(i * 3.1) * 0.07) * spread, Color("ffac52"), fire_alpha)
	glow(at, radius * 0.45 * spread, Color("fff1c0"), exp(-age * 20))
	if age < 0.45:
		draw_arc(at, radius * (0.25 + age * 3.4), 0, TAU, 48, Color(1, 0.76, 0.42, maxf(0, 0.5 - age * 1.2)), 2.0, true)

func asteroid(entity: Dictionary) -> void:
	draw_set_transform(entity.p, entity.angle)
	var type = str(entity.get("rock_type", "carbon"))
	var r: float = entity.r
	var outline=PackedVector2Array()
	for i in entity.shape.size():
		var at=Vector2.from_angle(float(i)*TAU/entity.shape.size())*entity.r*entity.shape[i]
		if type in ["peanut","bilobe","shard"]:at*=Vector2(1.18,.73)
		outline.append(at)
	draw_colored_polygon(outline,Color("29313b"))
	draw_polyline(outline,Color("647481"),2,true)
	var art = rock_art.get(type, rock_art.carbon)
	var stretch = Vector2(1.0, 1.0)
	if type in ["peanut", "bilobe", "shard"]: stretch = Vector2(1.12, 0.85)
	draw_texture_rect(art, Rect2(-Vector2.ONE * r * 1.28 * stretch, Vector2.ONE * r * 2.56 * stretch), false, Color.WHITE.lerp(Color("fff7ce"), entity.hit * 3))
	var color: Color = Catalog.MINERALS[entity.ore].color
	draw_polyline(PackedVector2Array([Vector2(-0.45, -0.4) * r, Vector2(-0.1, -0.12) * r, Vector2(0.18, -0.3) * r, Vector2(0.4, 0.2) * r]), Color(color,.75 if entity.get("vein",1)>=3 else .38 if entity.get("vein",1)>0 else .08), maxf(1, r / 30), true)
	draw_set_transform(Vector2.ZERO)
	var special = int(entity.get("special", -1))
	if special >= 0:
		glow(entity.p, r * 1.5, color, 0.16)
		draw_arc(entity.p, r * 1.18, clock * 0.6, clock * 0.6 + PI * 1.3, 40, Color(color, 0.65), 1.5, true)
		draw_string(font, entity.p + Vector2(-r, -r - 18), AsteroidCatalog.SPECIAL[special].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, color)

func mineral(ore: Dictionary) -> void:
	var c: Color = Catalog.MINERALS[ore.type].color
	var p: Vector2 = ore.p + Vector2(0, sin(ore.age * 2.4 + ore.spin) * 2)
	var r = 12.0 + mini(ore.value, 3) * 2
	draw_set_transform(p)
	glow(Vector2.ZERO, r * 2.1, c, 0.27)
	for i in 3:
		var angle = ore.age * 0.45 + i * TAU / 3
		draw_arc(Vector2.ZERO, r + 7, angle, angle + 0.9, 12, Color(c, 0.55), 1, true)
	if ore.type == "ferrite":
		poly([Vector2(-1, -0.32) * r, Vector2(-0.5, -0.85) * r, Vector2(0.55, -0.65) * r, Vector2(1, 0) * r, Vector2(0.35, 0.72) * r, Vector2(-0.55, 0.6) * r], c.darkened(0.14), Color("f9e4b9"))
		poly([Vector2(-0.5, -0.85) * r, Vector2(-0.12, 0) * r, Vector2(0.55, -0.65) * r], c.lightened(0.5))
		poly([Vector2(-0.12, 0) * r, Vector2(1, 0) * r, Vector2(0.35, 0.72) * r], c.darkened(0.45))
	elif ore.type == "crystal":
		poly([Vector2(-0.9, -0.18) * r, Vector2(-0.45, -0.8) * r, Vector2(0, 0.63) * r, Vector2(-0.55, 0.8) * r], c.darkened(0.25), c.lightened(0.2))
		poly([Vector2(0.2, -1.05) * r, Vector2(0.7, -0.4) * r, Vector2(0.35, 0.9) * r, Vector2(-0.3, 0.4) * r], c, Color("d4fff1"))
		poly([Vector2(0.2, -1.05) * r, Vector2(0.12, 0.38) * r, Vector2(-0.3, 0.4) * r], c.lightened(0.5))
		poly([Vector2(0.6, -0.25) * r, Vector2(1.05, 0) * r, Vector2(0.7, 0.7) * r, Vector2(0.35, 0.9) * r], c.darkened(0.3), c)
	elif ore.type == "cobalt":
		poly([Vector2(0, -1) * r, Vector2(0.8, 0) * r, Vector2(0, 1) * r, Vector2(-0.8, 0) * r], c.darkened(0.1), Color("ffe2f4"))
		poly([Vector2(0, -1) * r, Vector2.ZERO, Vector2(-0.8, 0) * r], c.lightened(0.45))
		poly([Vector2(0.8, 0) * r, Vector2.ZERO, Vector2(0, 1) * r], c.darkened(0.45))
	else:
		var points: Array = []
		for i in 6: points.append(Vector2.from_angle(-PI / 2 + i * TAU / 6) * r)
		poly(points, c, Color("ece3ff"))
		poly([Vector2(0, -0.57) * r, Vector2(0.48, 0) * r, Vector2(0, 0.57) * r, Vector2(-0.48, 0) * r], c.darkened(0.5), c.lightened(0.3))
	draw_rect(Rect2(-14, r + 9, 28, 16), Color("06131be8"))
	draw_string(font, Vector2(-9, r + 22), Catalog.MINERALS[ore.type].symbol, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, c)
	draw_set_transform(Vector2.ZERO)

func drone(entity: Dictionary) -> void:
	var heavy = entity.kind in ["carrier", "bulwark"]
	var scale_factor = 0.28 if heavy else 0.23
	draw_set_transform(entity.p, sin(entity.age * 0.7) * 0.04, Vector2.ONE * scale_factor)
	for side in [-1, 1]:
		glow(Vector2(135, side * 22), 50, Color("fa9f7c"), 0.6)
		poly([Vector2(127, side * 22 - 5), Vector2(185 + sin(clock * 28) * 12, side * 22), Vector2(127, side * 22 + 5)], Color("ffd2aa99"))
	draw_texture_rect(enemy_art.get(entity.kind, enemy_art.drone), Rect2(-180, -130, 360, 260), false, Color.WHITE.lerp(Color("fff0ce"), entity.hit * 3))
	draw_set_transform(Vector2.ZERO)
	if entity.kind == "bulwark" and sin(entity.age * 1.4) > 0:
		draw_arc(entity.p, 48, 1.8, 4.5, 24, Color("a4dfffaa"), 3, true)
	if entity.kind == "sniper" and entity.cooldown < 0.8:
		draw_line(entity.p, world.player, Color("ff657c44"), 1, true)

func boss(entity: Dictionary) -> void:
	var accent: Color = entity.get("color", Color("ee9d69"))
	var type = int(entity.get("archetype", 0)) % 10
	var identity=int(entity.get("identity",world.run.galaxy if world!=null and world.run!=null else 0))
	var rotation = sin(entity.age * 0.7) * 0.10 if type in [1, 2] else 0.0
	draw_set_transform(entity.p, rotation)
	glow(Vector2.ZERO, 220, accent, 0.20)
	for side in [-1, 1]:
		glow(Vector2(145, side * 65), 65, accent, 0.45)
		poly([Vector2(143, side * 65 - 8), Vector2(209 + sin(clock * 22) * 10, side * 65), Vector2(143, side * 65 + 8)], Color(accent, 0.6))
	draw_texture_rect(BossRoster.ship_art(identity), Rect2(-180, -130, 360, 260), false, Color.WHITE.lerp(Color("ffe6bb"), entity.hit * 3))
	if int(entity.get("rank",0))>=3 and not entity.get("retreating",false):
		var armored=BossArsenal.armor(entity)<1
		for i in 3:
			var angle=PI*.65+i*.3
			draw_arc(Vector2.ZERO,118,angle,angle+.24,14,Color("8cb9ed") if armored else Color("ffd28c55"),5 if armored else 2,true)
	var health = clampf(float(entity.get("hp",0))/maxf(1,float(entity.get("max_hp",1))),0,1)
	if entity.hit > 0: glow(Vector2.ZERO,135,Color("ffe6b0"),entity.hit*2.0)
	if health < 0.72 or entity.get("retreating",false):
		for i in (3 if health < 0.35 else 1):
			var crack = Vector2(-60+i*42,-25+i*20)
			draw_polyline(PackedVector2Array([crack,crack+Vector2(18,20),crack+Vector2(25,5),crack+Vector2(44,28)]),Color("ffb55b"),2.5,true)
			glow(crack+Vector2(16,10),28,Color("ff753a"),0.35+sin(clock*11+i)*0.12)
			for puff in 3: glow(crack+Vector2(25+puff*15,-puff*12),18+puff*6,Color("44515a"),.35)
	# Additional gun pods appear as the same captain returns in later stages.
	for i in mini(4, int(entity.get("rank", 0)) / 2):
		for sign_value in [-1, 1]:
			var at = Vector2(20 + i * 25, sign_value * (43 + i * 8))
			draw_rect(Rect2(at - Vector2(14, 5), Vector2(28, 10)), Color("1a2632"))
			draw_line(at - Vector2(18, 0), at + Vector2(2, 0), accent, 3, true)
	if entity.get("retreating",false):
		for n in 4:
			var at=Vector2(55+n*18,sin(clock*3+n)*18+30)
			glow(at,24+n*3,Color("405269"),.30)
		draw_polyline(PackedVector2Array([Vector2(-75,-12),Vector2(-40,6),Vector2(-15,-5),Vector2(23,15)]),Color("b9e8ff"),1.8,true)
	if entity.cooldown < 0.70 and not entity.get("retreating",false):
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
		poly([Vector2(-25, -15), Vector2(17, -22), Vector2(29, 0), Vector2(17, 22), Vector2(-25, 15)], Color("d1d8cc"), color, 2)
		draw_rect(Rect2(-12, -8, 20, 16), Color("2c6579")); draw_line(Vector2(-2, -5), Vector2(-2, 5), color, 3, true)
		draw_arc(Vector2.ZERO, 68, clock, clock + 4, 40, Color(color, 0.35), 1.5, true)
	elif m.type == "relay":
		poly([Vector2(-20, 0), Vector2.ZERO + Vector2(0, -27), Vector2(20, 0), Vector2(0, 27)], Color("405972"), color, 2)
		draw_arc(Vector2.ZERO, 120, 0, TAU, 70, Color(color, 0.2), 1, true)
		draw_arc(Vector2.ZERO, 34, -PI / 2, -PI / 2 + maxf(0.01, TAU * m.progress / 4), 40, color, 4, true)
	else:
		poly([Vector2(-62, -22), Vector2(19, -30), Vector2(54, 0), Vector2(19, 30), Vector2(-62, 22)], Color("4c6576"), color, 2)
		for i in 4: draw_rect(Rect2(-49 + i * 17, -16, 12, 32), Color("95aaa1"))
		draw_rect(Rect2(-58, 41, 116, 5), Color("172d36")); draw_rect(Rect2(-58, 41, 116 * maxf(0, m.hp / 180), 5), color)
	draw_string(font, Vector2(-65, -45), "KURTARMA KAPSÜLÜ" if m.type == "rescue" else "RÖLE / YAKININDA KAL" if m.type == "relay" else "ATLAS KONVOYU", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)
	draw_set_transform(Vector2.ZERO)

func creature(entity: Dictionary) -> void:
	if entity.get("formation",-1) == 0 and not entity.get("flock_broken",false):
		draw_arc(entity.p,47,0,TAU,32,Color("dcb1ff77"),1.5,true); draw_string(font,entity.p+Vector2(-20,-51),"ÖNCÜ",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("dfbeff"))
	var manta = entity.kind == "manta"
	var accent = Color("d595ff") if manta else Color("efae75")
	draw_set_transform(entity.p)
	glow(Vector2.ZERO, 70, accent, 0.25)
	if manta:
		var flap = sin(entity.age * 4) * 8
		for side in [-1, 1]:
			poly([Vector2(-28, 0), Vector2(-7, side * (42 + flap)), Vector2(16, side * 30), Vector2(35, side * 12), Vector2(16, 0)], Color("302445"), accent.darkened(0.2))
			for n in 4:
				var wing = Vector2(-4 + n * 7, side * (32 - n * 5 + flap * 0.5))
				draw_line(Vector2(-18, side * 2), wing, Color(accent, 0.55), 1.2, true)
				draw_circle(wing, 1.8, accent.lightened(0.4))
			for n in 3:
				draw_line(Vector2(15, side * 4), Vector2(38 + n * 9, side * (5 + n * 3) + sin(entity.age * 8 + n) * 5), accent.darkened(0.3), 2.5 - n * 0.6, true)
		poly([Vector2(-29, 0), Vector2(-12, -10), Vector2(21, 0), Vector2(-12, 10)], Color("6e567e"), accent)
	else:
		for i in 6:
			var at = Vector2(-25 + i * 11, sin(entity.age * 5 + i * 0.6) * i * 1.4)
			var radius = 13.0 - i * 1.4
			draw_circle(at, radius, accent.darkened(0.62)); draw_arc(at, radius, 1.2, 4.8, 20, accent.darkened(0.2), 2, true)
			for side in [-1, 1]:
				draw_polyline(PackedVector2Array([at + Vector2(0, side * radius), at + Vector2(-7, side * (radius + 7)), at + Vector2(-2, side * (radius + 12))]), Color("9d7262"), 1.5, true)
		draw_arc(Vector2(-30, 0), 12, 1.5, 4.8, 24, accent.lightened(0.4), 4, true)
	for side in [-1, 1]:
		draw_circle(Vector2(-20, side * 4), 2.5, Color("f0eaff"))
	draw_set_transform(Vector2.ZERO)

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
