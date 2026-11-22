class_name PlayerHull
extends RefCounted

# Offline alpha contours in the same world units as the .43-scale player artwork.
# No texture reads, bitmap work or per-pixel testing occurs in gameplay.
const DATA = preload("res://data/player_hulls191.tres")
const DODGE_SCALE=0.97
static var shapes: Dictionary = DATA.get_meta("hulls")

static func shape(id: String) -> Dictionary:
	return shapes.get(id,shapes.kestrel)

static func collides(id: String, relative_from: Vector2, relative_to: Vector2, radius: float, bank: float = 0.0) -> bool:
	var hull=shape(id)
	return profile_collides(hull,relative_from/DODGE_SCALE,relative_to/DODGE_SCALE,radius/DODGE_SCALE,bank) and profile_collides(hull,relative_from,relative_to,radius,bank)

static func profile_collides(hull: Dictionary, relative_from: Vector2, relative_to: Vector2, radius: float, bank: float = 0.0) -> bool:
	if Geometry2D.get_closest_point_to_segment(Vector2.ZERO,relative_from,relative_to).length_squared()>pow(hull.radius+radius,2):return false
	var a = relative_from.rotated(-bank)
	var b = relative_to.rotated(-bank)
	var sweep_box = Rect2(a,Vector2.ZERO).expand(b).grow(maxf(radius,.001))
	for index in hull.polygons.size():
		if not hull.boxes[index].intersects(sweep_box,true):continue
		var polygon: PackedVector2Array = hull.polygons[index]
		if (Geometry2D.is_point_in_polygon(a,polygon) and not in_hole(hull,a)) or (Geometry2D.is_point_in_polygon(b,polygon) and not in_hole(hull,b)):return true
		for i in polygon.size():
			var pair = Geometry2D.get_closest_points_between_segments(a,b,polygon[i],polygon[(i+1)%polygon.size()])
			if pair[0].distance_squared_to(pair[1])<=radius*radius:return true
	for polygon in hull.get("holes",[]):
		for i in polygon.size():
			var pair=Geometry2D.get_closest_points_between_segments(a,b,polygon[i],polygon[(i+1)%polygon.size()])
			if pair[0].distance_squared_to(pair[1])<=radius*radius:return true
	return false

static func in_hole(hull: Dictionary,point: Vector2) -> bool:
	for hole in hull.get("holes",[]):
		if Geometry2D.is_point_in_polygon(point,hole):return true
	return false

static func vertical_span(id: String, bank: float = 0.0) -> Vector2:
	var result=Vector2(INF,-INF)
	for point in shape(id).support:
		var y=(Vector2(point)*DODGE_SCALE).rotated(bank).y
		result.x=minf(result.x,y);result.y=maxf(result.y,y)
	return result

static func polygon_collision(id: String, rock: PackedVector2Array, previous: Vector2, player: Vector2, bank: float = 0.0) -> bool:
	var hull=shape(id)
	var rock_bounds=Rect2(rock[0],Vector2.ZERO)
	for p in rock:rock_bounds=rock_bounds.expand(p)
	if not rock_bounds.intersects(Rect2(previous,Vector2.ZERO).expand(player).grow(hull.radius),true):return false
	for polygon in hull.polygons:
		var points=PackedVector2Array()
		for p in polygon:
			var local=(Vector2(p)*DODGE_SCALE).rotated(bank)
			points.append(local+previous);points.append(local+player)
		# The giant rock cannot fit between hull prongs. Sweeping each connected
		# component prevents a fast movement from tunnelling through its face.
		if not Geometry2D.intersect_polygons(Geometry2D.convex_hull(points),rock).is_empty():
			var original=PackedVector2Array()
			for p in polygon:
				var local=Vector2(p).rotated(bank)
				original.append(local+previous);original.append(local+player)
			if not Geometry2D.intersect_polygons(Geometry2D.convex_hull(original),rock).is_empty():return true
	return false
