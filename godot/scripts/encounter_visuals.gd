class_name EncounterVisuals
extends RefCounted

# Keep only the current cast resident; decoded images are much larger than WebP files.
const ROOT := "res://assets/revision190/"
const ALIEN_ROOT := "res://assets/revision191/"
const SHIP_GROWTH := 1.20
const SHIP_KINDS = ["drone","interceptor","carrier","scavenger","bulwark","sniper"]
const ENEMY_LIMIT := 6
static var enemies: Dictionary = {}
static var order: Array[String] = []
static var fittings: Dictionary = {}

static func enemy_key(kind: String, solar: bool = false) -> String:
	if solar:
		return "solar_heavy" if kind in ["carrier", "bulwark"] else "solar_sniper" if kind == "sniper" else "solar_scout"
	return kind if kind in ["drone", "interceptor", "carrier", "scavenger", "bulwark", "sniper"] else "drone"

static func enemy(kind: String, solar: bool = false) -> Texture2D:
	var key = enemy_key(kind, solar)
	if order.has(key): order.erase(key)
	order.append(key)
	if not enemies.has(key): enemies[key] = load(ALIEN_ROOT + "enemies/" + key + "_v4.webp")
	while order.size() > ENEMY_LIMIT: enemies.erase(order.pop_front())
	return enemies[key]

static func fitting(key: String) -> Texture2D:
	if not fittings.has(key): fittings[key] = load(ROOT + key)
	return fittings[key]

static func debris(index: int) -> Texture2D:
	return fitting("debris/" + ["hull_shard", "engine_wreck", "stone_wreck"][posmod(index, 3)] + "_v2.webp")

static func module(kind: String) -> Texture2D:
	return fitting("modules/side_" + kind + "_v1.webp")

static func rock() -> Texture2D:
	return fitting("materials/passage-stone-v1.jpg")

static func normalize_size(entity: Dictionary) -> void:
	if entity.get("kind","") not in SHIP_KINDS:return
	if entity.get("hull_scale191",false):return
	entity.r*=SHIP_GROWTH
	entity.hull_scale191=true

static func passage_asteroid(index: int) -> Texture2D:
	var key="passage191:"+str(posmod(index,3))
	if not fittings.has(key):fittings[key]=load(ALIEN_ROOT+"asteroids/passage_%d_v1.webp"%posmod(index,3))
	return fittings[key]

static func draw_scale(entity: Dictionary) -> float:
	return (.28 if entity.kind in ["carrier","bulwark"] else .23)*1.16*SHIP_GROWTH
