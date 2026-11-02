class_name Catalog
extends RefCounted

const SHIPS = {
	"kestrel": preload("res://data/ships/kestrel.tres"),
	"aegis": preload("res://data/ships/aegis.tres"),
	"ravager": preload("res://data/ships/ravager.tres")
}
const WEAPONS = {
	"pulse": preload("res://data/weapons/pulse.tres"),
	"laser": preload("res://data/weapons/laser.tres"),
	"magma": preload("res://data/weapons/magma.tres"),
	"plasma": preload("res://data/weapons/plasma.tres"),
	"microwave": preload("res://data/weapons/microwave.tres"),
	"hybrid": preload("res://data/weapons/hybrid.tres")
}
const SIDE_WEAPONS = {
	"pulse": preload("res://data/weapons/side_pulse.tres"),
	"laser": preload("res://data/weapons/side_laser.tres"),
	"plasma": preload("res://data/weapons/side_plasma.tres")
}
const MINERALS = {
	"ferrite": {"title": "FERRİT", "symbol": "FE", "color": Color("edc382"), "shape": "cluster"},
	"crystal": {"title": "KRİSTAL", "symbol": "KR", "color": Color("80f1d2"), "shape": "shards"},
	"iridium": {"title": "İRİDYUM", "symbol": "IR", "color": Color("bba5ff"), "shape": "hexagon"},
	"cobalt": {"title": "KOBALT", "symbol": "CO", "color": Color("ff8bc8"), "shape": "diamond"}
}
const ROMAN = ["", "I", "II", "III", "IV", "V"]
static var ship_cache: Dictionary = {}

static func valid_ship(id: String) -> bool:
	if SHIPS.has(id): return true
	if not id.begins_with("relic_"): return false
	var suffix = id.trim_prefix("relic_")
	return suffix.is_valid_int() and suffix.length() == 3 and int(suffix) >= 1 and int(suffix) <= 100

static func ship_spec(id: String) -> ShipSpec:
	if SHIPS.has(id): return SHIPS[id]
	if not valid_ship(id): return SHIPS.kestrel
	if ship_cache.has(id): return ship_cache[id]
	var generation = int(id.trim_prefix("relic_"))
	var base: ShipSpec = SHIPS.values()[(generation - 1) % 3]
	var spec: ShipSpec = base.duplicate()
	spec.id = id; spec.generation = generation
	spec.title = FleetNames.REWARDS[generation-1]
	spec.role = ["DELTA", "ÇATAL", "HALKA", "MADENCİ", "İKİZ MOTOR", "SÜPÜRÜCÜ", "OK", "HİLAL", "KALE", "ÜÇ AYAK", "MIZRAK", "ÇİFT HİLAL", "ELMAS", "ÇEKİÇ", "BİYOGÖVDE", "ÇİFT KANAT", "YILDIZ", "MAVNA", "MAKAS", "KATAMARAN"][(generation - 1) % 20] + " SINIFI"
	spec.description = "Galaksi %d ganimeti. Özel silah: %s. %s" % [generation, SignatureArsenal.profile(generation).title, SignatureArsenal.profile(generation).description]
	spec.hull = roundf(base.hull * (1.0 + generation * 0.015))
	spec.shield = roundf(base.shield * (1.0 + generation * 0.015))
	spec.weapon_power = base.weapon_power * (1.0 + generation * 0.02)
	spec.role += " · " + ShipDoctrine.profile(spec).title
	spec.speed = minf(560, base.speed + generation * 0.3)
	spec.magnet = base.magnet + generation * 0.3
	spec.accent = Color.from_hsv(fposmod(0.43 + generation * 0.087, 1), 0.40, 0.96)
	spec.art = load("res://assets/ships/%s.svg" % id)
	if ship_cache.size() >= 12: ship_cache.erase(ship_cache.keys()[0])
	ship_cache[id] = spec
	return spec

static func inventory() -> Dictionary:
	return {"ferrite": 0, "crystal": 0, "iridium": 0, "cobalt": 0}

static func cost_text(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for key in MINERALS:
		if cost.get(key, 0) > 0:
			parts.append("%d %s" % [cost[key], MINERALS[key].symbol])
	return " + ".join(parts)

static func amount_text(value: int) -> String:
	if value >= 1000000: return "%.1fM" % (value / 1000000.0)
	if value >= 10000: return "%.1fk" % (value / 1000.0)
	return str(value)

static func time_text(seconds: float) -> String:
	var total = int(seconds)
	if total >= 3600: return "%d:%02d:%02d" % [total / 3600, (total / 60) % 60, total % 60]
	return "%d:%02d" % [total / 60, total % 60]
