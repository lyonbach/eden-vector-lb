class_name ExpeditionArt
extends RefCounted

const ATLASES = [
	"res://assets/backgrounds/expeditions/surface-a-v1.jpg", "res://assets/backgrounds/expeditions/surface-b-v1.jpg",
	"res://assets/backgrounds/expeditions/cave-a-v1.jpg", "res://assets/backgrounds/expeditions/cave-b-v1.jpg",
]
const CAVE_STRIP = [0, 1, 3, 4, 2, 5]
const SECTION_LENGTH := 1540.0
const SEAM_HALF_WIDTH := 106.0
const COLUMN_SPACING := 20.0
const CAVE_IMAGE_ROWS := [0.0, .32, .69, 1.0]
const CAVE_LIGHT := [.61, .80, .82, .59]
const SURFACE_LIGHT := [.78, .78, .80, .66, .62]
static var last_atlas := -1
static var texture: Texture2D

static func art_slot(cave: bool, index: int) -> Vector2i:
	var strip = CAVE_STRIP[index] if cave else index
	return Vector2i((2 if cave else 0) + strip / 3, strip % 3)

static func background(painter) -> void:
	var world = painter.world
	if not ExpeditionLog.active(world.run) or world.run.exploration.activity.type not in ["surface", "cave"]:
		return
	var profile = ExpeditionBiomes.for_world(world)
	var size: Vector2 = world.bounds()
	var slot = art_slot(profile.cave, profile.index)
	if last_atlas != slot.x or texture == null:
		texture = load(ATLASES[slot.x])
		last_atlas = slot.x

	# The photograph and the collision surface advance by the same world distance.
	var travel = ExpeditionFlight.terrain_travel(world, profile)
	var origin = travel + float(posmod(profile.seed, 420)) + 260.0
	var strip_height = texture.get_height() / 3.0
	var region = Rect2(0, slot.y * strip_height + 2, texture.get_width(), strip_height - 4)
	var first = floori(origin / SECTION_LENGTH)
	var last = floori((origin + size.x + SEAM_HALF_WIDTH) / SECTION_LENGTH)
	for section in range(first, last + 1):
		var seam = section * SECTION_LENGTH - origin
		var overlap = Vector2(maxf(0, seam - SEAM_HALF_WIDTH), minf(size.x, seam + SEAM_HALF_WIDTH))
		if overlap.y > overlap.x:
			draw_strip(painter, profile, region, size, origin, section - 1, overlap)
			draw_strip(painter, profile, region, size, origin, section, overlap, true)
		var body = Vector2(maxf(0, seam + SEAM_HALF_WIDTH), minf(size.x, seam + SECTION_LENGTH - SEAM_HALF_WIDTH))
		if body.y > body.x:
			draw_strip(painter, profile, region, size, origin, section, body)
	draw_terrain_edges(painter, profile, size.x, travel)

static func section_anchor(seed: int, section: int) -> float:
	# Adjacent sections meet on the same part of the image. Seeded framing
	# varies the landmarks that pass through the scene without changing gameplay.
	var inset = lerpf(.10, .27, float(posmod(hash(Vector2i(posmod(seed, 1000003), section)), 257)) / 256.0)
	return inset if posmod(section, 2) == 0 else 1.0 - inset

