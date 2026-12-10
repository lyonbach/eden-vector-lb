extends SceneTree

var passed := 0
var failed := 0
var game

func _initialize() -> void:
	call_deferred("tests")

func check(ok: bool, description: String) -> void:
	if ok: passed += 1
	else: failed += 1; push_error("FAIL " + description)

func play(action: String, argument: String = "") -> void:
	game._on_action(action, argument)

func tap(control: Control) -> void:
	var point = control.get_global_transform_with_canvas() * (control.size * 0.5)
	for down in [true, false]:
		var event = InputEventScreenTouch.new()
		event.pressed = down
		event.position = point
		root.push_input(event, true)

func create_player(name: String) -> String:
	play("profiles")
	game.ui.widgets.player_input.text = name
	play("profile_create")
	return game.player_id

func open_game() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.profiles_enabled = true
	game.animate_transitions = false
	root.add_child(game)
	game.world.set_physics_process(false)

func check_renamed_save_paths(base: String) -> void:
	var new_root := base.path_join("Eden Vector")
	var previous_root := base.path_join(SaveStore.LEGACY_ROOT)
	DirAccess.make_dir_recursive_absolute(new_root)
	var desktop_source := previous_root.path_join(SaveStore.LEGACY_DATA_FOLDER)
	var pilot_id := "100000000000000000000001"
	SaveStore.directory_override = desktop_source
	SaveStore.write("players", {"players": [{"id": pilot_id, "name": "Migration"}]})
	SaveStore.write("active", {"galaxy": 17}, pilot_id)
	SaveStore.write("active", {"galaxy": 18}, pilot_id)
	SaveSlots.write(1, "Migration checkpoint", {"run": {"galaxy": 12}, "world": {}}, pilot_id)
	var backup := "players/".path_join(pilot_id).path_join("active.sav.bak")
	var digest := FileAccess.get_sha256(desktop_source.path_join(backup))
	var desktop_target := SaveStore.resolve_data_directory(new_root, SaveStore.DATA_FOLDER, SaveStore.LEGACY_DATA_FOLDER, true)
	SaveStore.directory_override = desktop_target
	check(desktop_target == new_root.path_join(SaveStore.DATA_FOLDER) and not DirAccess.dir_exists_absolute(desktop_source)
		and PlayerProfiles.rows().size() == 1 and SaveStore.read("active", pilot_id).galaxy == 18
		and SaveSlots.rows(pilot_id)[1].name == "Migration checkpoint"
		and not digest.is_empty() and FileAccess.get_sha256(desktop_target.path_join(backup)) == digest,
		"Renamed desktop store keeps the profile index, active run, named save and backup bytes")

	# A sandboxed platform upgrades only the directory inside its own app data root.
	var app_root := base.path_join("mobile")
	var mobile_source := app_root.path_join(SaveStore.LEGACY_DATA_FOLDER)
	SaveStore.directory_override = mobile_source
	SaveStore.write("preferences", {"language": "en"})
	var mobile_target := SaveStore.resolve_data_directory(app_root, SaveStore.DATA_FOLDER, SaveStore.LEGACY_DATA_FOLDER, false)
	SaveStore.directory_override = mobile_target
	check(mobile_target == app_root.path_join(SaveStore.DATA_FOLDER) and SaveStore.read("preferences").language == "en",
		"Mobile-style directory migration works inside the original app container")

	var flow_source := previous_root.path_join(SaveStore.LEGACY_FLOW_TEST_FOLDER)
	SaveStore.directory_override = flow_source
	SaveStore.write("active", {"galaxy": 51})
	var flow_target := SaveStore.resolve_data_directory(new_root, SaveStore.FLOW_TEST_FOLDER, SaveStore.LEGACY_FLOW_TEST_FOLDER, true)
	SaveStore.directory_override = flow_target
	check(flow_target == new_root.path_join(SaveStore.FLOW_TEST_FOLDER) and SaveStore.read("active").galaxy == 51,
		"The F6 store migrates independently from the normal profiles")

	SaveStore.directory_override = desktop_source
	SaveStore.write("profile", {"old_copy": true})
	check(SaveStore.resolve_data_directory(new_root, SaveStore.DATA_FOLDER, SaveStore.LEGACY_DATA_FOLDER, true) == desktop_target
		and SaveStore.read("profile").get("old_copy", false), "An existing Eden Vector store takes priority over a separate legacy copy")

	var blocked_root := base.path_join("blocked")
	var blocked_source := blocked_root.path_join(SaveStore.LEGACY_DATA_FOLDER)
	SaveStore.directory_override = blocked_source
	SaveStore.write("preferences", {"language": "tr"})
	var blocker := FileAccess.open(blocked_root.path_join(SaveStore.DATA_FOLDER), FileAccess.WRITE)
	blocker.close()
	check(SaveStore.resolve_data_directory(blocked_root, SaveStore.DATA_FOLDER, SaveStore.LEGACY_DATA_FOLDER, false) == blocked_source
		and SaveStore.read("preferences").language == "tr", "A blocked move leaves the old store available")
	SaveStore.directory_override = ""
	PlayerProfiles.remove_directory(base)

