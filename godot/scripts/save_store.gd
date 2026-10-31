class_name SaveStore
extends RefCounted

const VERSION = 1
static var directory_override: String = ""

static func folder() -> String:
	return directory_override if not directory_override.is_empty() else "user://galaxy_miner"

static func write(slot: String, data: Dictionary) -> bool:
	var path = ProjectSettings.globalize_path(folder())
	if DirAccess.make_dir_recursive_absolute(path) != OK:
		return false
	var target = path.path_join(slot + ".sav")
	var temp = target + ".tmp"
	var file = FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_var({"version": VERSION, "data": data}, false)
	file.flush()
	file.close()
	if FileAccess.file_exists(target):
		if FileAccess.file_exists(target + ".bak"):
			DirAccess.remove_absolute(target + ".bak")
		if DirAccess.rename_absolute(target, target + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(temp, target) == OK

static func read(slot: String) -> Dictionary:
	var target = folder().path_join(slot + ".sav")
	for suffix in ["", ".bak"]:
		if not FileAccess.file_exists(target + suffix):
			continue
		var file = FileAccess.open(target + suffix, FileAccess.READ)
		if file == null or file.get_length() < 8:
			continue
		var envelope = file.get_var(false)
		file.close()
		if envelope is Dictionary and envelope.get("version") == VERSION and envelope.get("data") is Dictionary:
			return envelope.data
	return {}
