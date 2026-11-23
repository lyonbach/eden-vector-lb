class_name OrbitScenery
extends RefCounted

const LANDMARKS = ["ice_moon", "amber_giant", "ring_world"]
const PATHS = {
	"ice_moon": "res://assets/revision196/orbit/ice_moon_v1.webp",
	"amber_giant": "res://assets/revision196/orbit/amber_giant_v1.webp",
	"ring_world": "res://assets/backgrounds/parallax/ring-world-v1.png",
}
static var textures: Dictionary = {}

# A continuous course coordinate sends each landmark across several stages.
# The next landmark enters only when the preceding one has left the screen.
static func landmark(galaxy: int, progress: float, size: Vector2) -> Dictionary:
	var travel := progress * 3.0 + .11
	var index := floori(travel)
	var fraction := fposmod(travel, 1.0)
	var kind: String = LANDMARKS[posmod(galaxy * 2 + index, LANDMARKS.size())]
	var width := size.y * (.34 if kind == "ice_moon" else .47)
	var extent := Vector2(width, width * (.667 if kind == "ring_world" else 1.0))
	var margin := width * .64 + 24.0
	var at := Vector2(lerpf(size.x + margin, -margin, fraction), size.y * (.31 if index % 2 == 0 else .65))
	return {"kind":kind, "at":at, "size":extent}

static func draw(painter, size: Vector2, galaxy: int, progress: float, elapsed: float, tint: Color, course_kind: String) -> void:
	if course_kind not in ["wreck", "dyson"]:
		var object := landmark(galaxy, progress, size)
		var kind: String = object.kind
		if not textures.has(kind):
			textures[kind] = load(PATHS[kind])
		var extent: Vector2 = object.size
		var at: Vector2 = object.at + painter.depth.offset(1) * .53
		var color := Color(.61,.68,.74,.82).lerp(Color(tint.lightened(.35),.82),.20)
		painter.draw_texture_rect(textures[kind], Rect2(at - extent*.5, extent), false, color)
	if galaxy % 6 in [0, 3, 5]:
		draw_belt(painter, size, elapsed, galaxy, tint)

static func draw_belt(painter, size: Vector2, elapsed: float, galaxy: int, tint: Color) -> void:
	# Small fragments travel in off-center lanes; darker and slower than flight hazards.
	var band := .70 if galaxy % 2 == 0 else .25
	for i in 13:
		var origin := Vector2(fposmod(.21 + i * .38197, 1.0), band + sin(i * 4.7) * .049)
		var radius := size.y * (.009 + .004 * float(i % 3))
		var at: Vector2 = painter.depth.object_position(origin, 1, size, elapsed, .010, radius + 12)
		painter.draw_set_transform(at, sin(elapsed*.16+i)*.29)
		var cell: Rect2 = painter.ROCK_REGIONS[(i + galaxy) % 8]
		var color := Color(.39,.45,.54,.56).lerp(Color(tint,.56),.23)
		painter.draw_texture_rect_region(painter.ROCK_ATLAS, Rect2(-Vector2.ONE*radius,Vector2.ONE*radius*2), cell, color)
	painter.draw_set_transform(Vector2.ZERO)
