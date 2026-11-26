class_name ExpeditionArt
extends RefCounted

const ATLASES = [
	"res://assets/backgrounds/expeditions/surface-a-v1.jpg", "res://assets/backgrounds/expeditions/surface-b-v1.jpg",
	"res://assets/backgrounds/expeditions/cave-a-v1.jpg", "res://assets/backgrounds/expeditions/cave-b-v1.jpg",
]
const CAVE_STRIP = [0, 1, 3, 4, 2, 5]
const SECTION_LENGTH := 1540.0
const SEAM_HALF_WIDTH := 106.0
const SURFACE_MID_SPEED := .53
const TERRAIN_SPACING := 12.0
const TERRAIN_REPEAT := 920.0
const TERRAIN_BLEND := 90.0
const LAMP_NOSE := 32.0
const LAMP_REACH := 790.0
const CAVE_BACK_AMBIENT := .24
const CAVE_BACK_LAMP := .34
const CAVE_NEAR_AMBIENT := .39
const CAVE_NEAR_LAMP := .94
# UV windows stay inside the solid rock, ice, sand or roots of each panorama.
const SURFACE_MATERIALS := [
	Rect2(.08, .66, .84, .33), Rect2(.48, .67, .50, .32), Rect2(.55, .71, .43, .28),
	Rect2(.25, .70, .72, .29), Rect2(.50, .70, .48, .29), Rect2(.43, .73, .55, .26),
]
const CAVE_FLOOR_MATERIAL := Rect2(.04, .68, .92, .31)
const CAVE_CEILING_MATERIAL := Rect2(.04, .01, .92, .29)
static var last_atlas := -1
static var texture: Texture2D
const SURFACE_NAMES = ["obsidian", "glacier", "mycelium", "dunes", "leviathan", "tidal"]
const TERRAIN_BALANCE = [Color(1,.87,.72),Color.WHITE,Color(.94,1,.92),Color(1,.82,.56),Color(.90,1,.97),Color(.86,.93,1)]
static var mid_terrain: Texture2D
static var surface_ground: Texture2D
static var surface_tints: Array[Color] = []
static var surface_index := -1
static var surface_scenes: Array[Texture2D] = []

static func prepare(profile: Dictionary) -> void:
	var slot = art_slot(profile.cave, profile.index)
	if last_atlas != slot.x or texture == null:
		texture = load(ATLASES[slot.x])
		last_atlas = slot.x
	if profile.cave:
		surface_scenes.clear(); surface_tints.clear(); mid_terrain=null; surface_ground=null; surface_index = -1
	elif surface_index != profile.index or surface_scenes.size() != 2:
		surface_scenes.clear()
		for variant in 2:
			surface_scenes.append(load("res://assets/revision190/surfaces/%s_%d_v2.jpg" % [SURFACE_NAMES[profile.index], variant]))
		mid_terrain=load("res://assets/revision192/surfaces/%s_mid_v1.webp"%SURFACE_NAMES[profile.index])
		surface_ground=load("res://assets/revision198/terrain/%s.webp"%SURFACE_NAMES[profile.index])
		prepare_surface_tints(slot, profile.index)
		surface_index = profile.index

# Sample only at mission preparation; drawing never reads pixels or loads an image.
static func sample_land_color(image: Image, region: Rect2) -> Color:
	if image.is_compressed(): image.decompress()
	var total=Vector3.ZERO
	var count=0
	for y in 12:
		for x in 24:
			var uv=region.position+Vector2((x+.5)/24.0,(y+.5)/12.0)*region.size
			var pixel=image.get_pixel(clampi(int(uv.x*image.get_width()),0,image.get_width()-1),clampi(int(uv.y*image.get_height()),0,image.get_height()-1))
			if pixel.a<.95: continue
			total+=Vector3(pixel.r,pixel.g,pixel.b);count+=1
	var mean=total/maxi(1,count)
	return Color(mean.x,mean.y,mean.z)

