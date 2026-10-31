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
	var tint = [Color("2d7681"), Color("4c426f"), Color("7f5944")][route]
	draw_texture_rect(light, Rect2(Vector2(size.x * 0.30, -size.y * 0.25), Vector2(size.x, size.y * 1.8)), false, Color(tint, 0.3))
	for star in stars:
		var speed = 0.0008 if mode == "menu" else 0.009
		var x = fposmod(star.x - clock * speed * star.z, 1.0) * size.x
		draw_rect(Rect2(Vector2(x, star.y * size.y), Vector2(star.z * (1.8 if mode == "flight" else 1.0), star.z)), Color(0.65, 0.83, 0.87, star.w))
	var planet_size = minf(size.x * 0.48, size.y * 1.04)
	draw_texture_rect(planet, Rect2(Vector2(size.x * 0.84, size.y * 0.30) - Vector2.ONE * planet_size * 0.5, Vector2.ONE * planet_size), false, Color(1, 0.88 if route == 2 else 1.0, 0.9 if route == 2 else 1.0, 0.9))
	draw_arc(Vector2(size.x * 0.81, size.y * 0.46), size.y * 0.52, 0, TAU, 180, Color(0.5, 0.75, 0.77, 0.055), 1.0, true)
	if mode == "menu":
		draw_texture_rect(shade, Rect2(Vector2.ZERO, Vector2(size.x * 0.72, size.y)), false)
		ship(selected_ship, Vector2(size.x * 0.755, size.y * 0.455 + sin(clock * 0.6) * 6), 2.4, -0.12)
		return
	if world == null or world.run == null:
		return
	var displacement = Vector2(sin(clock * 155), cos(clock * 173) * 0.6) * world.shake
	draw_set_transform(displacement)
	for entity in world.entities:
		if entity.dead: continue
		if entity.kind == "asteroid": asteroid(entity)
		elif entity.kind == "boss": boss(entity)
		else: drone(entity)
	for ore in world.minerals:
		if not ore.dead: mineral(ore)
	for missile in world.missiles:
		if missile.trail.size() > 1:
			draw_polyline(PackedVector2Array(missile.trail), Color("81bbaa88"), 2, true)
		draw_set_transform(missile.p + displacement, missile.angle)
		glow(Vector2(-8, 0), 20, Color("7ef4cc"), 0.5)
		poly([Vector2(12, 0), Vector2(-8, -4), Vector2(-5, 0), Vector2(-8, 4)], Color("e0eee3"))
		draw_set_transform(displacement)
	for shot in world.shots:
		var length = minf(shot.length, shot.travel)
		var tail = shot.p - shot.v.normalized() * length
		var color = shot.get("color", Color("b5f5ff") if shot.kind == "laser" else Color("8df8d4"))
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
		draw_rect(Rect2(particle.p, Vector2.ONE * particle.size), Color(particle.color, minf(1, particle.life * 2)))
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
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.6, 1, 0.85, world.flash))

func ship(id: String, at: Vector2, scale_factor: float, rotation: float, alpha: float = 1.0) -> void:
	var spec: ShipSpec = Catalog.SHIPS[id]
	draw_set_transform(at, rotation, Vector2.ONE * scale_factor)
	for side in [-1, 1]:
		var y = side * 27.0
		glow(Vector2(-107, y), 40, spec.accent, 0.45 * alpha)
		poly([Vector2(-103, y - 5), Vector2(-151 - sin(clock * 34) * 9, y), Vector2(-103, y + 5)], Color(spec.accent, 0.5 * alpha))
		poly([Vector2(-104, y - 2.5), Vector2(-128, y), Vector2(-104, y + 2.5)], Color("e9fff1"))
	draw_texture_rect(spec.art, Rect2(-160, -100, 330, 200), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)

func asteroid(entity: Dictionary) -> void:
	draw_set_transform(entity.p, entity.angle)
	var points: Array = []
	for i in entity.shape.size():
		points.append(Vector2.from_angle(float(i) / entity.shape.size() * TAU) * entity.r * entity.shape[i])
	poly(points, Color("4d5f6b").lerp(Color("c6e2db"), entity.hit * 2), Color("8d9c9f77"))
	for i in 5:
		var at = Vector2(sin(i * 7.3 + entity.shape[0]), cos(i * 9.7)) * entity.r * 0.58
		draw_circle(at, entity.r * (0.10 + (i % 3) * 0.045), Color("12243477"))
		draw_arc(at, entity.r * (0.10 + (i % 3) * 0.045), 0, PI, 16, Color("b5c9c42a"), 1, true)
	var c: Color = Catalog.MINERALS[entity.ore].color
	var r = entity.r
	draw_polyline(PackedVector2Array([Vector2(-0.5, -0.4) * r, Vector2(-0.1, -0.12) * r, Vector2(0.18, -0.3) * r, Vector2(0.4, 0.2) * r]), Color(c, 0.7), maxf(1, r / 22), true)
	draw_line(Vector2(-0.1, -0.12) * r, Vector2(-0.2, 0.45) * r, Color(c, 0.7), maxf(1, r / 22), true)
	draw_set_transform(Vector2.ZERO)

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
	draw_set_transform(entity.p)
	glow(Vector2.ZERO, 240, Color("ee9d69"), 0.25)
	for i in 8:
		draw_set_transform(entity.p, i * TAU / 8 + sin(clock * 0.3) * 0.08)
		poly([Vector2(-21, -86), Vector2(-28, -142), Vector2(-12, -157), Vector2(20, -147), Vector2(26, -89)], Color("263c4c"), Color("8fa2a688"), 1.5)
		draw_rect(Rect2(-10, -136, 20, 8), Color("ba9275"))
	draw_set_transform(entity.p)
	draw_circle(Vector2.ZERO, 98, Color("0d202d"))
	draw_arc(Vector2.ZERO, 98, 0, TAU, 96, Color("667d87"), 12, true)
	for i in 12:
		var angle = clock * 0.3 + i * TAU / 12
		draw_arc(Vector2.ZERO, 78, angle, angle + 0.3, 12, Color("dca36f"), 3, true)
	for i in 3:
		var at = Vector2.from_angle(i * TAU / 3 + clock * 0.35) * 52
		glow(at, 27, Color("ffc080"), 0.9); draw_circle(at, 7, Color("ffd5a1"))
	draw_circle(Vector2.ZERO, 14, Color("d5e9dd"))
	if entity.cooldown < 0.45:
		draw_arc(Vector2.ZERO, 125, 2.0, 4.3, 40, Color("ff657c88"), 3, true)
	if entity.hit > 0: draw_circle(Vector2.ZERO, 91, Color(1, 0.95, 0.7, entity.hit))
	draw_set_transform(Vector2.ZERO)
