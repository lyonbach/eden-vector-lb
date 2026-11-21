class_name RockPassage
extends RefCounted

const Hull = preload("res://scripts/player_hull.gd")
const SHAPES = preload("res://data/passage_shapes191.tres")

static func face(hazard: Dictionary, size: Vector2, side: int) -> PackedVector2Array:
	if int(hazard.get("rock_profile",0))>=2:
		var body=pose(hazard,size,side)
		var result=PackedVector2Array()
		for p in SHAPES.get_meta("outlines")[body.variant]:result.append((Vector2(p)*body.radii).rotated(body.angle)+body.center)
		return result
	var x = hazard.p.x
	var lip = hazard.p.y + side * hazard.gap * .5
	var edge = size.y if side > 0 else 0.0
	var inset = absf(edge-lip)
	if int(hazard.get("rock_profile",0)) == 0:
		return PackedVector2Array([Vector2(x-35,edge),Vector2(x+35,edge),Vector2(x+35,lip),Vector2(x-35,lip)])
	# Broad embedded crags taper toward the opening; no rectangular metal bars.
	return PackedVector2Array([
		Vector2(x-132,edge),Vector2(x+143,edge),Vector2(x+120,lip+side*inset*.66),
		Vector2(x+101,lip+side*inset*.44),Vector2(x+106,lip+side*inset*.33),
		Vector2(x+67,lip+side*32),Vector2(x+30,lip+side*7),Vector2(x+6,lip),
		Vector2(x-21,lip+side*4),Vector2(x-49,lip+side*20),
		Vector2(x-80,lip+side*inset*.30),Vector2(x-69,lip+side*inset*.43),Vector2(x-115,lip+side*inset*.73)])

static func collision(hazard: Dictionary, size: Vector2, previous: Vector2, player: Vector2, radius: float = 18.0, hull_id: String = "", bank: float = 0.0) -> bool:
	if absf(player.x-hazard.p.x)>(spawn_margin(size) if int(hazard.get("rock_profile",0))>=2 else 170.0)+previous.distance_to(player)+80:return false
	for side in [-1,1]:
		var polygon = face(hazard,size,side)
		if int(hazard.get("rock_profile",0))>=2 and not hull_id.is_empty():
			if Hull.polygon_collision(hull_id,polygon,previous,player,bank):return true
			continue
		if Geometry2D.is_point_in_polygon(player,polygon) or Geometry2D.is_point_in_polygon(previous,polygon):return true
		for i in polygon.size():
			var pair = Geometry2D.get_closest_points_between_segments(previous,player,polygon[i],polygon[(i+1)%polygon.size()])
			if pair[0].distance_squared_to(pair[1]) < radius*radius:return true
	return false

static func spawn_margin(size: Vector2) -> float:
	return size.y*1.1+100.0

static func pose(hazard: Dictionary, size: Vector2, side: int) -> Dictionary:
	var seed=int(hazard.get("rock_seed",roundi(hazard.p.y*10)))
	var pick=posmod(hash(Vector2i(seed,side)),997)
	var variant=posmod(seed+(1 if side>0 else 0),3)
	var angle=(float(pick)/996.0-.5)*.60+sin(float(hazard.get("age",0))*.06+side)*.025
	var radii=size.y*Vector2(.86+posmod(pick,7)*.012,.88+posmod(pick,5)*.014)
	var lip=hazard.p.y+side*hazard.gap*.5
	var extreme=INF if side>0 else -INF
	for point in SHAPES.get_meta("outlines")[variant]:
		var y=(Vector2(point)*radii).rotated(angle).y
		extreme=minf(extreme,y) if side>0 else maxf(extreme,y)
	return {"variant":variant,"angle":angle,"radii":radii,"center":Vector2(hazard.p.x+side*size.y*.045,lip-extreme)}

static func fully_left(hazard: Dictionary,size: Vector2) -> bool:
	if int(hazard.get("rock_profile",0))<2:return hazard.p.x<=-150
	if hazard.p.x>0:return false
	for side in [-1,1]:
		for point in face(hazard,size,side):
			if point.x>=-8:return false
	return true