static func prepare_surface_tints(slot: Vector2i, index: int) -> void:
	surface_tints.clear()
	var inset=2.0/texture.get_height()
	var region=Rect2(0,slot.y/3.0+inset,1,1.0/3.0-inset*2)
	var atlas_image=texture.get_image()
	var ground=sample_land_color(atlas_image,texture_region(region,SURFACE_MATERIALS[index]))
	var terrain=sample_land_color(mid_terrain.get_image(),Rect2(0,.46,1,.36))
	for variant in 3:
		var backdrop=surface_scenes[variant].get_image() if variant<2 else atlas_image
		var backdrop_region=Rect2(0,0,1,1) if variant<2 else region
		var horizon=sample_land_color(backdrop,texture_region(backdrop_region,Rect2(.08,.50,.84,.30)))
		var target=horizon.lerp(ground,.28)*.76
		var balance=Color(clampf(target.r/maxf(.04,terrain.r),.48,1.08),clampf(target.g/maxf(.04,terrain.g),.48,1.08),clampf(target.b/maxf(.04,terrain.b),.48,1.08))
		var tint=Color(.82,.82,.82).lerp(balance,.75)*TERRAIN_BALANCE[index]
		tint.a=1.0
		surface_tints.append(tint)

static func surface_scene(profile: Dictionary, section: int, legacy_region: Rect2) -> Dictionary:
	var variant = posmod(section + posmod(profile.seed, 3), 3)
	return {"texture":texture if variant == 2 else surface_scenes[variant],
		"region":legacy_region if variant == 2 else Rect2(0,0,1,1),
		"mirror":posmod(hash(Vector2i(profile.seed,section)),2)==1}


static func art_slot(cave: bool, index: int) -> Vector2i:
	var strip = CAVE_STRIP[index] if cave else index
	return Vector2i((2 if cave else 0) + strip / 3, strip % 3)

static func background(painter) -> void:
	var world = painter.world
	if world.run.exploration.activity.get("type") not in ["surface", "cave"]:
		return
	var profile = ExpeditionBiomes.for_world(world)
	var size: Vector2 = world.bounds()
	var slot = art_slot(profile.cave, profile.index)
	prepare(profile)

	var travel = ExpeditionFlight.terrain_travel(world, profile)
	var inset = 2.0 / texture.get_height()
	var atlas_region = Rect2(0, slot.y / 3.0 + inset, 1.0, 1.0 / 3.0 - inset * 2.0)
	draw_panorama(painter, size, atlas_region, profile, travel)
	if profile.cave:
		draw_lamp_haze(painter, cave_lamp(world.player, world.bank))
	else:
		draw_air_drift(painter, size, profile, travel)
	draw_terrain(painter, size, atlas_region, profile, travel)

static func texture_region(atlas_region: Rect2, window: Rect2) -> Rect2:
	return Rect2(atlas_region.position + window.position * atlas_region.size, window.size * atlas_region.size)

static func draw_panorama(painter, size: Vector2, region: Rect2, profile: Dictionary, travel: float) -> void:
	if not profile.cave:
		draw_surface_depth(painter,size,region,profile,travel)
		return
	var scroll_rate = .46 if profile.cave else .40
	var backdrop_travel = travel * scroll_rate if painter.parallax_enabled else travel
	var origin = backdrop_travel + float(posmod(profile.seed, 420)) + 260.0
	for strip in scroll_strips(size.x, origin, SECTION_LENGTH, SEAM_HALF_WIDTH):
		draw_panorama_strip(painter, size.y, region, profile, strip)

# A planet and its sky are one stable distant view for the whole mission.
# Only opaque cutout terrain moves in front: no full-photo dissolves or sky swaps.
static func surface_backdrop(profile: Dictionary, region: Rect2) -> Dictionary:
	var source=surface_scene(profile,0,region)
	return {"texture":source.texture,"region":source.region,"tint":surface_tints[posmod(profile.seed,3)]}

static func surface_terrain_size(size: Vector2) -> Vector2:
	# Height-based framing keeps the new foothills low on wide phone screens too.
	var height=size.y*.76
	return Vector2(height*3.0,height)

static func terrain_tiles(width: float,origin: float,tile_width: float) -> Array[Dictionary]:
	var tiles:Array[Dictionary]=[]
	var first=floori(origin/tile_width)-1
	var last=ceili((origin+width)/tile_width)+1
	for index in range(first,last+1):
		tiles.append({"x":index*tile_width-origin,"mirror":posmod(index,2)==1})
	return tiles

