class_name PlayerProfiles
extends RefCounted

const INDEX = "players"
const NAME_LENGTH = 24

static func registry() -> Dictionary:
	var data = SaveStore.read(INDEX)
	if not data.get("players") is Array: data.players = []
	if not data.get("pending") is Array: data.pending = []
	return data

static func valid_id(id: String) -> bool:
	return id.length() == 24 and id.is_valid_hex_number() and not id.begins_with("+") and not id.begins_with("-")

static func rows() -> Array:
	var players: Array = []
	for value in registry().players:
		if not value is Dictionary or not value.get("name") is String: continue
		var id = str(value.get("id", ""))
		if valid_id(id) and DirAccess.dir_exists_absolute(SaveStore.folder(id)):
			players.append(value)
	return players

static func find(id: String) -> Dictionary:
	for player in rows():
		if player.id == id: return player
	return {}

static func name_for_entry(value: String) -> String:
	return value.replace("\n", " ").replace("\r", " ").replace("\t", " ").strip_edges().left(NAME_LENGTH).strip_edges()

static func create(input: String) -> Dictionary:
	var name = name_for_entry(input)
	if name.is_empty(): return {"error": "RUMUZ GİR"}
	for player in rows():
		if player.name.nocasecmp_to(name) == 0: return {"error": "BU RUMUZ ZATEN KULLANILIYOR"}
	var data = registry()
	var id = Crypto.new().generate_random_bytes(12).hex_encode()
	var directory = SaveStore.folder(id)
	if not valid_id(id) or DirAccess.dir_exists_absolute(directory):
		return {"error": "PROFİL OLUŞTURULAMADI"}
	if not SaveStore.write("profile", {}, id):
		return {"error": "PROFİL OLUŞTURULAMADI"}
	var migrate = not bool(data.get("legacy_migrated", false))
	if migrate and not copy_legacy(id):
		remove_directory(directory)
		return {"error": "PROFİL OLUŞTURULAMADI"}
	data.players.append({"id": id, "name": name})
	data.legacy_migrated = true
	data.legacy_cleanup = migrate or bool(data.get("legacy_cleanup", false))
	if not SaveStore.write(INDEX, data):
		remove_directory(directory)
		return {"error": "PROFİL OLUŞTURULAMADI"}
	cleanup()
	return {"id": id, "name": name}

static func delete(id: String) -> bool:
	if find(id).is_empty(): return false
	var data = registry()
	data.players = data.players.filter(func(player): return not player is Dictionary or player.get("id") != id)
	data.pending.append(id)
	if not SaveStore.write(INDEX, data): return false
	cleanup()
	return true

static func leaderboard() -> Array:
	var ranks = rows()
	for player in ranks:
		var profile := SaveStore.read("profile", player.id)
		player.score = maxi(0, int(profile.get("best_score", 0)))
		player.record_difficulty = record_difficulty(profile, player.score)
	ranks.sort_custom(func(a, b):
		if a.score != b.score: return a.score > b.score
		return a.name.naturalnocasecmp_to(b.name) < 0)
	return ranks

static func record_difficulty(profile: Dictionary, score: int) -> String:
	var records = profile.get("difficulty_records", {})
	if score <= 0 or not records is Dictionary: return ""
	var hardest_match := -1
	var legacy := int(profile.get("schema", 0)) < 4
	for id in records:
		var record = records[id]
		if not Difficulty.MODES.has(id) or not record is Dictionary or int(record.get("best", 0)) != score:
			continue
		var mode: String = "hardest" if legacy and id == "extreme" else id
		hardest_match = maxi(hardest_match, Difficulty.ORDER.find(mode))
	return Difficulty.ORDER[hardest_match] if hardest_match >= 0 else ""

static func legacy_slots() -> Array[String]:
	var slots: Array[String] = ["profile", "active", "manual", "checkpoint"]
	for i in SaveSlots.COUNT:
		slots.append(SaveSlots.key(i))
	return slots

static func has_legacy_progress() -> bool:
	if bool(registry().get("legacy_migrated", false)): return false
	for slot in legacy_slots():
		if not SaveStore.read(slot).is_empty(): return true
	return false

static func copy_legacy(id: String) -> bool:
	for slot in legacy_slots():
		var saved = SaveStore.read(slot)
		if not saved.is_empty() and not SaveStore.write(slot, saved, id): return false
	var previous = SaveStore.read("preferences")
	return not previous.has("difficulty") or SaveStore.write("preferences", {"difficulty": previous.difficulty,"difficulty_version":int(previous.get("difficulty_version",0))}, id)

static func cleanup() -> void:
	var data = registry()
	var changed = false
	if bool(data.get("legacy_cleanup", false)):
		var complete = true
		for slot in legacy_slots():
			if not SaveStore.erase(slot): complete = false
		if complete:
			data.legacy_cleanup = false
			changed = true
	var pending: Array = []
	for item in data.pending:
		var id = str(item)
		if valid_id(id) and not remove_directory(SaveStore.folder(id)): pending.append(id)
	if pending != data.pending:
		data.pending = pending
		changed = true
	if changed: SaveStore.write(INDEX, data)

static func remove_directory(path: String) -> bool:
	var folder = DirAccess.open(path)
	if folder == null: return not DirAccess.dir_exists_absolute(path)
	for file in folder.get_files():
		if folder.remove(file) != OK: return false
	for child in folder.get_directories():
		if folder.is_link(child):
			if folder.remove(child) != OK: return false
		elif not remove_directory(path.path_join(child)): return false
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK
