class_name CreatureMotion
extends RefCounted

const COLUMNS := 11
const ROWS := 5
const PROFILES := {
	"ray": Vector3(3.7, 5.0, 9.0),
	"crawler": Vector3(5.1, 8.0, 3.0),
	"bell": Vector3(3.0, 6.0, 7.5),
	"petal": Vector3(4.2, 4.0, 8.0),
	"eel": Vector3(5.2, 12.0, 2.5),
	"urchin": Vector3(3.4, 1.7, 6.0),
}
# Beat rate, spine bend, fin or leg stroke, and body contraction for each surface creature.
const SURFACE_PROFILES := [
	Vector4(6.2, 8.0, 16.0, .030), # Obsidian beetle
	Vector4(4.2, 8.5, 29.0, .025), # Glacier ray
	Vector4(3.7, 13.0, 18.0, .090), # Mycelium jelly
	Vector4(5.0, 10.0, 28.0, .030), # Dune ray
	Vector4(4.0, 13.0, 24.0, .035), # Leviathan ray
	Vector4(4.6, 20.0, 10.0, .040), # Tidal eel
]

static var uvs := make_uvs()
static var triangles := make_triangles()

static func make_uvs() -> PackedVector2Array:
	var result := PackedVector2Array()
	for column in COLUMNS:
		for row in ROWS:
			result.append(Vector2(float(column) / (COLUMNS - 1), float(row) / (ROWS - 1)))
	return result

static func make_triangles() -> PackedInt32Array:
	var result := PackedInt32Array()
	for column in COLUMNS - 1:
		for row in ROWS - 1:
			var a := column * ROWS + row
			var b := a + ROWS
			result.append_array([a, b, a + 1, b, b + 1, a + 1])
	return result

static func pose(style: String, time: float, phase: float, extent: Vector2, face_left: bool) -> PackedVector2Array:
	var profile: Vector3 = PROFILES[style]
	var beat := time * profile.x + phase
	var pulse := sin(beat)
	var points := PackedVector2Array()
	for uv in uvs:
		var along := uv.x if face_left else 1.0 - uv.x
		var local := (uv - Vector2.ONE * 0.5) * extent
		var tail_wave := sin(beat - along * 5.0) * along * along
		var fin_wave := sin(beat - along * 3.5) * pow(absf(uv.y * 2.0 - 1.0), 2.0)
		local.y += tail_wave * profile.y + signf(local.y) * fin_wave * profile.z
		if style in ["bell", "urchin", "petal"]:
			local *= Vector2(1.0 + pulse * .045, 1.0 + pulse * .075)
		points.append(local)
	return points

static func surface_pose(species: int, time: float, phase: float, extent: Vector2) -> PackedVector2Array:
	var profile: Vector4 = SURFACE_PROFILES[species]
	var beat := time * profile.x + phase
	var stretch := Vector2(1.0 + cos(beat) * profile.w, 1.0 + sin(beat) * profile.w)
	var points := PackedVector2Array()
	for uv in uvs:
		var local := (uv - Vector2.ONE * .5) * extent
		var spine := smoothstep(.06, .94, uv.x)
		local.y += sin(beat - uv.x * 6.3) * spine * profile.y
		if species == 0:
			var legs := maxf(0.0, uv.y - .46) * 1.85
			var step := beat - uv.x * 10.0
			local += Vector2(sin(step) * 9.0, cos(step) * profile.z) * legs
		else:
			var wing := smoothstep(.04, .35, uv.x) * (1.0 - smoothstep(.65, 1.0, uv.x))
			local.y += (uv.y * 2.0 - 1.0) * cos(beat - uv.x * 3.8) * wing * profile.z
		points.append(local * stretch)
	return points

static func draw_surface(painter, entity: Dictionary, texture: Texture2D, tint: Color) -> void:
	var points := surface_pose(int(entity.species), float(entity.age), float(entity.phase), Vector2(100,75))
	draw_mesh(painter, entity, texture, points, tint, null, 1.0)

static func draw(painter, entity: Dictionary, texture: Texture2D, style: String, extent: Vector2, tint: Color,
		face_left := true, emission: Texture2D = null, pulse := 1.0) -> void:
	var points := pose(style, float(entity.age), float(entity.phase), extent, face_left)
	draw_mesh(painter, entity, texture, points, tint, emission, pulse)

static func draw_mesh(painter, entity: Dictionary, texture: Texture2D, points: PackedVector2Array,
		tint: Color, emission: Texture2D, pulse: float) -> void:
	var age := float(entity.age)
	var phase := float(entity.phase)
	var drift := Vector2(sin(age * 2.2 + phase) * 2.0, sin(age * 2.8 + phase) * 4.0)
	painter.draw_set_transform(entity.p + drift, sin(age * 1.9 + phase) * .085)
	var colors := PackedColorArray()
	colors.resize(points.size())
	colors.fill(tint)
	RenderingServer.canvas_item_add_triangle_array(painter.get_canvas_item(), triangles, points, colors, uvs,
		PackedInt32Array(), PackedFloat32Array(), texture.get_rid())
	if emission != null:
		colors.fill(Color(1, 1, 1, pulse))
		RenderingServer.canvas_item_add_triangle_array(painter.get_canvas_item(), triangles, points, colors, uvs,
			PackedInt32Array(), PackedFloat32Array(), emission.get_rid())
	painter.draw_set_transform(Vector2.ZERO)