static func surface_window(travel: float, duration_distance: float, depth_x: float) -> Rect2:
	# Keep the complete composition legible, but travel far enough to reveal new detail.
	var fraction := clampf(travel / maxf(1.0, duration_distance), 0.0, 1.0)
	var left := clampf(.018 + fraction * .171 + depth_x * .00055, .008, .212)
	return Rect2(left, .012, .78, .976)

static func draw_surface_depth(painter,size: Vector2,region: Rect2,profile: Dictionary,travel: float) -> void:
	var source=surface_backdrop(profile,region)
	var world = painter.world
	var activity: Dictionary = world.run.exploration.activity
	var distance := float(activity.get("duration", 124.0)) * (float(profile.speed) if activity.has("min_duration") else 150.0)
	var window := surface_window(travel, distance, painter.depth.offset(0).x if painter.parallax_enabled else 0.0)
	var sky_uv=texture_region(source.region,window)
	var sky_texture:Texture2D=source.texture
	painter.draw_texture_rect_region(sky_texture,Rect2(Vector2.ZERO,size),Rect2(sky_uv.position*sky_texture.get_size(),sky_uv.size*sky_texture.get_size()),Color(.76,.76,.76))
	var terrain_size=surface_terrain_size(size)
	var width=terrain_size.x
	var height=terrain_size.y
	var depth_offset:Vector2=painter.depth.offset(1) if painter.parallax_enabled else Vector2.ZERO
	var origin=travel*(SURFACE_MID_SPEED if painter.parallax_enabled else 1.0)+float(posmod(profile.seed,1901))-depth_offset.x
	for tile in terrain_tiles(size.x,origin,width):
		if tile.x+width<=0 or tile.x>=size.x: continue
		painter.draw_set_transform(Vector2(tile.x+(width if tile.mirror else 0.0),size.y*1.06-height+depth_offset.y*.35),0,Vector2(-1 if tile.mirror else 1,1))
		painter.draw_texture_rect(mid_terrain,Rect2(0,0,width,height),false,source.tint)
	painter.draw_set_transform(Vector2.ZERO)

static func draw_air_drift(painter, size: Vector2, profile: Dictionary, travel: float) -> void:
	# Route-bound wind stays behind the collision terrain and never resembles a pickup.
	if not painter.parallax_enabled:
		return
	var margin := 68.0
	var span := size.x + margin * 2.0
	var color := Color(profile.light, .24)
	for i in 18:
		var speed := .70 + float(i % 4) * .12
		var x := fposmod(i * 143.7 + profile.phase * 81.0 - travel * speed + painter.depth.offset(2).x, span) - margin
		var y := size.y * (.18 + float(posmod(i * 11, 19)) * .033)
		y += sin(travel*.004 + i*2.2) * 9.0
		var length := 8.0 + float(i % 5) * 3.0
		painter.draw_line(Vector2(x,y), Vector2(x+length,y-1.8), color, 1.4, true)

static func scroll_strips(width: float, origin: float, length: float, blend: float) -> Array[Dictionary]:
	var strips: Array[Dictionary] = []
	var first = floori((origin - blend) / length)
	var last = floori((origin + width + blend) / length)
	for section in range(first, last + 1):
		var seam = section * length - origin
		var overlap = Vector2(maxf(0, seam - blend), minf(width, seam + blend))
		if overlap.y > overlap.x:
			strips.append({"section":section - 1, "start":seam - length, "span":overlap, "blend":0.0})
			strips.append({"section":section, "start":seam, "span":overlap, "blend":blend})
		var body = Vector2(maxf(0, seam + blend), minf(width, seam + length - blend))
		if body.y > body.x:
			strips.append({"section":section, "start":seam, "span":body, "blend":0.0})
	return strips

static func section_anchor(seed: int, section: int) -> float:
	var inset = lerpf(.10, .27, float(posmod(hash(Vector2i(posmod(seed, 1000003), section)), 257)) / 256.0)
	return inset if posmod(section, 2) == 0 else 1.0 - inset

