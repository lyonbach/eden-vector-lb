class_name Catalog
extends RefCounted

const SHIPS = {
	"kestrel": preload("res://data/ships/kestrel.tres"),
	"aegis": preload("res://data/ships/aegis.tres"),
	"ravager": preload("res://data/ships/ravager.tres")
}
const WEAPONS = {
	"pulse": preload("res://data/weapons/pulse.tres"),
	"laser": preload("res://data/weapons/laser.tres")
}
const SIDE_WEAPONS = {
	"pulse": preload("res://data/weapons/side_pulse.tres"),
	"laser": preload("res://data/weapons/side_laser.tres")
}
const MINERALS = {
	"ferrite": {"title": "FERRİT", "symbol": "FE", "color": Color("edc382"), "shape": "cluster"},
	"crystal": {"title": "KRİSTAL", "symbol": "KR", "color": Color("80f1d2"), "shape": "shards"},
	"iridium": {"title": "İRİDYUM", "symbol": "IR", "color": Color("bba5ff"), "shape": "hexagon"}
}
const ROMAN = ["", "I", "II", "III", "IV", "V"]
const ROUTES = [
	{"title": "ÖLÜ YÖRÜNGE", "station": "YANKI İSTASYONU", "duration": 60.0, "color": Color("79edcb"), "objective": "YANKI İSTASYONU’NA ULAŞ", "subtitle": "Asteroidlerden maden topla. İlk koridoru aç."},
	{"title": "KIRIK FİLO", "station": "ATLAS BAKIM GEMİSİ", "duration": 65.0, "color": Color("bba5ff"), "objective": "TERK EDİLMİŞ FİLOYU AŞ", "subtitle": "Savunma dronları etkin. Manevra alanını koru."},
	{"title": "MUHAFIZ GEÇİDİ", "station": "", "duration": 42.0, "color": Color("eeb482"), "objective": "GEÇİDİ GÜVENCE ALTINA AL", "subtitle": "Keşif filosu sinyalini bekliyor. Son engeli aş."}
]

static func inventory() -> Dictionary:
	return {"ferrite": 0, "crystal": 0, "iridium": 0}

static func cost_text(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for key in MINERALS:
		if cost.get(key, 0) > 0:
			parts.append("%d %s" % [cost[key], MINERALS[key].symbol])
	return " + ".join(parts)
