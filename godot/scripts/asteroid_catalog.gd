class_name AsteroidCatalog
extends RefCounted

# Shapes/names follow mission descriptions; encounter locations and rewards are fiction.
const SPECIAL = [
	{"id": "bennu", "name": "101955 BENNU", "shape": "top", "ore": "cobalt", "bonus": {"cobalt": 4, "crystal": 12}, "fact": "Topaç biçimli, kayalarla kaplı bir moloz yığını.", "source": "https://svs.gsfc.nasa.gov/4795"},
	{"id": "ryugu", "name": "162173 RYUGU", "shape": "diamond", "ore": "crystal", "bonus": {"crystal": 20, "cobalt": 3}, "fact": "Ekvator sırtı belirgin, topaç biçimli bir asteroid.", "source": "https://cosmos.isas.jaxa.jp/hayabusa2-mapping-ryugus-extraordinary-past/"},
	{"id": "eros", "name": "433 EROS", "shape": "peanut", "ore": "iridium", "bonus": {"iridium": 10, "ferrite": 20}, "fact": "Ortası daralan, uzun ve düzensiz bir gövde.", "source": "https://www.jpl.nasa.gov/images/pia02491-eros-surface-morphology/"},
	{"id": "itokawa", "name": "25143 ITOKAWA", "shape": "bilobe", "ore": "ferrite", "bonus": {"ferrite": 35, "cobalt": 2}, "fact": "Birbirine bağlı baş ve gövdeyi andıran iki lob.", "source": "https://science.nasa.gov/solar-system/asteroids/25143-itokawa/"},
	{"id": "steins", "name": "2867 ŠTEINS", "shape": "diamond", "ore": "cobalt", "bonus": {"cobalt": 5, "iridium": 6}, "fact": "Elmas biçimi ve büyük çarpma krateriyle tanınır.", "source": "https://www.esa.int/Science_Exploration/Space_Science/Asteroid_Steins_hidden_gems"}
]

static func outline(type: String, count: int, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var result = PackedFloat32Array()
	for i in count:
		var a = float(i) * TAU / count
		var r = rng.randf_range(0.89, 1.05)
		if type in ["peanut", "bilobe"]: r *= 0.72 + 0.28 * cos(a * 2)
		elif type in ["diamond", "top"]: r *= 0.83 + 0.17 * absf(cos(a * 2))
		elif type == "shard": r *= 0.65 + absf(cos(a)) * 0.35
		result.append(r)
	return result
