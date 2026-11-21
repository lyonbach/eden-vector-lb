class_name RockPassage
extends RefCounted

static func face(hazard: Dictionary, size: Vector2, side: int) -> PackedVector2Array:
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

static func collision(hazard: Dictionary, size: Vector2, previous: Vector2, player: Vector2, radius: float = 18.0) -> bool:
	if absf(player.x-hazard.p.x)>170.0+previous.distance_to(player):return false
	for side in [-1,1]:
		var polygon = face(hazard,size,side)
		if Geometry2D.is_point_in_polygon(player,polygon) or Geometry2D.is_point_in_polygon(previous,polygon):return true
		for i in polygon.size():
			var pair = Geometry2D.get_closest_points_between_segments(previous,player,polygon[i],polygon[(i+1)%polygon.size()])
			if pair[0].distance_squared_to(pair[1]) < radius*radius:return true
	return false
