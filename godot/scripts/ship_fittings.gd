class_name ShipFittings
extends RefCounted

const POSE = preload("res://data/ship_mounts190.tres")
const DRAW_SCALE := .43
const MUZZLE := 17.0

static func mount(id: String, side: int) -> Vector2:
	var pair = POSE.get_meta("mounts").get(id, [Vector2(-8, -48), Vector2(-8, 48)])
	return pair[0 if side < 0 else 1]

static func at(id: String, player: Vector2, bank: float, side: int) -> Vector2:
	return player + (mount(id, side) * DRAW_SCALE).rotated(bank)

static func muzzle(id: String, player: Vector2, bank: float, side: int, angle: float) -> Vector2:
	return at(id, player, bank, side) + Vector2.from_angle(side * angle) * MUZZLE
