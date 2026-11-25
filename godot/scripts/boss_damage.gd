class_name BossDamage
extends RefCounted

const HULL := Rect2(-180, -130, 360, 260)
const THRESHOLDS := [.72, .36, 0.0]
static var cache: Dictionary = {}

static func rotation(entity: Dictionary) -> float:
	return sin(entity.age * .7) * .10 if int(entity.get("archetype", 0)) % 10 in [1, 2] else 0.0

static func sites(identity: int) -> Array:
	if cache.has(identity):
		return cache[identity]
	var art := BossRoster.ship_art(identity)
	var image := art.get_image()
	if image.is_compressed(): image.decompress()
	var sites_on_hull: Array = []
	for i in 3:
		var side := -1 if (i + identity) % 2 == 0 else 1
		var fraction: float = [.41, .64, .29][i]
		var x := roundi((fraction + posmod(identity * 7 + i, 7) * .009) * (image.get_width()-1))
		var h := image.get_height()
		var y := h/2
		for step in h:
			var row := step if side < 0 else h-1-step
			if image.get_pixel(x, row).a > .76:
				y = clampi(row - side * roundi(h*.036), 0, h-1)
				break
		var uv := Vector2(x,y)/Vector2(image.get_size())
		sites_on_hull.append({"local":HULL.position + uv*HULL.size, "side":side, "uv":uv})
	if cache.size() >= 6:
		cache.erase(cache.keys()[0])
	cache[identity] = sites_on_hull
	return sites_on_hull

static func severity(health: float) -> int:
	if health <= THRESHOLDS[2]: return 3
	if health <= THRESHOLDS[1]: return 2
	if health <= THRESHOLDS[0]: return 1
	return 0

static func shed(world, entity: Dictionary, previous: float) -> void:
	var max_hp := maxf(1.0, entity.max_hp)
	var start := maxi(severity(previous/max_hp), int(entity.get("plating_damage", 0)))
	var count := severity(entity.hp/max_hp)
	if count <= start: return
	entity.plating_damage = count
	var identity := int(entity.get("identity", world.run.galaxy))
	var data := sites(identity)
	for i in range(start, count):
		var site: Dictionary = data[i]
		var at: Vector2 = entity.p + Vector2(site.local).rotated(rotation(entity))
		world.burst(at, Color("ffc37c"), 9, 142)
		for n in 3:
			if world.particles.size() >= 450: break
			var life: float = world.fx.randf_range(.55, 1.05)
			var plate: float = world.fx.randf_range(10.0, 21.0)
			world.particles.append({"p":at, "v":Vector2(world.fx.randf_range(22,132),site.side*world.fx.randf_range(60,145)),
				"life":life,"total":life,"boss_plate":true,"identity":identity,"uv":site.uv,
				"angle":world.fx.randf_range(-1.0,1.0),"spin":world.fx.randf_range(-5.0,5.0),"size":plate})

static func draw_plate(painter, particle: Dictionary, opacity: float) -> void:
	var art := BossRoster.ship_art(particle.identity)
	var size: Vector2 = art.get_size()
	var source := size * Vector2(.063, .064)
	var plate := Vector2(particle.size, particle.size*.66)
	painter.draw_set_transform(particle.p, particle.angle)
	painter.draw_texture_rect_region(art, Rect2(-plate*.5,plate), Rect2(Vector2(particle.uv)*size-source*.5,source), Color(1,.88,.77,opacity))
	painter.draw_set_transform(Vector2.ZERO)

static func draw(painter, entity: Dictionary, identity: int) -> void:
	var hp := maxf(1.0, float(entity.get("max_hp", 1.0)))
	var count := severity(float(entity.get("hp", hp))/hp)
	if count > 0:
		var sites_on_hull := sites(identity)
		for i in count:
			var at: Vector2 = sites_on_hull[i].local
			var drift := .65 if entity.get("retreating", false) else .36
			for n in 3:
				var phase := fposmod(painter.clock * drift + n / 3.0 + i * .24, 1.0)
				var plume := at + Vector2(phase * 67, sin(phase*4+i)*11)
				painter.glow(plume, 17+phase*29, Color("526474"), (1-phase)*.36)
			painter.glow(at, 32, Color("170e11"), .92)
			var flicker := .48 + sin(painter.clock*21 + i*9) * .26
			painter.glow(at + Vector2(-3, 1), 15, Color("ff7234"), flicker)
			painter.draw_circle(at + Vector2(-4,0), 2.5, Color(.99,.73,.40,flicker), true, -1, true)
	if entity.hit > 0 and entity.has("impact_normal") and not entity.get("retreating", false):
		var direction := Vector2(entity.impact_normal).rotated(-rotation(entity))
		var point := direction * Vector2(126, 56)
		var alpha := smoothstep(0.0, FlightWorld.TARGET_HIT_DURATION, float(entity.hit))
		painter.glow(point, 36, Color("ffd491"), .70*alpha)
		painter.draw_circle(point, 3.8*alpha, Color(1,.92,.73,alpha), true, -1, true)
