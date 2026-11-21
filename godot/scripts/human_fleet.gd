class_name HumanFleet
extends RefCounted

const POSE = preload("res://data/human_pose_v2.tres")
const COLORS = ["65c2bd","8ca7d3","e1684a","d9b58a","86b99b","8eb9ed","d96368","d8bb89","a99bd1","a6c59e","90b1cd","e4b6b4","bc9eaf","b6c190","8dc1c7","81a8cc","dca06b","c3a6af","7ac0ab","d8c391"]
static var support_cache: Dictionary={}

static func texture(id: String) -> Texture2D:
	var path="res://assets/ships/"+id+"_v2.webp"
	return load(path if ResourceLoader.exists(path) else "res://assets/ships/"+id+".svg")

static func accent(generation: int) -> Color:
	return Color(COLORS[posmod(generation-1,COLORS.size())])

static func engines(id: String) -> Array:
	return POSE.get_meta("engines",{}).get(id,[Vector2(-124,-24),Vector2(-124,24)])

static func support(kind: String) -> Texture2D:
	if not support_cache.has(kind):
		var path="res://assets/ships/"+kind+"_v2.webp"
		if not ResourceLoader.exists(path):return null
		support_cache[kind]=load(path)
	return support_cache[kind]

static func clear_cache() -> void:
	support_cache.clear()