static func draw_panorama_strip(painter, height: float, region: Rect2, profile: Dictionary, strip: Dictionary) -> void:
	var left_u = section_anchor(profile.seed, strip.section)
	var right_u = section_anchor(profile.seed, strip.section + 1)
	var columns = maxi(1, ceili((strip.span.y-strip.span.x)/48.0))
	var rows := 13
	var lamp := cave_lamp(painter.world.player, painter.world.bank).inverse()
	var points = PackedVector2Array()
	var uvs = PackedVector2Array()
	var colors = PackedColorArray()
	for i in range(columns + 1):
		var x = lerpf(strip.span.x, strip.span.y, float(i) / columns)
		var local_x = x - float(strip.start)
		var u = lerpf(left_u, right_u, local_x / SECTION_LENGTH)
		var alpha = smoothstep(-strip.blend, strip.blend, local_x) if strip.blend > 0 else 1.0
		for row in rows:
			var v := float(row)/(rows-1)
			var image_v := v * .08/.23 if v < .23 else 1.0-(1.0-v)*.08/.23 if v > .77 else .08+(v-.23)*.84/.54
			var point := Vector2(x, height*v)
			points.append(point)
			uvs.append(region.position + Vector2(u, image_v) * region.size)
			colors.append(cave_tint(lamp * point, CAVE_BACK_AMBIENT, CAVE_BACK_LAMP, alpha))
	draw_textured_strip(painter, points, uvs, colors, rows, texture)

static func cave_lamp(pilot: Vector2, bank: float) -> Transform2D:
	var lamp := Transform2D(bank, pilot)
	lamp.origin += lamp.x * LAMP_NOSE
	return lamp

static func lamp_spread(distance: float) -> float:
	return 22.0 + distance * .49

static func cave_light(local: Vector2) -> float:
	if local.x <= 0.0 or local.x >= LAMP_REACH: return 0.0
	var cone := 1.0 - smoothstep(.32, 1.0, absf(local.y) / lamp_spread(local.x))
	var reach := smoothstep(0.0, 42.0, local.x) * (1.0 - smoothstep(225.0, LAMP_REACH, local.x))
	return cone * reach

static func cave_ore_light(local: Vector2) -> float:
	return lerpf(.27, 1.0, cave_light(local))

static func cave_wall_spill(local: Vector2) -> float:
	# Soft reflected light catches the nearby navigable edges outside the main beam.
	var forward := smoothstep(-105.0, 8.0, local.x) * (1.0 - smoothstep(115.0, 490.0, local.x))
	var vertical := 1.0 - smoothstep(125.0, 345.0, absf(local.y))
	return .43 * forward * vertical

static func cave_tint(local: Vector2, ambient: float, gain: float, alpha: float, spill := 0.0) -> Color:
	var lamp := maxf(cave_light(local), spill) * gain
	return Color(minf(1, ambient*.80 + lamp), minf(1, ambient*.92 + lamp*.96), minf(1, ambient + lamp*.80), alpha)

static func draw_lamp_haze(painter, lamp: Transform2D) -> void:
	# Use the same beam profile on the haze, walls and nearby creatures.
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	for distance in [0.0, 42.0, 165.0, 290.0, 470.0, 650.0, LAMP_REACH]:
		for height in [-1.0, -.44, 0.0, .44, 1.0]:
			var local := Vector2(distance, lamp_spread(distance) * height)
			points.append(lamp * local)
			colors.append(Color(.91, .92, .76, .17 * cave_light(local)))
	draw_textured_strip(painter, points, PackedVector2Array(), colors, 5, null)

static func draw_headlamps(painter, pilot: Vector2, bank: float) -> void:
	var lamps := cave_lamp(pilot, bank)
	for y in [-9.0, 9.0]:
		var lamp := lamps * Vector2(0.0, y)
		painter.glow(lamp, 16, Color("ffe8ae"), .95)
		painter.draw_circle(lamp, 2.5, Color("fff2d5"), true, -1, true)