func tests() -> void:
	check_renamed_save_paths(ProjectSettings.globalize_path("res://tests/.tmp/eden-vector-paths-%d" % Time.get_ticks_usec()))
	SaveStore.directory_override = "res://tests/.tmp/pilots-%d" % Time.get_ticks_usec()
	var legacy = RunState.create("aegis")
	legacy.score = 275
	legacy.fleet_risk = true
	var world = FlightWorld.new()
	root.add_child(world)
	world.begin(legacy)
	var saved = {"phase": "paused", "run": legacy.serialize(), "world": world.snapshot()}
	world.free()
	SaveStore.write("preferences", {"difficulty": "explorer", "language": "en", "sound": false})
	SaveStore.write("profile", {"best_score": 275, "ships": ["kestrel", "aegis", "ravager"]})
	SaveStore.write("active", saved)
	SaveStore.write("manual", saved)
	SaveSlots.write(2, "Mert’s checkpoint", saved)

	open_game()
	check(game.ui.screens.profiles.visible and game.player_id.is_empty(), "Launch requires the profile picker")
	play("continue")
	check(game.run == null and not game.audio.music_enabled and not game.audio.effects_enabled, "No profile can access a save; legacy mute applies to both switches")
	play("music")
	check(game.audio.music_enabled and not game.audio.effects_enabled, "Music can be enabled separately")
	play("sound")
	play("music")
	check(not game.audio.music_enabled and game.audio.effects_enabled, "Effects can be enabled separately")
	var mert = create_player("Mert")
	check(PlayerProfiles.valid_id(mert) and game.player_name == "Mert" and not game.ui.screens.profiles.visible, "Creating a nickname selects that profile")
	check(game.selected_difficulty == "explorer" and SaveStore.read("active").is_empty(), "Only the first profile receives legacy files and difficulty")
	check(SaveStore.read("manual", mert) == saved and SaveSlots.rows(mert)[2].name == "Mert’s checkpoint", "Manual saves and their names migrate")
	play("continue")
	check(game.run.ship_id == "aegis" and game.run.score == 275 and game.run.fleet_risk, "Older saves retain their historical fleet rules")
	game.run.stage = 2
	game.run.route = 1
	game.set_phase("hangar")
	var test_save_directory := SaveStore.directory_override
	SaveStore.directory_override = test_save_directory.path_join("players.sav")
	tap(game.ui.widgets.hangar_main_menu)
	check(game.phase == "hangar", "The game stays at the station if the active session cannot be saved")
	SaveStore.directory_override = test_save_directory
	tap(game.ui.widgets.hangar_main_menu)
	var station_save := SaveStore.read("active", mert)
	check(game.phase == "menu" and station_save.phase == "hangar" and station_save.run.stage == 2 and station_save.run.route == 1,
		"Main Menu saves the current pilot at the station before leaving")
	play("story_replay")
	check(game.ui.widgets.cinematic_rows.get_child_count() == 2, "The first pilot can see the story point reached in their own campaign")
	play("archive_close")

	var nova = create_player("Nova")
	check(nova != mert and game.run == null and game.world.run == null and game.selected_difficulty == "standard", "Switching clears live pilot state and loads the new default")
	check(not game.has_manual_save() and SaveStore.read("active", nova).is_empty() and game.profile.best_score == 0, "New pilot has no inherited progress or saves")
	play("story_replay")
	check(game.ui.widgets.cinematic_rows.get_child_count() == 1, "A new pilot does not inherit the first pilot's unlocked films")
	play("archive_close")
	play("profiles")
	game.ui.widgets.player_input.text = " nOvA "
	play("profile_create")
	check(PlayerProfiles.rows().size() == 2 and game.ui.widgets.profile_error.text == Loc.t("BU RUMUZ ZATEN KULLANILIYOR"), "A duplicate nickname is rejected visibly")
	play("profiles_close")
	play("start")
	play("difficulty", "hardest")
	play("start_selected")
	check(game.run.difficulty_id == "hardest" and game.run.fleet_risk, "Hardest has fleet loss at the start of a real new voyage")
	game.finish_story()
	game.run.score = 1200
	game.pause_game()
	game.ui.widgets.save_names[0].text = "Nova’s checkpoint"
	check(game.save_named(0) and SaveSlots.rows(nova)[0].name == "Nova’s checkpoint", "Named checkpoints are written only under the current pilot")
	play("menu")
	play("scores")
	var ranks = PlayerProfiles.leaderboard()
	check(game.ui.screens.scores.visible and ranks[0].id == nova and ranks[0].score == 1980 and ranks[1].score == 275,
		"Local leaderboard ranks pilots by their best difficulty-weighted score")
	check(ranks[0].record_difficulty == "hardest" and ranks[1].record_difficulty == "standard",
		"Leaderboard shows the historical record difficulty instead of the most recent new-game selection")
	var hard_row: Control = game.ui.widgets.score_rows.get_child(0)
	check(hard_row.get_child(2).text == Loc.t(Difficulty.rules("hardest").title)
		and hard_row.get_child(1).get_rect().end.x <= hard_row.get_child(2).position.x
		and hard_row.get_child(2).get_rect().end.x + GameUI.SCORE_COLUMN_GAP <= hard_row.get_child(3).position.x,
		"Translated difficulty has its own column between pilot and score")
	check(PlayerProfiles.record_difficulty({"best_score":275}, 275).is_empty(), "Old scores with no mode evidence stay unlabeled")
	check(PlayerProfiles.record_difficulty({"schema":3,"difficulty_records":{"extreme":{"best":275}}}, 275) == "hardest",
		"Legacy Extreme scores are displayed as Hardest")
	check(PlayerProfiles.record_difficulty({"schema":4,"difficulty_records":{"standard":{"best":275},"extreme":{"best":275}}}, 275) == "extreme",
		"Equal record scores display the hardest matching difficulty")
	play("scores_close")
	play("profiles")
	await process_frame
	await process_frame
	tap(game.ui.widgets.profile_rows.get_child(0).get_child(0))
	check(game.player_id == mert, "A touch on a profile row selects the named pilot")
	play("continue")
	check(game.phase == "hangar" and game.run.stage == 2 and game.run.route == 1,
		"Switching back to the first pilot resumes at the exact station")
	tap(game.ui.widgets.hangar_main_menu)
	play("load_manual")
	play("load_named", "2")
	check(game.run != null and game.run.score == 275 and SaveSlots.rows(mert)[0].data.is_empty() and game.ui.save_name_drafts.is_empty(), "Returning to the first pilot restores their own save and clears old slot drafts")
	play("menu")
	play("story_replay")
	check(game.ui.widgets.cinematic_rows.get_child_count() == 2, "Loading an older named save does not relock a film already reached by this pilot")
	play("archive_close")
	var legacy_unlocks := CinematicArchive.entries(CinematicArchive.restore_progress({"stages": 20}, "legacy-test", false))
	check(legacy_unlocks.any(func(film): return film.id == "quarantine_code")
		and not legacy_unlocks.any(func(film): return film.id == "living_nebula"), "Legacy progress never infers an untraveled asteroid belt")

	for index in Difficulty.ORDER.size():
		var mode = Difficulty.ORDER[index]
		var voyage = RunState.create("kestrel", {}, mode)
		check(voyage.fleet_risk == (index >= 2) and RunState.restore(voyage.serialize()).fleet_risk == (index >= 2), "Fleet loss round-trips for " + mode)
		if index > 0:
			var lower = Difficulty.rules(Difficulty.ORDER[index - 1])
			var current = Difficulty.rules(mode)
			check(current.damage > lower.damage and current.health > lower.health and current.tempo > lower.tempo, "Each difficulty increases actual pressure")
		game.run = voyage
		game.world.begin(voyage)
		game.set_phase("flight")
		game._on_defeat()
		check(voyage.lost_ships.has("kestrel") == (index >= 2), "Actual destruction applies the fleet rule for " + mode)
		game.set_phase("menu")
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		if locale == "tr": continue
		for mode in Difficulty.ORDER:
			check(Loc.messages.has(Difficulty.rules(mode).title) and Loc.messages.has(Difficulty.rules(mode).description), "Difficulty label and description supplied for " + locale)

	play("profiles")
	play("profile_delete_confirm")
	check(PlayerProfiles.rows().size() == 2, "Direct confirmation cannot bypass the warning")
	await process_frame
	await process_frame
	tap(game.ui.widgets.profile_rows.get_child(1).get_child(1))
	check(game.ui.screens.profile_delete.visible and game.ui.widgets.delete_player_name.text == "Nova", "Warning names the correct pilot")
	play("profile_delete_cancel")
	check(not game.ui.screens.profile_delete.visible and not SaveStore.read("active", nova).is_empty(), "Cancel keeps the pilot and all files")
	play("profile_delete_request", nova)
	play("profile_delete_confirm")
	check(PlayerProfiles.find(nova).is_empty() and not DirAccess.dir_exists_absolute(SaveStore.folder(nova)),
		"Confirmed deletion removes the pilot directory, including backups and standings")
	check(SaveSlots.rows(mert)[2].name == "Mert’s checkpoint" and game.player_id == mert, "Deleting another pilot cannot touch the active pilot")
	play("profile_delete_request", mert)
	play("profile_delete_confirm")
	check(game.player_id.is_empty() and game.ui.screens.profiles.visible and PlayerProfiles.leaderboard().is_empty(), "Deleting the active pilot returns to the picker and clears their score")
	var fresh = create_player("Mert")
	check(fresh != mert and SaveStore.read("active", fresh).is_empty(), "Reusing a deleted nickname never resurfaces its previous save")
	play("story_replay")
	check(game.ui.widgets.cinematic_rows.get_child_count() == 1, "Reusing a deleted nickname never restores its old film archive")
	game.queue_free()
	await process_frame

	open_game()
	check(game.ui.screens.profiles.visible and game.player_id.is_empty() and PlayerProfiles.rows().size() == 1,
		"Relaunch still asks for a profile and shows only remaining pilots")
	check(not game.audio.music_enabled and game.audio.effects_enabled, "Independent audio settings survive relaunch")
	game.queue_free()
	await process_frame
	PlayerProfiles.remove_directory(SaveStore.folder())
	print("PLAYER PROFILE TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