static func draw_strip(painter, profile: Dictionary, region: Rect2, size: Vector2,
		origin: float, section: int, span: Vector2, blend_in: bool = false) -> void:
	var world = painter.world
	var light_levels = CAVE_LIGHT if profile.cave else SURFACE_LIGHT
	var row_count: int = light_levels.size()
	var left_u = section_anchor(profile.seed, section)
	var right_u = section_anchor(profile.seed, section + 1)
	var atlas_size = texture.get_size()
	var segment_start = section * SECTION_LENGTH
	var rect = ViewportLayout.flight_rect(world.get_viewport())
	var travel = ExpeditionFlight.terrain_travel(world, profile)
	var legacy = not world.run.exploration.activity.has("min_duration")
	var columns = maxi(1, ceili((span.y - span.x) / COLUMN_SPACING))
	var points = PackedVector2Array()
	var indices = PackedInt32Array()
	var uvs = PackedVector2Array()
	var colors = PackedColorArray()
	var vertex_count = (columns + 1) * row_count
	points.resize(vertex_count)
	uvs.resize(vertex_count)
	colors.resize(vertex_count)
	indices.resize(columns * (row_count - 1) * 6)

	for column in range(columns + 1):
		var x = lerpf(span.x, span.y, float(column) / columns)
		var local_x = x + origin - segment_start
		var u = lerpf(left_u, right_u, local_x / SECTION_LENGTH)
		var opacity = smoothstep(-SEAM_HALF_WIDTH, SEAM_HALF_WIDTH, local_x) if blend_in else 1.0
		var rows = [0.0]
		if profile.cave:
			var gap = ExpeditionFlight.corridor_at(profile, rect, travel + x, legacy)
			rows.append(clampf(gap.x, 0, size.y))
			rows.append(clampf(gap.y, 0, size.y))
		else:
			var floor_y = ExpeditionFlight.floor_at(profile, rect, travel + x, legacy)
			floor_y = clampf(floor_y, 0, size.y)
			rows.append(maxf(0, floor_y - 8.0))
			rows.append(floor_y)
			rows.append(minf(floor_y + 26.0, size.y))
		rows.append(size.y)
		for row in row_count:
			var index = column * row_count + row
			points[index] = Vector2(x, rows[row])
			# The surface panorama keeps its original vertical perspective.
			# Only the shading follows the near-ground collision surface.
			var v = CAVE_IMAGE_ROWS[row] if profile.cave else float(rows[row]) / size.y
			uvs[index] = (region.position + Vector2(u, v) * region.size) / atlas_size
			var light: float = light_levels[row]
			colors[index] = Color(light, light, light, opacity)
			if column < columns and row < row_count - 1:
				var next_column = index + row_count
				var triangle = (column * (row_count - 1) + row) * 6
				indices[triangle] = index
				indices[triangle + 1] = next_column
				indices[triangle + 2] = index + 1
				indices[triangle + 3] = next_column
				indices[triangle + 4] = next_column + 1
				indices[triangle + 5] = index + 1

	RenderingServer.canvas_item_add_triangle_array(painter.get_canvas_item(), indices, points, colors, uvs,
		PackedInt32Array(), PackedFloat32Array(), texture.get_rid())

static func draw_terrain_edges(painter, profile: Dictionary, width: float, travel: float) -> void:
	var world = painter.world
	var rect = ViewportLayout.flight_rect(world.get_viewport())
	var legacy = not world.run.exploration.activity.has("min_duration")
	var columns = maxi(1, ceili(width / 12.0))
	var floor_edge = PackedVector2Array()
	var ceiling_edge = PackedVector2Array()
	for i in range(columns + 1):
		var x = width * i / columns
		if profile.cave:
			var gap = ExpeditionFlight.corridor_at(profile, rect, travel + x, legacy)
			ceiling_edge.append(Vector2(x, gap.x))
			floor_edge.append(Vector2(x, gap.y))
		else:
			floor_edge.append(Vector2(x, ExpeditionFlight.floor_at(profile, rect, travel + x, legacy)))
	var light_color: Color = profile.light.lerp(profile.accent, .24)
	var rock_shadow: Color = profile.sky.darkened(.50)
	if profile.cave:
		draw_rock_lip(painter, ceiling_edge, -20.0, light_color, rock_shadow)
	draw_rock_lip(painter, floor_edge, 23.0, light_color, rock_shadow)

