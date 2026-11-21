class_name EnemyHull
extends RefCounted
const Art=preload("res://scripts/encounter_visuals.gd")
const Geometry=preload("res://scripts/player_hull.gd")
const DATA=preload("res://data/enemy_hulls191.tres")
static var shapes:Dictionary=DATA.get_meta("hulls")
static func supports(entity:Dictionary)->bool:return entity.get("kind","") in Art.SHIP_KINDS
static func collides(entity:Dictionary,from:Vector2,to:Vector2,radius:float)->bool:
	var key=Art.enemy_key(entity.kind,entity.get("technology","")=="solar")
	var scale_factor=Art.draw_scale(entity)
	return Geometry.profile_collides(shapes[key],(from-Vector2(entity.p))/scale_factor,(to-Vector2(entity.p))/scale_factor,radius/scale_factor,sin(float(entity.get("age",0))*.7)*.04)
