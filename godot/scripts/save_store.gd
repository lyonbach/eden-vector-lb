class_name SaveStore
extends RefCounted

const VERSION = 1
const DATA_FOLDER := "eden_vector"
const FLOW_TEST_FOLDER := "eden_vector_flow13_test"
const FLOW_TEST_DIR := "user://" + FLOW_TEST_FOLDER
const LEGACY_ROOT := "Galaxy Miner"
const LEGACY_DATA_FOLDER := "galaxy_miner"
const LEGACY_FLOW_TEST_FOLDER := "galaxy_miner_flow13_test"
static var directory_override: String = ""

static func folder(player_id: String = "") -> String:
	var base := directory_override
	if base.is_empty() or base == FLOW_TEST_DIR:
		var flow_test := base == FLOW_TEST_DIR
		base = resolve_data_directory(OS.get_user_data_dir(),
			FLOW_TEST_FOLDER if flow_test else DATA_FOLDER,
			LEGACY_FLOW_TEST_FOLDER if flow_test else LEGACY_DATA_FOLDER,
			OS.has_feature("desktop"))
	return base if player_id.is_empty() else base.path_join("players").path_join(player_id)

static func resolve_data_directory(root: String, current: String, legacy: String, desktop: bool) -> String:
	var target := root.path_join(current)
	if DirAccess.dir_exists_absolute(target):
		return target
	var candidates := [root.path_join(legacy)]
	if desktop:
		candidates.append(root.trim_suffix("/").get_base_dir().path_join(LEGACY_ROOT).path_join(legacy))
	for source: String in candidates:
		if not DirAccess.dir_exists_absolute(source):
			continue
		# Move the whole store so profile indexes, named slots and backups stay together.
		if DirAccess.rename_absolute(source, target) == OK or DirAccess.dir_exists_absolute(target):
			return target
		return source
	return target

static func write(slot: String, data: Dictionary, player_id: String = "") -> bool:
	var path = ProjectSettings.globalize_path(folder(player_id))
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

static func read(slot: String, player_id: String = "") -> Dictionary:
	var target = folder(player_id).path_join(slot + ".sav")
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

static func erase(slot: String, player_id: String = "") -> bool:
	var target = ProjectSettings.globalize_path(folder(player_id).path_join(slot + ".sav"))
	var removed = true
	for suffix in [".bak", ".tmp", ""]:
		if FileAccess.file_exists(target + suffix) and DirAccess.remove_absolute(target + suffix) != OK:
			removed = false
	return removed