static func draw_rock_lip(painter, edge: PackedVector2Array, depth: float, light_color: Color, rock_shadow: Color) -> void:
	# Shade only the rock side. Draw this after the atlas seams have blended.
	var points = PackedVector2Array()
	var colors = PackedColorArray()
	var indices = PackedInt32Array()
	var inner_color = Color(rock_shadow, .54)
	var outer_color = Color(rock_shadow, 0.0)
	for i in edge.size():
		points.append(edge[i])
		points.append(edge[i] + Vector2(0, depth))
		colors.append(inner_color)
		colors.append(outer_color)
		if i > 0:
			var a = (i - 1) * 2
			indices.append_array([a, a + 2, a + 1, a + 2, a + 3, a + 1])
	RenderingServer.canvas_item_add_triangle_array(painter.get_canvas_item(), indices, points, colors,
		PackedVector2Array(), PackedInt32Array(), PackedFloat32Array())
	painter.draw_polyline(edge, Color(rock_shadow, .86), 5.0, true)
	painter.draw_polyline(edge, Color(light_color, .72), 2.0, true)

static func objectives(a) -> void:
	var w=a.world
	if ExpeditionLog.active(w.run):
		if w.run.exploration.activity.type in ["probe","rescue"]:
			a.ship("aegis",w.mission.p,.24,0,.6 if w.mission.failed else 1)
			a.draw_arc(w.mission.p,38,0,TAU,40,Color("c5a6ff"),2,true)
			if w.run.exploration.activity.type=="rescue":
				for arc in 4:a.draw_arc(w.mission.p,120,arc*TAU/4,arc*TAU/4+1.1,22,Color("79edcb55"),1.5,true)
			if w.run.exploration.activity.type=="rescue":a.draw_arc(w.mission.p,44,-PI*.5,-PI*.5+maxf(.01,TAU*w.mission.progress/5),40,Color("79edcb"),3,true)
			var hp=float(w.mission.get("hp",100))/100
			a.draw_line(w.mission.p+Vector2(-30,45),w.mission.p+Vector2(-30+60*hp,45),Color("79edcb"),3,true)
		else:
			for node in w.mission.get("nodes",[]):
				a.glow(node.p,50,Color("c4a1ff"),.35)
				a.draw_arc(node.p,34,a.clock,a.clock+TAU*.8,32,Color("d7c4ff"),2,true)
				a.poly([node.p+Vector2(-8,0),node.p+Vector2(0,-14),node.p+Vector2(8,0),node.p+Vector2(0,14)],Color("d6c2ff"))
			if not w.mission.nodes.is_empty():
				var target:Vector2=w.mission.nodes[0].p
				var delta=target-w.player
				if delta.length()>100:
					var tip=w.player+delta.normalized()*82
					var side=delta.normalized().orthogonal()*7
					a.poly([tip+delta.normalized()*8,tip-delta.normalized()*7+side,tip-delta.normalized()*7-side],Color("d7c4ffaa"))
	if not w.run.exploration.passenger.is_empty():
		var at=ExpeditionFlight.companion(w)
		a.ship(str(w.run.exploration.passenger.ship),at,.22,w.bank*.5)
		a.draw_line(at+Vector2(-20,27),at+Vector2(-20+40*w.run.exploration.passenger.hp/100,27),Color("79edcb"),3)
	var id=w.run.exploration.active_gear
	if id=="wingmate":a.ship("kestrel",w.player+Vector2(-35,-50+sin(a.clock*3)*5),.12,0)
	elif id=="lattice" and w.lattice_cooldown<=0:a.draw_arc(w.player,44,-PI*.7,PI*.7,48,Color("a6b8ff66"),2,true)
	elif id=="repulsor":a.draw_arc(w.player,50,-PI*.6,PI*.6,32,Color("8ecaff55"),2,true)
	elif id=="prism":
		for side in [-1,1]:a.poly([w.player+Vector2(8,side*27),w.player+Vector2(22,side*35),w.player+Vector2(0,side*38)],Color("c9b8ff"))
