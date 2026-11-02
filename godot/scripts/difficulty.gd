class_name Difficulty
extends RefCounted

const ORDER = ["explorer", "standard", "veteran"]
const MODES = {
	"explorer": {"title":"KEŞİF", "damage":0.75, "health":0.85, "tempo":0.90, "projectile":0.90, "score":0.80, "description":"Daha hafif darbeler ve daha yavaş düşman ateşi. Hikâyeyi ve rotaları öğren."},
	"standard": {"title":"STANDART", "damage":1.0, "health":1.0, "tempo":1.0, "projectile":1.0, "score":1.0, "description":"Kaynak, manevra ve ateş gücü arasında dengeli bir sefer."},
	"veteran": {"title":"USTA", "damage":1.20, "health":1.15, "tempo":1.10, "projectile":1.08, "score":1.25, "description":"Daha sert darbeler ve daha sık ateş. Maden kazancı ve bakım bedelleri aynı."}
}

static func valid(id: String) -> String:
	return id if MODES.has(id) else "standard"

static func rules(id: String) -> Dictionary:
	return MODES[valid(id)]

static func score_for(run: RunState) -> int:
	return int(round(run.score * rules(run.difficulty_id).score))
