class_name VoidCreatures
extends RefCounted

const STYLES = {"manta":"ray", "leech":"crawler", "jelly":"bell", "bloom":"petal", "eel":"eel", "urchin":"urchin"}
static var textures: Dictionary = {}

static func art(kind: String) -> Texture2D:
	if not textures.has(kind):
		var folder := "revision195" if kind in ["manta", "leech"] else "revision196"
		textures[kind] = load("res://assets/%s/creatures/%s_v1.webp" % [folder, kind])
	return textures[kind]

static func draw(painter, entity: Dictionary) -> void:
	var texture := art(entity.kind)
	var tint := Color.WHITE.lerp(Color("ffe4ba"), clampf(float(entity.hit) * 3, 0, .45))
	CreatureMotion.draw(painter, entity, texture, STYLES[entity.kind], Vector2(96, 64), tint)
