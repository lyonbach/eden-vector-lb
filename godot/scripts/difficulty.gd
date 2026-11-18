class_name Difficulty
extends RefCounted

const ORDER = ["explorer", "standard", "veteran", "extreme"]
const MODES = {
	"explorer": {"title":"KOLAY", "damage":0.75, "health":0.85, "tempo":0.90, "projectile":0.90, "score":0.80, "belt_speed":0.95, "fleet_risk":false, "description":"Düşmanlar daha zayıf, darbeler daha hafif. Kaybedilen gemiler krediyle geri alınabilir."},
	"standard": {"title":"NORMAL", "damage":1.0, "health":1.0, "tempo":1.0, "projectile":1.0, "score":1.0, "belt_speed":1.0, "fleet_risk":false, "description":"Dengeli bir sefer. Kaybedilen gemiler krediyle geri alınabilir."},
	"veteran": {"title":"ZOR", "damage":1.20, "health":1.15, "tempo":1.10, "projectile":1.08, "score":1.25, "belt_speed":1.06, "fleet_risk":true, "description":"Düşmanlar daha dayanıklı ve daha sık ateş eder. Yok edilen gemi bu seferde filodan çıkar."},
	"extreme": {"title":"EKSTREM", "damage":1.68, "health":1.55, "tempo":1.38, "projectile":1.25, "score":1.65, "belt_speed":1.17, "fleet_risk":true, "description":"Darbeler çok daha sert ve ateş çok daha hızlı. Yok edilen gemi bu seferde filodan çıkar."}
}

static func valid(id: String) -> String:
	return id if MODES.has(id) else "standard"

static func rules(id: String) -> Dictionary:
	return MODES[valid(id)]

static func score_for(run: RunState) -> int:
	return int(round(run.score * rules(run.difficulty_id).score))
