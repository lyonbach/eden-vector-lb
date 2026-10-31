class_name SpacePainter
extends Node2D

var world: FlightWorld
var mode: String = "menu"
var selected_ship: String = "kestrel"
var clock: float = 0.0
var stars: Array = []
var light: GradientTexture2D
var shade: GradientTexture2D
var planet = preload("res://assets/planet.svg")
var fireball = preload("res://assets/fx/fireball-v1.png")
var rock_art = {
	"carbon": preload("res://assets/asteroids/carbon.svg"), "metal": preload("res://assets/asteroids/metal.svg"),
	"ice": preload("res://assets/asteroids/ice.svg"), "shard": preload("res://assets/asteroids/shard.svg"),
	"top": preload("res://assets/asteroids/top.svg"), "diamond": preload("res://assets/asteroids/diamond.svg"),
	"peanut": preload("res://assets/asteroids/peanut.svg"), "bilobe": preload("res://assets/asteroids/bilobe.svg")
}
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
	queue_redraw()

func glow(at: Vector2, radius: float, color: Color, opacity: float = 1.0) -> void:
	draw_texture_rect(light, Rect2(at - Vector2.ONE * radius, Vector2.ONE * radius * 2), false, Color(color, color.a * opacity))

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
	for layer in 4:
		var cloud_x = fposmod(0.4 + layer * 0.31 + galaxy * 0.18 - travel * (0.0008 + layer * 0.0005), 1.8) * size.x - size.x * 0.3
		glow(Vector2(cloud_x, size.y * (0.18 + layer * 0.23)), size.y * 0.62, Color.from_hsv(fposmod(hue + layer * 0.07, 1), 0.65, 0.32), 0.30)

	draw_texture_rect(light, Rect2(Vector2(size.x * 0.30, -size.y * 0.25), Vector2(size.x, size.y * 1.8)), false, Color(tint, 0.3))
	for star in stars:
		var speed = 0.0008 if mode == "menu" else 0.040 if world.run != null and world.run.in_belt else 0.022
		var x = fposmod(star.x - travel * speed * star.z, 1.0) * size.x
		draw_rect(Rect2(Vector2(x, star.y * size.y), Vector2(star.z * (7.0 if world.run != null and world.run.in_belt else 3.0 if mode == "flight" else 1.0), star.z)), Color(0.65, 0.83, 0.87, star.w))
	var planet_size = minf(size.x * 0.48, size.y * 1.04)
	draw_texture_rect(planet, Rect2(Vector2(size.x * (0.84 - fposmod(travel * 0.0012 + galaxy * 0.073, 0.75)), size.y * (0.22 + (galaxy % 4) * 0.13)) - Vector2.ONE * planet_size * 0.5, Vector2.ONE * planet_size), false, Color.from_hsv(hue, 0.26 + (galaxy % 3) * 0.12, 0.85, 0.76))
	draw_arc(Vector2(size.x * 0.81, size.y * 0.46), size.y * 0.52, 0, TAU, 180, Color(0.5, 0.75, 0.77, 0.055), 1.0, true)
	cosmic_region(size, galaxy, travel, tint)
	if mode == "menu":
		draw_texture_rect(shade, Rect2(Vector2.ZERO, Vector2(size.x * 0.72, size.y)), false)
		ship(selected_ship, Vector2(size.x * 0.755, size.y * 0.455 + sin(clock * 0.6) * 6), 2.4, -0.12)
		return
	if world == null or world.run == null:
		return
	if mode == "story": return
	var displacement = Vector2(sin(clock * 155), cos(clock * 173) * 0.6) * world.shake
	draw_set_transform(displacement)
	for entity in world.entities:
		if entity.dead: continue
		if entity.kind == "asteroid": asteroid(entity)
		elif entity.kind == "boss": boss(entity)
		elif entity.kind in ["manta", "leech"]: creature(entity)
		else: drone(entity)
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
	for hazard in world.hazards:
		if hazard.warning > 0:
			draw_line(Vector2(0, hazard.p.y), Vector2(size.x, hazard.p.y), Color(1, 0.35, 0.32, 0.25 + sin(clock * 20) * 0.12), 2, true)
			draw_string(font, Vector2(size.x * 0.6, hazard.p.y - 12), "HIZLI ENKAZ → KAÇIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("ff967d"))
		else:
			draw_line(hazard.p + Vector2(160, 0), hazard.p, Color("ff946c44"), 15, true)
			glow(hazard.p, 36, Color("ff975d"), 0.65)
			poly([hazard.p + Vector2(-23, 0), hazard.p + Vector2(18, -13), hazard.p + Vector2(28, 9)], Color("b4a9a1"), Color("ffe5c9"))
	for shot in world.shots:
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
			glow(shot.p, shot.width * 3.5, Color("bd9aff"), 0.85)
			draw_line(tail, shot.p, Color("9b6aff88"), shot.width * 1.6, true)
			draw_circle(shot.p, shot.width * 0.7, Color("f2d9ff"))
			continue
		if shot.kind == "laser":
			draw_line(tail, shot.p, Color(color, 0.10), shot.width * 5, true)
			draw_line(tail, shot.p, Color(color, 0.25), shot.width * 2.2, true)
		draw_line(tail, shot.p, color, shot.width, true)
		draw_line(tail, shot.p, Color("f2fff4"), 1.2, true)
	for shot in world.enemy_shots:
		draw_set_transform(shot.p + displacement, shot.v.angle())
		draw_line(Vector2(-30, 0), Vector2.ZERO, Color("ff597733"), 4, true)
		glow(Vector2.ZERO, 19, Color("ff5068"), 0.4)
		poly([Vector2(10, 0), Vector2(-4, -5), Vector2(-7, 0), Vector2(-4, 5)], Color("ff657c"), Color("331021"), 1.2)
		draw_circle(Vector2(1, 0), 2, Color("ffe8d9"))
		draw_set_transform(displacement)
	if mode != "defeat":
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
		if particle.get("spark", false):
			var tail: Vector2 = particle.p - particle.v.normalized() * particle.size * (2.0 + opacity * 4.0)
			draw_line(tail, particle.p, Color(particle.color, opacity), maxf(1, particle.size * 0.5), true)
			draw_circle(particle.p, particle.size * 0.4, Color(Color("fff4d4"), opacity))
		else: draw_rect(Rect2(particle.p, Vector2.ONE * particle.size), Color(particle.color, opacity))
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
	var art = rock_art.get(type, rock_art.carbon)
	var stretch = Vector2(1.0, 1.0)
	if type in ["peanut", "bilobe", "shard"]: stretch = Vector2(1.12, 0.85)
	draw_texture_rect(art, Rect2(-Vector2.ONE * r * 1.28 * stretch, Vector2.ONE * r * 2.56 * stretch), false, Color.WHITE.lerp(Color("fff7ce"), entity.hit * 3))
	var color: Color = Catalog.MINERALS[entity.ore].color
	draw_polyline(PackedVector2Array([Vector2(-0.45, -0.4) * r, Vector2(-0.1, -0.12) * r, Vector2(0.18, -0.3) * r, Vector2(0.4, 0.2) * r]), Color(color, 0.52), maxf(1, r / 30), true)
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
	var heavy = entity.kind == "carrier"
	draw_set_transform(entity.p, 0, Vector2.ONE * (1.35 if heavy else 1.0))
	glow(Vector2(10, 0), 32, Color("ed9d70"), 0.4)
	poly([Vector2(-34, 0), Vector2(-9, -16), Vector2(22, -12), Vector2(31, 0), Vector2(22, 12), Vector2(-9, 16)], Color("52616c").lerp(Color.WHITE, entity.hit * 2), Color("a7b2aa"))
	for side in [-1, 1]:
		poly([Vector2(-2, side * 10), Vector2(6, side * 31), Vector2(25, side * 25), Vector2(17, side * 6)], Color("213440"), Color("70838d"))
	draw_rect(Rect2(-23, -3, 19, 6), Color("ffab88"))
	if heavy:
		draw_arc(Vector2.ZERO, 37, 1.8, 4.5, 20, Color("bba5ff88"), 2, true)
	draw_set_transform(Vector2.ZERO)

func boss(entity: Dictionary) -> void:
	var accent: Color = entity.get("color", Color("ee9d69"))
	var type = int(entity.get("archetype", 0))
	var arms = [8, 6, 10, 6, 4][type]
	draw_set_transform(entity.p)
	glow(Vector2.ZERO, 240, accent, 0.25)
	for i in arms:
		draw_set_transform(entity.p, i * TAU / arms + sin(clock * 0.3) * 0.08)
		poly([Vector2(-21, -86), Vector2(-28, -142), Vector2(-12, -157), Vector2(20, -147), Vector2(26, -89)], Color("263c4c"), Color("8fa2a688"), 1.5)
		draw_rect(Rect2(-10, -136, 20, 8), accent.darkened(0.25))
	draw_set_transform(entity.p)
	draw_circle(Vector2.ZERO, 98, Color("0d202d"))
	draw_arc(Vector2.ZERO, 98, 0, TAU, 96, Color("667d87"), 12, true)
	for i in 12:
		var angle = clock * 0.3 + i * TAU / 12
		draw_arc(Vector2.ZERO, 78, angle, angle + 0.3, 12, accent, 3, true)
	for i in 3:
		var at = Vector2.from_angle(i * TAU / 3 + clock * 0.35) * 52
		glow(at, 27, accent, 0.9); draw_circle(at, 7, accent.lightened(0.45))
	draw_circle(Vector2.ZERO, 14, Color("d5e9dd"))
	if entity.cooldown < 0.70:
		draw_arc(Vector2.ZERO, 125, 2.0, 4.3, 40, Color(1, 0.35, 0.40, 0.4 + sin(clock * 25) * 0.25), 3, true)
	if entity.hit > 0: draw_circle(Vector2.ZERO, 91, Color(1, 0.95, 0.7, entity.hit))
	draw_set_transform(Vector2.ZERO)

func creature(entity: Dictionary) -> void:
	var manta = entity.kind == "manta"
	var accent = Color("d595ff") if manta else Color("efae75")
	draw_set_transform(entity.p)
	glow(Vector2.ZERO, 60, accent, 0.2)
	var flap = sin(entity.age * 4) * 12
	for side in [-1, 1]:
		poly([Vector2(-28, 0), Vector2(10, side * (40 + flap)), Vector2(30, side * 22), Vector2(14, 0)], accent.darkened(0.65), accent.darkened(0.2))
		for n in 3:
			var tail = Vector2(32 + n * 8, side * (6 + n * 2) + sin(entity.age * 8 + n) * 5)
			draw_line(Vector2(15, side * 4), tail, accent.darkened(0.3), 3 - n * 0.6, true)
	draw_circle(Vector2(-15, 0), 13, accent.darkened(0.45)); draw_circle(Vector2(-21, -4), 4, accent.lightened(0.6))
	draw_set_transform(Vector2.ZERO)

func cosmic_region(size: Vector2, galaxy: int, travel: float, tint: Color) -> void:
	var center = Vector2(size.x * 0.74 - fposmod(travel * 4, size.x * 0.3), size.y * 0.38)
	match galaxy % 6:
		0:
			for i in 3: draw_arc(center, size.y * (0.35 + i * 0.025), -0.4, 2.8, 72, Color(tint, 0.07), 3, true)
		1:
			for i in 5:
				var at = Vector2(fposmod(i * size.x * 0.3 - travel * 9, size.x * 1.2), size.y * (0.18 + (i % 3) * 0.23))
				glow(at, size.y * 0.32, Color.from_hsv(fposmod(0.77 + i * 0.05, 1), 0.7, 0.7), 0.16)
		2:
			var pulse = 0.5 + sin(clock * 1.4) * 0.12
			glow(center, 140, Color("b5c6ff"), pulse)
			for sign_value in [-1, 1]:
				draw_line(center, center + Vector2(430, sign_value * 300), Color(0.6, 0.7, 1, 0.07), 20, true)
				draw_line(center, center - Vector2(430, sign_value * 300), Color(0.6, 0.7, 1, 0.07), 9, true)
		3:
			for i in 4:
				var at = Vector2(fposmod(size.x - travel * 14 + i * 410, size.x + 400) - 200, size.y * (0.2 + i * 0.19))
				draw_arc(at, 50 + i * 15, 0.2, 4.9, 48, Color("738b9933"), 8, true)
		4:
			glow(center + Vector2(140, 20), size.y * 0.6, Color("ff7135"), 0.20)
			for i in 4: draw_arc(center + Vector2(140, 20), size.y * (0.25 + i * 0.02), 0, TAU, 80, Color("ffa26d0c"), 5, true)
		5:
			for i in 12:
				var at = Vector2(fposmod(i * 173.0 - travel * 15, size.x + 200) - 100, fposmod(i * 193.0, size.y))
				poly([at + Vector2(-9, 0), at + Vector2(0, -20), at + Vector2(8, 0), at + Vector2(0, 15)], Color("87bfdc12"), Color("b1edff16"))