static func draw_terrain(painter, size: Vector2, atlas_region: Rect2, profile: Dictionary, travel: float) -> void:
	var world = painter.world
	var rect = ViewportLayout.flight_rect(world.get_viewport())
	var legacy = not world.run.exploration.activity.has("min_duration")
	var columns = maxi(1, ceili(size.x / TERRAIN_SPACING))
	var floor_edge = PackedVector2Array()
	var ceiling_edge = PackedVector2Array()
	for i in range(columns + 1):
		var x = size.x * i / columns
		if profile.cave:
			var gap = ExpeditionFlight.corridor_at(profile, rect, travel + x, legacy)
			ceiling_edge.append(Vector2(x, gap.x))
			floor_edge.append(Vector2(x, gap.y))
		else:
			floor_edge.append(Vector2(x, ExpeditionFlight.floor_at(profile, rect, travel + x, legacy)))

	var phase = travel + float(posmod(profile.seed, 907))
	var mid = rect.get_center().y
	if profile.cave:
		var ceiling_material = texture_region(atlas_region, CAVE_CEILING_MATERIAL)
		draw_terrain_face(painter, ceiling_edge, ceiling_material, -2.0, mid, phase + 443.0, true)
	var floor_material = texture_region(atlas_region, CAVE_FLOOR_MATERIAL) if profile.cave else Rect2(0,0,1,1)
	var floor_anchor = mid if profile.cave else rect.position.y + rect.size.y * .51
	draw_terrain_face(painter, floor_edge, floor_material, size.y + 2.0, floor_anchor, phase, profile.cave)

static func draw_terrain_face(painter, edge: PackedVector2Array, material: Rect2,
		outer_y: float, inner_y: float, travel: float, cave: bool) -> void:
	var repeat := TERRAIN_REPEAT if cave else 610.0
	for strip in scroll_strips(edge[-1].x, travel, repeat, TERRAIN_BLEND):
		draw_terrain_strip(painter, edge, material, outer_y, inner_y, strip, cave, repeat)

static func draw_terrain_strip(painter, edge: PackedVector2Array, material: Rect2,
		outer_y: float, inner_y: float, strip: Dictionary, cave: bool, repeat: float) -> void:
	var mirror := not cave and posmod(strip.section,2)==1
	var lamp := cave_lamp(painter.world.player, painter.world.bank).inverse() if cave else Transform2D.IDENTITY
	var into_rock = signf(outer_y - inner_y)
	var points = PackedVector2Array()
	var uvs = PackedVector2Array()
	var colors = PackedColorArray()
	# Both sides of a crossfade use the same sampled silhouette. The UVs
	# stay planar so peaks do not stretch or drag the rock texture vertically.
	var step = edge[1].x
	var v_min = minf(inner_y, outer_y)
	var v_max = maxf(inner_y, outer_y)
	var first = floori(strip.span.x / step)
	var last = ceili(strip.span.y / step)
	for i in range(first, last + 1):
		var x = clampf(i * step, strip.span.x, strip.span.y)
		var segment = clampi(floori(x / step), 0, edge.size() - 2)
		var a = edge[segment]
		var b = edge[segment + 1]
		var y = lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))
		var slope = (b.y - a.y) / (b.x - a.x)
		var light = clampf(.97 + into_rock * slope * .19, .76, 1.07)
		var bevel = minf(24.0, absf(outer_y - y) * .23)
		var local_x = x - float(strip.start)
		var u = clampf(.14 + .72 * local_x / repeat, .005, .995)
		if mirror: u = 1.0-u
		var alpha = smoothstep(-strip.blend, strip.blend, local_x) if strip.blend > 0 else 1.0
		var rows = [y - into_rock * 2.0, y, y + into_rock * bevel, lerpf(y,outer_y,.58), outer_y]
		for row in rows.size():
			var v = clampf(inverse_lerp(v_min, v_max, rows[row]), 0.0, 1.0)
			if not cave: v = .18 + v*.63
			var shade: float = [1.0, 1.0, .89, .75, .61][row] * light
			var point := Vector2(x, rows[row])
			var opacity: float = 0.0 if row == 0 else alpha
			points.append(point)
			uvs.append(material.position + Vector2(u, v) * material.size)
			var surface_tone := Color(.82,.86,.92) if surface_index == 3 else Color.WHITE
			var tint := Color(surface_tone.r*shade,surface_tone.g*shade,surface_tone.b*shade,opacity)
			if cave:
				var local := lamp * point
				var reflected: float = [1.0, 1.0, .82, .28, 0.0][row]
				tint = cave_tint(local, shade*CAVE_NEAR_AMBIENT, shade*CAVE_NEAR_LAMP, opacity, cave_wall_spill(local)*reflected)
			colors.append(tint)
	draw_textured_strip(painter, points, uvs, colors, 5, texture if cave else surface_ground)

