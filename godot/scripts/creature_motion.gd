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

static func draw(painter, entity: Dictionary, texture: Texture2D, style: String, extent: Vector2, tint: Color,
		face_left := true, emission: Texture2D = null, pulse := 1.0) -> void:
	var age := float(entity.age)
	var phase := float(entity.phase)
	var drift := Vector2(sin(age * 2.2 + phase) * 2.0, sin(age * 2.8 + phase) * 4.0)
	var points := pose(style, age, phase, extent, face_left)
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
