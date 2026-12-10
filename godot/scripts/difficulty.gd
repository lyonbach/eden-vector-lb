class_name Difficulty
extends RefCounted

const ORDER = ["explorer", "standard", "veteran", "hardest", "extreme", "insane", "hell", "impossible"]
const POSTGAME = ["extreme", "insane", "hell", "impossible"]
const LOCK_HELP = "Dört ek zorluk için 100 galaksiyi En Zor’da bitir. Deneme seferleri sayılmaz."
const MODES = {
	"explorer": {"title":"KOLAY", "damage":0.75, "health":0.85, "tempo":0.90, "projectile":0.90, "score":0.80, "belt_speed":0.95, "repair_ferrite":0.52, "fleet_risk":false, "description":"Düşmanlar daha zayıf, darbeler daha hafif. Kaybedilen gemiler krediyle geri alınabilir."},
	"standard": {"title":"NORMAL", "damage":1.0, "health":1.0, "tempo":1.0, "projectile":1.0, "score":1.0, "belt_speed":1.0, "fleet_risk":false, "description":"Dengeli bir sefer. Kaybedilen gemiler krediyle geri alınabilir."},
	"veteran": {"title":"ZOR", "damage":1.20, "health":1.15, "tempo":1.10, "projectile":1.08, "score":1.25, "belt_speed":1.06, "fleet_risk":true, "description":"Düşmanlar daha dayanıklı ve daha sık ateş eder. Yok edilen gemi bu seferde filodan çıkar."},
	"hardest": {"title":"EN ZOR", "damage":1.68, "health":1.55, "tempo":1.38, "projectile":1.25, "score":1.65, "belt_speed":1.17, "fleet_risk":true, "description":"Darbeler çok daha sert ve ateş çok daha hızlı. Yok edilen gemi bu seferde filodan çıkar."},
	"extreme": {"title":"EKSTREM", "damage":1.85, "health":2.05, "boss_health":1.85, "tempo":1.50, "projectile":1.30, "score":2.05, "belt_speed":1.20, "rocks":1.12, "drones":1.18, "extra":0, "belt_density":1.06, "rank":1, "fleet_risk":true, "description":"Bitirme sonrası: daha yoğun asteroidler ve devriyeler, daha dayanıklı bosslar. Yok edilen gemi filodan çıkar."},
	"insane": {"title":"ÇILGIN", "damage":2.05, "health":2.60, "boss_health":2.10, "tempo":1.67, "projectile":1.36, "score":2.50, "belt_speed":1.24, "rocks":1.24, "drones":1.38, "extra":1, "belt_density":1.12, "rank":2, "fleet_risk":true, "description":"Bitirme sonrası: kalabalık devriyeler, daha hızlı salvo ve daha dar geçişler. Yok edilen gemi filodan çıkar."},
	"hell": {"title":"CEHENNEM", "damage":2.25, "health":3.10, "boss_health":2.40, "tempo":1.85, "projectile":1.42, "score":3.10, "belt_speed":1.28, "rocks":1.38, "drones":1.62, "extra":1, "belt_density":1.18, "rank":3, "fleet_risk":true, "description":"Bitirme sonrası: sert darbeler, sık takviyeler ve kesintisiz manevra baskısı. Yok edilen gemi filodan çıkar."},
	"impossible": {"title":"İMKÂNSIZ", "damage":2.50, "health":3.60, "boss_health":2.60, "tempo":2.05, "projectile":1.48, "score":3.80, "belt_speed":1.32, "rocks":1.54, "drones":1.90, "extra":2, "belt_density":1.24, "rank":4, "fleet_risk":true, "description":"Bitirme sonrası: en yoğun filolar, en güçlü bosslar ve en dar güvenli koridorlar. Yok edilen gemi filodan çıkar."}
}

static func valid(id: String) -> String:
	return id if MODES.has(id) else "standard"

static func rules(id: String) -> Dictionary:
	return MODES[valid(id)]

static func legacy_id(id: String, version: int) -> String:
	return "hardest" if id=="extreme" and version<2 else valid(id)

static func preference(options: Dictionary) -> String:
	return legacy_id(str(options.get("difficulty","standard")),int(options.get("difficulty_version",0)))

static func completed(profile: Dictionary) -> bool:
	for record in profile.get("difficulty_records",{}).values():
		if record is Dictionary and bool(record.get("completed",false)):return true
	return false

static func postgame_unlocked(profile: Dictionary) -> bool:
	var record = profile.get("difficulty_records", {}).get("hardest", {})
	return record is Dictionary and bool(record.get("completed", false))

static func available(id: String, profile: Dictionary) -> bool:
	return MODES.has(id) and (not id in POSTGAME or postgame_unlocked(profile))

static func allowed(id: String, profile: Dictionary) -> String:
	return valid(id) if available(id,profile) else "hardest"

static func rank(state) -> int:
	return int(rules(state.difficulty_id).get("rank",0))

static func boss_multiplier(state) -> float:
	var mode=rules(state.difficulty_id)
	return float(mode.get("boss_health",mode.health))

static func score_for(run: RunState) -> int:
	return int(round(run.score * rules(run.difficulty_id).score))