static func draw_textured_strip(painter, points: PackedVector2Array, uvs: PackedVector2Array,
		colors: PackedColorArray, rows: int, source_texture: Texture2D) -> void:
	var indices = PackedInt32Array()
	var columns = int(points.size() / rows)
	indices.resize((columns - 1) * (rows - 1) * 6)
	var triangle = 0
	for column in range(columns - 1):
		for row in range(rows - 1):
			var a = column * rows + row
			var b = a + rows
			indices[triangle] = a
			indices[triangle + 1] = b
			indices[triangle + 2] = a + 1
			indices[triangle + 3] = b
			indices[triangle + 4] = b + 1
			indices[triangle + 5] = a + 1
			triangle += 6
	RenderingServer.canvas_item_add_triangle_array(painter.get_canvas_item(), indices, points, colors, uvs,
		PackedInt32Array(), PackedFloat32Array(), source_texture.get_rid() if source_texture != null else RID())

static func objectives(a) -> void:
	var w=a.world
	if ExpeditionLog.active(w.run):
		if w.run.exploration.activity.type in ["probe","rescue"]:
			a.support_ship("cargo_probe" if w.run.exploration.activity.type=="probe" else "rescue_transport",w.mission.p,.85,0,.6 if w.mission.failed else 1)
			a.draw_arc(w.mission.p,38,0,TAU,40,Color("c5a6ff"),2,true)
			if w.run.exploration.activity.type=="rescue":
				for arc in 4:a.draw_arc(w.mission.p,120,arc*TAU/4,arc*TAU/4+1.1,22,Color("79edcb55"),1.5,true)
			if w.run.exploration.activity.type=="rescue":a.draw_arc(w.mission.p,44,-PI*.5,-PI*.5+maxf(.01,TAU*w.mission.progress/5),40,Color("79edcb"),3,true)
			var hp=float(w.mission.get("hp",100))/100
			a.draw_line(w.mission.p+Vector2(-30,45),w.mission.p+Vector2(-30+60*hp,45),Color("79edcb"),3,true)
		else:
			var cave: bool = w.run.exploration.activity.type == "cave"
			var lamp := cave_lamp(w.player, w.bank).inverse() if cave else Transform2D.IDENTITY
			for node in w.mission.get("nodes",[]):
				var exposure := lerpf(.42, 1.0, cave_light(lamp * Vector2(node.p))) if cave else 1.0
				var shade := Color(exposure, exposure, exposure)
				a.glow(node.p,50,Color("c4a1ff"),.35*exposure)
				a.draw_arc(node.p,34,a.clock,a.clock+TAU*.8,32,Color("d7c4ff")*shade,2,true)
				a.poly([node.p+Vector2(-8,0),node.p+Vector2(0,-14),node.p+Vector2(8,0),node.p+Vector2(0,14)],Color("d6c2ff")*shade)
			if not w.mission.nodes.is_empty():
				var target:Vector2=w.mission.nodes[0].p
				var delta=target-w.player
				if delta.length()>100:
					var tip=w.player+delta.normalized()*82
					var side=delta.normalized().orthogonal()*7
					a.poly([tip+delta.normalized()*8,tip-delta.normalized()*7+side,tip-delta.normalized()*7-side],Color("d7c4ffaa"))
	if not w.run.exploration.passenger.is_empty():
		var at=ExpeditionFlight.companion(w)
		a.support_ship("rescue_transport",at,.75,w.bank*.5)
		a.draw_line(at+Vector2(-20,27),at+Vector2(-20+40*w.run.exploration.passenger.hp/100,27),Color("79edcb"),3)
	var id=w.run.exploration.active_gear
	if id=="wingmate":a.ship("kestrel",w.player+Vector2(-35,-50+sin(a.clock*3)*5),.12,0)
	elif id=="lattice" and w.lattice_cooldown<=0:a.draw_arc(w.player,44,-PI*.7,PI*.7,48,Color("a6b8ff66"),2,true)
	elif id=="repulsor":a.draw_arc(w.player,50,-PI*.6,PI*.6,32,Color("8ecaff55"),2,true)
	elif id=="prism":
		for side in [-1,1]:a.poly([w.player+Vector2(8,side*27),w.player+Vector2(22,side*35),w.player+Vector2(0,side*38)],Color("c9b8ff"))
