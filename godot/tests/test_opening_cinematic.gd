extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("test")

func check(condition: bool, description: String) -> void:
	if condition: return
	failures += 1
	push_error("FAIL " + description)

func test() -> void:
	SaveStore.directory_override = "res://tests/.tmp/opening-%d" % Time.get_ticks_usec()
	var game = load("res://scenes/main.tscn").instantiate()
	game.cinematic_enabled = true
	game.animate_transitions = false
	root.add_child(game)
	var cinematic: OpeningCinematic = game.ui.opening
	var existing = {"run": {"ship_id": "kestrel"}, "test_marker": 107}
	SaveStore.write("active", existing)
	var tested_lines: Array[String] = []
	for locale in Loc.LANGUAGES:
		game._on_action("language", locale)
		game._on_action("settings_close", "")
		game._on_action("story_replay", "")
		check(cinematic.visible and cinematic.player.is_playing(), "Hikâye starts the video in " + locale)
		check(game.ui.opening_skip.text == Loc.t("ATLA"), "The touch button is localized in " + locale)
		check(cinematic.lines.size() == 16 and cinematic.text_at(2.0) != "" and cinematic.text_at(58.0) != "",
			"All narrator and radio captions are available in " + locale)
		check(cinematic.text_at(1.5) == "" and cinematic.text_at(5.35) == "", "Cues end in silence")
		tested_lines.append(cinematic.text_at(2.0))
		game.ui.opening_skip.pressed.emit()
		check(game.phase == "menu" and not cinematic.visible and SaveStore.read("active") == existing,
			"Skipping menu replay leaves the voyage untouched")
	check(tested_lines.size() == 6 and Array(tested_lines).count(tested_lines[0]) == 1,
		"The displayed captions use the active language")

	for settings in [[true, true, 0], [false, true, 1], [true, false, 2], [false, false, 0]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game._on_action("story_replay", "")
		check(cinematic.player.audio_track == settings[2] and (cinematic.player.volume > 0) == (settings[0] or settings[1]),
			"Movie selects the mix that matches both audio toggles")
		game.finish_story()

	game.start_run()
	var run_id: String = game.run.run_id
	check(game.phase == "story" and game.story_kind == "opening" and not game.world.active
		and SaveStore.read("active").story_kind == "opening", "A new voyage pauses on the movie and can be resumed")
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible and game.run.run_id == run_id, "Continuing an interrupted opening replays the movie")
	var test_panel = load("res://tools/flow_test_panel.gd").new()
	test_panel.main = game
	root.add_child(test_panel)
	test_panel.toggle()
	var held_position = cinematic.player.stream_position
	await create_timer(.12).timeout
	check(cinematic.player.paused and absf(cinematic.player.stream_position - held_position) < .05,
		"F2 test help pauses the movie instead of hiding a running cinematic")
	test_panel.step()
	check(game.phase == "story" and cinematic.visible, "F6 cannot skip a movie behind open test help")
	test_panel.toggle()
	check(not cinematic.player.paused, "Closing F2 test help resumes the same cinematic")
	var cargo_before_skip = game.run.cargo.duplicate(true)
	test_panel.step()
	check(game.phase == "flight" and not cinematic.visible and game.run.run_id == run_id
		and game.run.cargo == cargo_before_skip, "F6 skips only the cinematic and keeps the same voyage and minerals")
	game.start_intro("flight")
	cinematic.player.speed_scale = 4.0
	await create_timer(0.55).timeout
	check(cinematic.player.stream_position >= 1.6 and not cinematic.caption.text.is_empty(),
		"The caption follows the real playback clock")
	var position = cinematic.player.stream_position
	root.size = Vector2i(1200, 540)
	await process_frame
	check(cinematic.visible and cinematic.player.stream_position >= position, "Resizing keeps the movie and captions in sync")
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(cinematic.player.paused, "Backgrounding pauses movie and audio together")
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not cinematic.player.paused, "Foregrounding resumes the same movie")
	cinematic.player.speed_scale = 1.0
	cinematic.player.stream_position = 68.25
	await create_timer(3.5).timeout
	check(game.phase == "flight" and not cinematic.visible and SaveStore.read("active").phase == "flight",
		"The natural end starts flight and saves the new checkpoint")
	test_panel.queue_free()
	game.queue_free()
	await process_frame
	PlayerProfiles.remove_directory(SaveStore.folder())
	print("OPENING CINEMATIC TESTS: %d failures" % failures)
	quit(1 if failures else 0)
