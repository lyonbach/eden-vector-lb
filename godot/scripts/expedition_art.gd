class_name ExpeditionArt
extends RefCounted

const ATLASES = [
	"res://assets/backgrounds/expeditions/surface-a-v1.jpg", "res://assets/backgrounds/expeditions/surface-b-v1.jpg",
	"res://assets/backgrounds/expeditions/cave-a-v1.jpg", "res://assets/backgrounds/expeditions/cave-b-v1.jpg",
]
const CAVE_STRIP = [0, 1, 3, 4, 2, 5]
static var last_atlas := -1
static var texture: Texture2D

static func art_slot(cave: bool, index: int) -> Vector2i:
	var strip = CAVE_STRIP[index] if cave else index
	return Vector2i((2 if cave else 0) + strip / 3, strip % 3)

static func background(painter) -> void:
	var w = painter.world
	if not ExpeditionLog.active(w.run) or w.run.exploration.activity.type not in ["surface", "cave"]: return
	var p = ExpeditionBiomes.for_world(w)
	var size: Vector2 = w.bounds()
	var slot = art_slot(p.cave, p.index)
	if last_atlas != slot.x or texture == null:
		texture = load(ATLASES[slot.x])
		last_atlas = slot.x
	var height = texture.get_height() / 3.0
	var source = Rect2(0, slot.y * height + 2, texture.get_width(), height - 4)
	var extent = source.size * maxf(size.x / source.size.x, size.y / source.size.y) * 1.18
	var margin = (extent - size) * .5
	var progress = clampf(w.run.route_time / float(w.run.exploration.activity.duration), 0, 1)
	var pan = Vector2(lerpf(margin.x*.64, -margin.x*.64, progress), 0) + painter.depth.offset(0)
	pan = pan.clamp(-margin, margin)
	painter.draw_texture_rect_region(texture, Rect2(-margin + pan, extent), source, Color(.73,.77,.82) if p.cave else Color(.66,.72,.79))
	terrain(painter, p, size, source, progress)

static func terrain(a, p: Dictionary, size: Vector2, source: Rect2, progress: float) -> void:
	var top = PackedVector2Array([Vector2(-32, 0)])
	var bottom = PackedVector2Array([Vector2(-32, size.y)])
	var roof = PackedVector2Array()
	var floor = PackedVector2Array()
	for x in range(-32, int(size.x) + 65, 16):
		var gap = ExpeditionFlight.corridor(a.world, x) if p.cave else Vector2(-40, ExpeditionFlight.surface_floor(a.world, x))
		top.append(Vector2(x, gap.x)); bottom.append(Vector2(x, gap.y))
		roof.append(Vector2(x, gap.x)); floor.append(Vector2(x, gap.y))
	top.append(Vector2(size.x + 64, 0)); bottom.append(Vector2(size.x + 64, size.y))
	if p.cave: textured_wall(a, top, roof, p, size, source, progress, true)
	textured_wall(a, bottom, floor, p, size, source, progress, false)

static func textured_wall(a, vertices: PackedVector2Array, edge: PackedVector2Array, p: Dictionary,
		size: Vector2, source: Rect2, progress: float, ceiling: bool) -> void:
	var uv = PackedVector2Array()
	var atlas_size = texture.get_size()
	var x_shift = lerpf(.11, -.11, progress)
	for at in vertices:
		var x = clampf(at.x / size.x * .74 + .13 + x_shift, 0, 1)
		var y = clampf(at.y / size.y, 0, 1) * .62 + (.015 if ceiling else .365)
		uv.append((source.position + Vector2(x, y) * source.size) / atlas_size)
	a.draw_polygon(vertices, PackedColorArray([Color(.57,.60,.63) if ceiling else Color(.65,.67,.71)]), uv, texture)
	a.draw_polyline(edge, p.sky.darkened(.3), 5, true)
	a.draw_polyline(edge, Color(p.light, .72), 1.5, true)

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
