class_name CreatureEcology
extends RefCounted

const KINDS = ["manta", "leech", "jelly", "bloom", "eel", "urchin"]
# Shot damage and cadence are budgeted against the existing creature encounters.
const ATTACKS = {
	"manta": {"look":"spore", "color":"d5a4ff", "count":3, "spread":.20, "speed":220.0, "radius":8.0, "damage":8.0, "interval":3.0},
	"leech": {"look":"venom", "color":"ffb675", "count":1, "spread":0.0, "speed":245.0, "radius":9.0, "damage":15.0, "interval":2.7},
	"jelly": {"look":"ring", "color":"87ffd4", "count":1, "spread":0.0, "speed":185.0, "radius":11.0, "damage":14.0, "interval":3.1},
	"bloom": {"look":"seed", "color":"ff9c69", "count":3, "spread":.25, "speed":210.0, "radius":7.0, "damage":8.0, "interval":3.2},
	"eel": {"look":"spark", "color":"8bddff", "count":2, "spread":.11, "speed":285.0, "radius":7.0, "damage":10.0, "interval":3.2},
	"urchin": {"look":"quill", "color":"c5dbff", "count":3, "spread":.30, "speed":275.0, "radius":6.0, "damage":9.0, "interval":3.5},
}
const HABITAT_ATTACKS = ["bloom", "urchin", "jelly", "leech", "manta", "eel"]
const REGION_SPECIES = [
	["urchin", "leech", "manta", "bloom"],
	["eel", "jelly", "urchin", "manta"],
	["manta", "jelly", "leech", "eel", "bloom", "urchin"],
	["leech", "bloom", "urchin", "manta"],
	["jelly", "manta", "bloom", "eel"],
	["eel", "bloom", "urchin", "leech"],
]

static func is_creature(kind: String) -> bool:
	return ATTACKS.has(kind)

static func population(galaxy: int) -> Array:
	var habitat: Array = REGION_SPECIES[galaxy % REGION_SPECIES.size()]
	var shift := int(galaxy / REGION_SPECIES.size()) % habitat.size()
	return [habitat[shift], habitat[(shift + 1) % habitat.size()], habitat[(shift + 2) % habitat.size()]]

static func attack_for(entity: Dictionary) -> Dictionary:
	if entity.has("species"):
		return ATTACKS[HABITAT_ATTACKS[posmod(int(entity.species), HABITAT_ATTACKS.size())]]
	return ATTACKS[entity.kind]

static func attack(world, entity: Dictionary) -> void:
	var spec := attack_for(entity)
	var scale := float(entity.get("expedition_attack", 1.0))
	entity.cooldown = spec.interval / scale
	var origin: Vector2 = entity.p + Vector2(-entity.r, 0)
	var aim: float = (world.player - origin).angle()
	for i in int(spec.count):
		if world.enemy_shots.size() >= 160:
			break
		var angle := aim + (i - (int(spec.count) - 1) * .5) * float(spec.spread)
		var velocity := Vector2.from_angle(angle) * float(spec.speed) * sqrt(scale)
		world.enemy_shots.append({
			"p": origin, "v": velocity, "organic_v": velocity,
			"r": spec.radius, "damage": spec.damage * Campaign.damage_scale(world.run.galaxy, world.run.stage),
			"life": 7.0, "delay": .24, "dead": false, "owner": entity.id,
			"organic": spec.look, "color": Color(spec.color), "organic_age": 0.0,
			"organic_phase": float(entity.phase) + i * 1.6,
		})

static func steer(shot: Dictionary, dt: float) -> void:
	shot.organic_age += dt
	var original: Vector2 = shot.organic_v
	var sway := 27.0 if shot.organic == "spore" else 18.0 if shot.organic == "spark" else 0.0
	shot.v = original + original.normalized().orthogonal() * sin(shot.organic_age * 9.0 + shot.organic_phase) * sway

static func draw_shot(painter, shot: Dictionary) -> void:
	var color: Color = shot.color
	var radius: float = shot.r
	var time: float = shot.organic_age
	painter.draw_set_transform(shot.p, shot.v.angle())
	painter.glow(Vector2.ZERO, clampf(radius * 2.9, 17.0, 36.0), color, .53)
	if shot.delay > 0:
		painter.draw_arc(Vector2.ZERO, radius + 7.0 * shot.delay / .24, 0, TAU, 16, Color(color, .7), 2, true)
	else:
		match shot.organic:
			"spore":
				painter.draw_circle(Vector2.ZERO, radius, color.darkened(.42), true, -1, true)
				for i in 3:
					var spot := Vector2.from_angle(i * TAU / 3.0 + time * 3.0) * radius * .49
					painter.draw_circle(spot, radius * .25, color.lightened(.38), true, -1, true)
			"seed":
				var point := Vector2.from_angle(time * 5.0) * radius
				painter.poly([point, point.orthogonal()*.75, -point, -point.orthogonal()*.75], color)
				painter.draw_circle(Vector2.ZERO, radius*.38, color.lightened(.6), true, -1, true)
			"venom":
				painter.poly([Vector2(-radius*1.8,0), Vector2(0,-radius*.83), Vector2(radius,0), Vector2(0,radius*.83)], color)
				painter.draw_circle(Vector2(radius*.12,0), radius*.42, color.lightened(.65), true, -1, true)
			"ring":
				painter.draw_arc(Vector2.ZERO, radius * (.83+.16*sin(time*12.0)), 0, TAU, 24, color, 3.0, true)
				painter.draw_arc(Vector2.ZERO, radius * .52, 0, TAU, 16, Color(color,.58), 1.4, true)
			"spark":
				var points := PackedVector2Array([Vector2(-13,-3), Vector2(-6,4), Vector2(0,-4), Vector2(radius,2)])
				painter.draw_polyline(points, color, 5.0, true)
				painter.draw_polyline(points, color.lightened(.6), 1.5, true)
			"quill":
				painter.poly([Vector2(radius,0), Vector2(-radius,-4), Vector2(-radius*.4,0), Vector2(-radius,4)], color)
	painter.draw_set_transform(Vector2.ZERO)
