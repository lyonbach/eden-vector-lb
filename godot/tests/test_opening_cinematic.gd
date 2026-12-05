extends SceneTree

class PlaybackTestGame extends "res://scripts/main.gd":
	func _notification(what: int) -> void:
		if what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_FOCUS_OUT]: return
		super._notification(what)

	func exercise_focus(what: int) -> void:
		super._notification(what)

var failures := 0

func _initialize() -> void:
	call_deferred("test")

func check(condition: bool, description: String) -> void:
	if condition: return
	failures += 1
	push_error("FAIL " + description)

func archive_ids(game) -> Array:
	return CinematicArchive.entries(int(game.profile.get("cinematic_progress", 0))).map(func(film): return film.id)

func wait_until(condition: Callable, seconds: float) -> void:
	var deadline := Time.get_ticks_msec() + roundi(seconds * 1000.0)
	while not condition.call() and Time.get_ticks_msec() < deadline:
		await process_frame

func play_ending(cinematic: OpeningCinematic, position: float) -> void:
	await wait_until(func(): return cinematic.player.stream_position > .15, 7.0)
	cinematic.player.stream_position = position
	await wait_until(func(): return not cinematic.visible, 10.0)

func test() -> void:
	SaveStore.directory_override = "res://tests/.tmp/opening-%d" % Time.get_ticks_usec()
	var game = load("res://scenes/main.tscn").instantiate()
	game.set_script(PlaybackTestGame)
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
		check(game.ui.screens.cinematic_archive.visible and game.ui.widgets.cinematic_rows.get_child_count() == 1,
			"A new profile sees only the opening in " + locale)
		game._on_action("archive_watch", "pod_map")
		check(not cinematic.visible, "A direct request cannot play a locked film in " + locale)
		game._on_action("archive_watch", "opening")
		check(cinematic.visible and cinematic.player.is_playing(), "The archive starts the video in " + locale)
		check(game.ui.opening_skip.text == ExpeditionText.t("back"), "The touch button is localized in " + locale)
		check(cinematic.lines.size() == 16 and cinematic.text_at(2.0) != "" and cinematic.text_at(58.0) != "",
			"All narrator and radio captions are available in " + locale)
		check(cinematic.text_at(1.5) == "" and cinematic.text_at(5.35) == "", "Cues end in silence")
		tested_lines.append(cinematic.text_at(2.0))
		game.ui.opening_skip.pressed.emit()
		check(game.phase == "menu" and game.ui.screens.cinematic_archive.visible and not cinematic.visible and SaveStore.read("active") == existing,
			"Skipping menu replay leaves the voyage untouched")
	check(tested_lines.size() == 6 and Array(tested_lines).count(tested_lines[0]) == 1,
		"The displayed captions use the active language")

	for settings in [[true, true, 0], [false, true, 1], [true, false, 2], [false, false, 0]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game._on_action("story_replay", "")
		game._on_action("archive_watch", "opening")
		check(cinematic.player.audio_track == settings[2] and (cinematic.player.volume > 0) == (settings[0] or settings[1]),
			"Movie selects the mix that matches both audio toggles")
		game.ui.opening_skip.pressed.emit()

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
	await wait_until(func(): return cinematic.player.stream_position >= 1.6 and not cinematic.caption.text.is_empty(), 8.0)
	check(cinematic.player.stream_position >= 1.6 and not cinematic.caption.text.is_empty(),
		"The caption follows the real playback clock")
	var position = cinematic.player.stream_position
	root.size = Vector2i(1200, 540)
	await process_frame
	check(cinematic.visible and cinematic.player.stream_position >= position, "Resizing keeps the movie and captions in sync")
	game.exercise_focus(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(cinematic.player.paused, "Backgrounding pauses movie and audio together")
	game.exercise_focus(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not cinematic.player.paused, "Foregrounding resumes the same movie")
	cinematic.player.speed_scale = 1.0
	await play_ending(cinematic, 68.25)
	check(game.phase == "flight" and not cinematic.visible and SaveStore.read("active").phase == "flight",
		"The natural end starts flight and saves the new checkpoint")
	check(game.ui.widgets.banner_subtitle.text == "Atlas · " + ExpeditionText.t("atlas_first_briefing")
		and game.ui.banner_left > 7.0, "The first departure gives the player's selected language time to read the Atlas briefing")
	await test_pod_map(game, cinematic)
	await test_atlas_news(game, cinematic)
	await test_beyond_gate(game, cinematic)
	await test_orvex_signal(game, cinematic)
	await test_distant_colony(game, cinematic)
	await test_quarantine_code(game, cinematic)
	await test_colony_transport(game)
	await test_living_nebula(game, cinematic)
	await test_mining_cost(game, cinematic)
	await test_colony_lights(game, cinematic)
	await test_chapter_cinematic(game, cinematic, 9, "earth_reply", "Civilian transports", 17.0, 43.6)
	await test_chapter_cinematic(game, cinematic, 19, "last_order", "quarantine network", 27.0, 32.85)
	await test_chapter_cinematic(game, cinematic, 29, "nera_voice", "A faint human signal", 32.0, 38.6)
	await test_chapter_cinematic(game, cinematic, 39, "nera_legacy", "Nera's evacuation route", 19.0, 38.6)
	await test_chapter_cinematic(game, cinematic, 49, "fifty_galaxies", "shelter screens now show", 18.0, 43.6)
	await test_chapter_cinematic(game, cinematic, 59, "archive_first_lock", "the first lock", 14.0, 38.6)
	await test_chapter_cinematic(game, cinematic, 69, "orbit_reply", "confirmed liquid water", 17.5, 38.6)
	await test_chapter_cinematic(game, cinematic, 79, "before_final_jump", "ancient wardens", 29.4, 34.9)
	await test_chapter_cinematic(game, cinematic, 89, "new_home_sun", "The outer defenses fall", 24.0, 28.9)
	await test_archive(game, cinematic, test_panel)
	await test_campaign_finale(game, cinematic)
	await test_game_over(game, cinematic)
	test_panel.queue_free()
	game.audio.stop_all()
	game.queue_free()
	await process_frame
	await create_timer(.2).timeout
	PlayerProfiles.remove_directory(SaveStore.folder())
	print("OPENING CINEMATIC TESTS: %d failures" % failures)
	quit(1 if failures else 0)

func test_pod_map(game, cinematic: OpeningCinematic) -> void:
	game.run.stage = 1
	game.run.stage_resolved = true
	game.set_phase("stage_clear")
	game.save_game()
	check(not archive_ids(game).has("pod_map"), "The pod movie stays locked until the Stage 3 transition")
	game.next_stage()
	check(archive_ids(game).has("pod_map"), "Entering the movie's real story transition unlocks it")
	check(game.phase == "story" and game.run.stage == 2 and not game.world.active and game.audio.track.is_empty()
		and cinematic.visible and cinematic.player.stream.resource_path == "res://assets/cinematics/pod_map.ogv",
		"Continuing from Lost Pod plays the campaign movie before Stage 3")
	var pending = SaveStore.read("active")
	check(pending.phase == "story" and pending.story_kind == "event" and pending.story_payload == Story.stage_event(0, 1),
		"The interrupted movie uses the existing story checkpoint format")
	var captions: Array[String] = []
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "pod_map",
			"Continuing the event checkpoint restores the movie in " + locale)
		check(cinematic.lines.size() == 9 and cinematic.text_at(1.0).is_empty() and not cinematic.text_at(32.35).is_empty(),
			"The second movie has its own caption timings in " + locale)
		captions.append(cinematic.text_at(3.0))
	check(captions.size() == 6 and Array(captions).count(captions[0]) == 1,
		"The second movie shows the selected language")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	game._unhandled_key_input(escape)
	check(game.phase == "flight" and game.run.stage == 2 and not cinematic.visible,
		"Escape skips the movie to Stage 3")
	SaveStore.write("active", pending)
	game.cinematic_enabled = false
	game.set_phase("menu")
	check(game.load_game() and not cinematic.visible and game.ui.widgets.story_title.text.contains(Loc.t("KAPSÜLDEKİ HARİTA")),
		"The illustrated story remains available when playback is disabled")
	game.cinematic_enabled = true
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible, "Restoring the same event starts the movie again")
	if cinematic.visible:
		await play_ending(cinematic, 39.5)
	check(game.phase == "flight" and game.run.stage == 2 and not cinematic.visible and SaveStore.read("active").phase == "flight",
		"Finishing the second movie starts Stage 3 and saves progress")

func test_atlas_news(game, cinematic: OpeningCinematic) -> void:
	game.run.stage = 4
	game.run.stage_resolved = true
	game.set_phase("stage_clear")
	game.next_stage()
	check(game.phase == "story" and game.run.stage == 5 and not game.world.active
		and game.audio.track.is_empty() and cinematic.visible and cinematic.movie_id == "atlas_news",
		"Continuing from Atlas Convoy plays Atlas News before Stage 6")
	var checkpoint = SaveStore.read("active")
	check(checkpoint.phase == "story" and checkpoint.story_payload == Story.stage_event(0, 4),
		"Atlas News preserves the stage event checkpoint")
	var captions: Dictionary = {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "atlas_news",
			"Continuing Atlas News restores the movie in " + locale)
		check(cinematic.lines.size() == 8 and cinematic.text_at(1.0).is_empty()
			and not cinematic.text_at(27.2).is_empty() and cinematic.text_at(29.0).is_empty(),
			"Atlas News uses its own dialogue timings in " + locale)
		captions[cinematic.text_at(27.2)] = true
	check(captions.size() == Loc.LANGUAGES.size(), "Atlas News has a distinct closing caption in all supported languages")
	if cinematic.visible:
		await play_ending(cinematic, 28.0)
	check(game.phase == "flight" and game.run.stage == 5 and not cinematic.visible and SaveStore.read("active").phase == "flight",
		"Finishing Atlas News starts Stage 6 and saves progress")

func test_beyond_gate(game, cinematic: OpeningCinematic) -> void:
	game.run.stage = 8
	game.run.stage_resolved = true
	game.set_phase("stage_clear")
	game.next_stage()
	check(game.phase == "story" and game.run.stage == 9 and cinematic.visible and cinematic.movie_id == "beyond_gate"
		and not game.world.active and game.audio.track.is_empty(),
		"Continuing from the Relay plays Beyond the Gate before Stage 10")
	var checkpoint = SaveStore.read("active")
	check(checkpoint.phase == "story" and checkpoint.story_payload == Story.stage_event(0, 8),
		"Beyond the Gate preserves the stage event checkpoint")
	var closing_captions: Dictionary = {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "beyond_gate",
			"Continuing Beyond the Gate restores the movie in " + locale)
		check(cinematic.lines.size() == 6 and cinematic.text_at(24.14).is_empty()
			and not cinematic.text_at(24.17).is_empty(),
			"The Varkon caption follows the reveal in " + locale)
		closing_captions[cinematic.text_at(24.17)] = true
	check(closing_captions.size() == Loc.LANGUAGES.size(), "Beyond the Gate has six localized closing captions")
	if cinematic.visible:
		await play_ending(cinematic, 28.0)
	check(game.phase == "flight" and game.run.stage == 9 and not cinematic.visible and SaveStore.read("active").phase == "flight",
		"Finishing Beyond the Gate starts Stage 10 and saves progress")

func test_orvex_signal(game, cinematic: OpeningCinematic) -> void:
	game.run.galaxy = 1
	game.run.stage = 1
	game.run.stage_resolved = true
	game.set_phase("stage_clear")
	game.next_stage()
	check(game.phase == "story" and game.run.galaxy == 1 and game.run.stage == 2
		and cinematic.visible and cinematic.movie_id == "orvex_signal"
		and not game.world.active and game.audio.track.is_empty(),
		"Completing G002 Lost Pod plays Orvex's Signal before the Communications Relay")
	var checkpoint = SaveStore.read("active")
	check(checkpoint.phase == "story" and checkpoint.story_payload == Story.stage_event(1, 1),
		"Orvex's Signal saves the pending story event")
	var captions: Dictionary = {}
	for locale in Loc.LANGUAGES:
		cinematic.load_subtitles(locale, "res://data/cinematics/orvex_signal_subtitles.json")
		check(cinematic.lines.size() == 8 and cinematic.text_at(9.99).is_empty()
			and cinematic.text_at(10.0).begins_with("[")
			and not cinematic.text_at(14.03).is_empty() and cinematic.text_at(29.44).is_empty(),
			"Orvex's archive reveal and broadcast captions follow the edit in " + locale)
		captions[cinematic.text_at(27.01)] = true
	check(captions.size() == Loc.LANGUAGES.size(), "Orvex's Signal has localized closing captions")
	for settings in [[true, true, 0], [false, true, 1], [true, false, 2]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "orvex_signal"
			and cinematic.player.audio_track == settings[2],
			"Continuing Orvex's Signal selects audio track %d" % settings[2])
	game.ui.opening_skip.pressed.emit()
	check(game.phase == "flight" and game.run.galaxy == 1 and game.run.stage == 2 and not cinematic.visible,
		"Skipping Orvex's Signal starts the Communications Relay")
	SaveStore.write("active", checkpoint)
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible, "Restoring the pending event replays Orvex's Signal")
	if cinematic.visible:
		await play_ending(cinematic, 30.0)
	check(game.phase == "flight" and game.run.galaxy == 1 and game.run.stage == 2
		and not cinematic.visible and SaveStore.read("active").phase == "flight",
		"Finishing Orvex's Signal starts the Communications Relay and saves progress")

func test_distant_colony(game, cinematic: OpeningCinematic) -> void:
	game.run.galaxy = 1
	game.run.stage = 4
	game.run.stage_resolved = true
	game.set_phase("stage_clear")
	game.next_stage()
	check(game.phase == "story" and game.run.galaxy == 1 and game.run.stage == 5
		and cinematic.visible and cinematic.movie_id == "distant_colony"
		and not game.world.active and game.audio.track.is_empty(),
		"Completing G002 Atlas Convoy plays A Distant Colony before Living Traces")
	var checkpoint = SaveStore.read("active")
	check(checkpoint.phase == "story" and checkpoint.story_payload == Story.stage_event(1, 4),
		"A Distant Colony saves the pending event")
	var captions: Dictionary = {}
	for locale in Loc.LANGUAGES:
		cinematic.load_subtitles(locale, "res://data/cinematics/distant_colony_subtitles.json")
		check(cinematic.lines.size() == 3 and cinematic.text_at(8.54).is_empty()
			and not cinematic.text_at(8.55).is_empty() and cinematic.text_at(17.185).is_empty(),
			"The colony reply begins on its own shot in " + locale)
		captions[cinematic.text_at(8.55)] = true
	check(captions.size() == Loc.LANGUAGES.size(), "A Distant Colony has localized replies")
	for settings in [[true, true, 0], [false, true, 1], [true, false, 2]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "distant_colony"
			and cinematic.player.audio_track == settings[2],
			"Continuing A Distant Colony selects audio track %d" % settings[2])
	game.ui.opening_skip.pressed.emit()
	check(game.phase == "flight" and game.run.galaxy == 1 and game.run.stage == 5 and not cinematic.visible,
		"Skipping A Distant Colony starts Living Traces")
	SaveStore.write("active", checkpoint)
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible, "Restoring the pending event replays A Distant Colony")
	if cinematic.visible:
		await play_ending(cinematic, 17.0)
	check(game.phase == "flight" and game.run.galaxy == 1 and game.run.stage == 5
		and not cinematic.visible and SaveStore.read("active").phase == "flight",
		"Finishing A Distant Colony starts Living Traces and saves progress")

func test_quarantine_code(game, cinematic: OpeningCinematic) -> void:
	game.run.galaxy = 1
	game.run.stage = 8
	game.run.stage_resolved = true
	game.set_phase("stage_clear")
	game.next_stage()
	check(game.phase == "story" and game.run.stage == 9 and cinematic.visible
		and cinematic.movie_id == "quarantine_code" and not game.world.active,
		"Completing the G002 relay plays Quarantine Code before Gate Siege")
	var pending = SaveStore.read("active")
	check(pending.phase == "story" and pending.story_payload == Story.stage_event(1, 8),
		"Quarantine Code stores the existing story event")
	var captions: Dictionary = {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "quarantine_code",
			"Loading the pending relay event restores the movie in " + locale)
		check(cinematic.lines.size() == 5 and cinematic.text_at(10.19).is_empty()
			and not cinematic.text_at(10.20).is_empty() and cinematic.text_at(15.8).is_empty(),
			"Quarantine Code subtitles follow the announcement and Atlas's pause")
		captions[cinematic.text_at(10.20)] = true
	check(captions.size() == Loc.LANGUAGES.size(), "Quarantine Code has six distinct localized captions")
	for settings in [[true, true, 0], [false, true, 1], [true, false, 2]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.player.audio_track == settings[2],
			"Quarantine Code selects audio track %d" % settings[2])
	game.ui.opening_skip.pressed.emit()
	check(game.phase == "flight" and game.run.stage == 9 and not cinematic.visible,
		"Skipping Quarantine Code starts Gate Siege")
	SaveStore.write("active", pending)
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible, "Quarantine Code replays from its interrupted checkpoint")
	if cinematic.visible:
		await play_ending(cinematic, 20.75)
	check(game.phase == "flight" and game.run.stage == 9 and SaveStore.read("active").phase == "flight",
		"Finishing Quarantine Code starts Gate Siege and saves progress")

func test_living_nebula(game, cinematic: OpeningCinematic) -> void:
	game.run.galaxy = 1
	game.run.stage = Campaign.STAGES - 1
	game.run.stage_resolved = true
	game.set_phase("galaxy_clear")
	game.next_galaxy("keep")
	check(game.story_kind == "belt_warning" and game.run.in_belt and not cinematic.visible,
		"The G002 exit still shows the asteroid belt warning")
	check(not archive_ids(game).has("living_nebula"), "The arrival movie stays hidden during the asteroid belt")
	game.complete_story()
	game.complete_route()
	check(archive_ids(game).has("living_nebula"), "Crossing the belt unlocks the arrival movie")
	check(game.phase == "story" and game.run.galaxy == 2 and game.run.stage == 0
		and game.run.belt_completed and not game.run.in_belt and not game.world.active
		and cinematic.visible and cinematic.movie_id == "living_nebula" and game.audio.track.is_empty(),
		"Crossing the G002 belt plays The Living Nebula before the G003 hangar")
	var pending = SaveStore.read("active")
	check(pending.phase == "story" and pending.story_kind == "transmission" and pending.story_target == "hangar",
		"The Living Nebula stores a pending arrival checkpoint")
	var cargo: Dictionary = game.run.cargo.duplicate(true)
	game.cinematic_enabled = false
	game.set_phase("menu")
	Loc.configure("en")
	check(game.load_game() and game.phase == "story" and not cinematic.visible
		and game.ui.widgets.story_body.text.contains("lower corridor"), "The arrival fallback describes the same transport route as the film")
	game.cinematic_enabled = true
	var captions: Dictionary = {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "living_nebula",
			"Reloading a G003 arrival restores The Living Nebula in " + locale)
		check(cinematic.lines.size() == 4 and cinematic.text_at(20.0).is_empty()
			and not cinematic.text_at(25.3).is_empty() and cinematic.text_at(35.985).is_empty(),
			"The Living Nebula captions follow the four radio cues in " + locale)
		captions[cinematic.text_at(25.3)] = true
	check(captions.size() == Loc.LANGUAGES.size(), "The Living Nebula has six distinct localized captions")
	for settings in [[true, true, 0], [false, true, 1], [true, false, 2], [false, false, 0]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.player.audio_track == settings[2]
			and (cinematic.player.volume > 0) == (settings[0] or settings[1]),
			"The Living Nebula selects the mix that matches the audio toggles")
	game.ui.opening_skip.pressed.emit()
	check(game.phase == "hangar" and game.run.galaxy == 2 and game.run.cargo == cargo
		and Scenario.mission(2, game.run.stage) == "swarm" and not cinematic.visible,
		"Skipping The Living Nebula enters the G003 hangar before Living Traces")
	game.set_phase("menu")
	check(game.load_game() and game.phase == "hangar" and not cinematic.visible,
		"Continuing the completed arrival does not replay the movie")
	SaveStore.write("active", pending)
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible, "An interrupted G003 arrival can replay the movie")
	if cinematic.visible:
		await play_ending(cinematic, 38.6)
	check(game.phase == "hangar" and game.run.galaxy == 2 and not cinematic.visible
		and SaveStore.read("active").phase == "hangar", "The natural end saves the G003 hangar checkpoint")
	check(Story.transmission_cinematic(1).is_empty() and Story.transmission_cinematic(8).is_empty(),
		"Other galaxies keep their regular arrival transmissions")

func test_mining_cost(game, cinematic: OpeningCinematic) -> void:
	game.run.galaxy = 3
	game.run.stage = 1
	game.run.stage_resolved = true
	check(Scenario.mission(3, 1) == "ore", "G004 stage two is Rich Vein")
	game.set_phase("stage_clear")
	game.next_stage()
	check(game.phase == "story" and game.run.galaxy == 3 and game.run.stage == 2
		and cinematic.visible and cinematic.movie_id == "mining_cost"
		and not game.world.active and game.audio.track.is_empty(),
		"Completing the first G004 Rich Vein plays The Price of the Vein")
	var pending = SaveStore.read("active")
	check(pending.phase == "story" and pending.story_kind == "event" and pending.story_target == "flight"
		and pending.story_payload == Story.stage_event(3, 1),
		"The Price of the Vein saves the pending G004 event")
	var cargo: Dictionary = game.run.cargo.duplicate(true)
	game.cinematic_enabled = false
	game.set_phase("menu")
	Loc.configure("en")
	check(game.load_game() and game.phase == "story" and not cinematic.visible
		and game.ui.widgets.story_title.text == "THE PRICE OF THE VEIN"
		and game.ui.widgets.story_body.text.contains("Cartel ships stole the ore"),
		"The new event keeps a localized written fallback")
	game.cinematic_enabled = true
	var captions: Dictionary = {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "mining_cost",
			"The saved G004 event replays in " + locale)
		check(cinematic.lines.size() == 4 and cinematic.text_at(23.65).is_empty()
			and not cinematic.text_at(24.05).is_empty() and cinematic.text_at(36.68).is_empty(),
			"The Price of the Vein captions follow the four lines in " + locale)
		captions[cinematic.text_at(32.85)] = true
	check(captions.size() == Loc.LANGUAGES.size(), "The last line is localized in all six languages")
	for settings in [[true, true, 0], [false, true, 1], [true, false, 2], [false, false, 0]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.player.audio_track == settings[2]
			and (cinematic.player.volume > 0) == (settings[0] or settings[1]),
			"The Price of the Vein respects both audio settings")
	game.ui.opening_skip.pressed.emit()
	check(game.phase == "flight" and game.run.galaxy == 3 and game.run.stage == 2
		and Scenario.mission(3, 2) == "scavengers" and game.run.cargo == cargo and not cinematic.visible,
		"Skipping enters the first Mining Cartel mission with the same cargo")
	SaveStore.write("active", pending)
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible, "Loading the pending story restores The Price of the Vein")
	if cinematic.visible: await play_ending(cinematic, 38.6)
	check(game.phase == "flight" and game.run.stage == 2 and SaveStore.read("active").phase == "flight",
		"Finishing the movie starts and saves the Mining Cartel mission")
	check(Story.stage_cinematic(3, 5).is_empty(), "The second G004 Rich Vein does not repeat the movie")

func test_colony_lights(game, cinematic: OpeningCinematic) -> void:
	game.run.galaxy = 4
	game.run.stage = 1
	game.run.stage_resolved = true
	check(Scenario.mission(4, 1) == "escort", "G005 stage two is Atlas Convoy")
	game.set_phase("stage_clear")
	game.next_stage()
	check(game.phase == "story" and game.run.galaxy == 4 and game.run.stage == 2
		and cinematic.visible and cinematic.movie_id == "colony_lights"
		and not game.world.active and game.audio.track.is_empty(),
		"Completing the first G005 convoy plays Colony Lights before the relay")
	var pending = SaveStore.read("active")
	check(pending.phase == "story" and pending.story_kind == "event" and pending.story_target == "flight"
		and pending.story_payload == Story.stage_event(4, 1), "Colony Lights saves the pending convoy event")
	var cargo: Dictionary = game.run.cargo.duplicate(true)
	game.cinematic_enabled = false
	game.set_phase("menu")
	Loc.configure("en")
	check(game.load_game() and game.phase == "story" and not cinematic.visible
		and game.ui.widgets.story_title.text == "COLONY LIGHTS"
		and game.ui.widgets.story_body.text.contains("orbital relay"), "The colony has a localized written fallback")
	game.cinematic_enabled = true
	var questions: Dictionary = {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == "colony_lights",
			"Reloading the convoy event restores Colony Lights in " + locale)
		check(cinematic.lines.size() == 5 and not cinematic.text_at(30.0).is_empty()
			and cinematic.text_at(30.0) != cinematic.text_at(31.25) and cinematic.text_at(32.41).is_empty(),
			"The question begins on the transmitter shot in " + locale)
		questions[cinematic.text_at(31.25)] = true
	check(questions.size() == Loc.LANGUAGES.size(), "The colony question is localized in all six languages")
	for settings in [[true, true, 0], [false, true, 1], [true, false, 2], [false, false, 0]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.player.audio_track == settings[2]
			and (cinematic.player.volume > 0) == (settings[0] or settings[1]),
			"Colony Lights respects the audio settings")
	game.ui.opening_skip.pressed.emit()
	check(game.phase == "flight" and game.run.galaxy == 4 and game.run.stage == 2
		and Scenario.mission(4, 2) == "relay" and game.run.cargo == cargo and not cinematic.visible,
		"Skipping starts the G005 Communications Relay mission with the same cargo")
	SaveStore.write("active", pending)
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible, "An interrupted Colony Lights playback can resume")
	if cinematic.visible: await play_ending(cinematic, 43.6)
	check(game.phase == "flight" and game.run.stage == 2 and SaveStore.read("active").phase == "flight",
		"Finishing Colony Lights starts and saves the G005 relay mission")
	check(Story.stage_cinematic(4, 5).is_empty(), "Later convoy missions do not repeat Colony Lights")

func test_chapter_cinematic(game, cinematic: OpeningCinematic, galaxy: int, movie: String,
		fallback: String, cue_time: float, end_seek: float) -> void:
	game.run.galaxy = galaxy
	game.run.stage = Campaign.STAGES - 1
	game.run.stage_resolved = true
	game.run.in_belt = false
	var chapter := CampaignStory.chapter(game.run)
	game.run.story_state["aid"] = {str(chapter * 10): true}
	var report := CampaignStory.aid_report(game.run, chapter)
	var cargo: Dictionary = game.run.cargo.duplicate(true)
	game.set_phase("boss_exit")
	game.save_game()
	check(not archive_ids(game).has(movie), "The finale remains locked during the boss exit: " + movie)
	game.complete_boss_exit()
	check(archive_ids(game).has(movie), "The finale becomes available at its story transition: " + movie)
	check(game.phase == "story" and game.story_index == 0 and cinematic.movie_id == movie
		and cinematic.visible and not game.world.active and game.audio.track.is_empty(),
		"The final boss starts %s before the aid report and next journey" % movie)
	var pending := SaveStore.read("active")
	check(pending.phase == "story" and pending.story_target == "galaxy_clear" and pending.story_payload.pages[1].text == report,
		"The saved film transition keeps the player's chapter report")
	game.cinematic_enabled = false
	game.set_phase("menu")
	Loc.configure("en")
	check(game.load_game() and game.story_index == 0 and not cinematic.visible
		and game.ui.widgets.story_body.text.contains(fallback), movie + " uses the localized chapter result as a written fallback")
	game.cinematic_enabled = true
	var localized_lines: Dictionary = {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.movie_id == movie, movie + " reloads in " + locale)
		localized_lines[cinematic.text_at(cue_time)] = true
	check(localized_lines.size() == Loc.LANGUAGES.size() and not localized_lines.has(""), movie + " displays its cue in all six languages")
	for settings in [[true, true, 0], [false, true, 1], [true, false, 2], [false, false, 0]]:
		game.preferences.music = settings[0]
		game.preferences.sound = settings[1]
		game.set_phase("menu")
		check(game.load_game() and cinematic.visible and cinematic.player.audio_track == settings[2]
			and (cinematic.player.volume > 0) == (settings[0] or settings[1]), movie + " respects audio preferences")
	Loc.configure("tr")
	game.ui.opening_skip.pressed.emit()
	check(game.phase == "story" and game.story_index == 1 and not cinematic.visible
		and game.ui.widgets.story_body.text == report, "Skipping %s opens the personalized report" % movie)
	check(game.load_game() and game.story_index == 1 and not cinematic.visible, "The report checkpoint does not replay the film")
	SaveStore.write("active", pending)
	game.set_phase("menu")
	check(game.load_game() and cinematic.visible, "Reloading an interrupted %s restores the film" % movie)
	if cinematic.visible: await play_ending(cinematic, end_seek)
	check(game.phase == "story" and game.story_index == 1 and not cinematic.visible
		and SaveStore.read("active").story_index == 1, "The natural end of %s also saves the report checkpoint" % movie)
	game._on_action("story_next", "")
	check(game.phase == "galaxy_clear" and game.run.galaxy == galaxy and game.run.cargo == cargo,
		"Continuing the report preserves the reward and ship choice before the next journey")
	game.next_galaxy("current")
	check(game.run.in_belt and game.story_kind == "belt_warning" and not cinematic.visible,
		"The next journey starts at the existing asteroid belt warning")

func test_archive(game, cinematic: OpeningCinematic, test_panel = null) -> void:
	var ids := archive_ids(game)
	check(ids.size() >= 19 and ids[0] == "opening" and ids[-2] == "before_final_jump" and ids[-1] == "new_home_sun",
		"Movies through G090 are listed in campaign order")
	var active_path := SaveStore.folder().path_join("active.sav")
	var profile_path := SaveStore.folder().path_join("profile.sav")
	var saved := FileAccess.get_sha256(active_path)
	var progress := FileAccess.get_sha256(profile_path)
	game.set_phase("menu")
	Loc.configure("en")
	game._on_action("story_replay", "")
	await process_frame
	var rows: VBoxContainer = game.ui.widgets.cinematic_rows
	var scroll: ScrollContainer = rows.get_parent()
	check(rows.get_child(1).get_child(1).text == "G001 · Stage 02 → 03", "The row displays the localized campaign location")
	var point := scroll.get_global_transform_with_canvas() * (scroll.size * Vector2(.35, .78))
	var down := InputEventScreenTouch.new()
	down.position = point; down.pressed = true
	root.push_input(down, true)
	for i in 12:
		var drag := InputEventScreenDrag.new()
		drag.position = point - Vector2(0, 14 * (i + 1)); drag.relative = Vector2(0, -14)
		root.push_input(drag, true)
		await process_frame
	down = InputEventScreenTouch.new(); down.position = point - Vector2(0, 168)
	root.push_input(down, true)
	check(scroll.scroll_vertical > 0 and not cinematic.visible, "Dragging over archive titles scrolls without starting a movie")
	scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
	await process_frame
	var watch: Button = rows.get_child(-1).get_child(2)
	var at := watch.get_global_transform_with_canvas() * (watch.size * .5)
	for pressed in [true, false]:
		var tap := InputEventScreenTouch.new(); tap.position = at; tap.pressed = pressed
		root.push_input(tap, true)
	check(cinematic.visible and cinematic.movie_id == "new_home_sun" and cinematic.text_at(24.0).contains("Wormhole closing"),
		"A touch replays the chosen film with the selected subtitle language")
	if cinematic.visible and test_panel != null:
		test_panel.toggle()
		check(cinematic.player.paused, "Test help pauses archive replays as well as campaign movies")
		test_panel.toggle()
		check(not cinematic.player.paused, "Closing test help resumes the archive replay")
	if cinematic.visible: await play_ending(cinematic, 28.9)
	check(game.phase == "menu" and game.ui.screens.cinematic_archive.visible and not cinematic.visible,
		"Natural replay ending returns to the archive (%s, archive=%s, player=%s, paused=%s)" %
		[game.phase, game.ui.screens.cinematic_archive.visible, cinematic.visible, cinematic.player.paused])
	check(FileAccess.get_sha256(active_path) == saved and FileAccess.get_sha256(profile_path) == progress,
		"Replaying an archive movie preserves the voyage and profile files byte for byte")

func test_campaign_finale(game, cinematic: OpeningCinematic) -> void:
	check(not archive_ids(game).has("first_day_dawn") and not archive_ids(game).has("lightyears_credits"),
		"The two finale movies stay locked until G100 ends")
	game.run = RunState.create()
	game.run.galaxy = Campaign.GALAXIES - 1
	game.run.stage = Campaign.STAGES - 1
	game.run.route = Campaign.LEGS - 1
	game.run.story_state["aid"] = {"0": true}
	game.world.begin(game.run)
	game.set_phase("flight")
	game._on_victory()
	game.finish_boss_exit()
	var finale_save := SaveStore.read("active")
	var wins := int(game.profile.wins)
	check(game.run.campaign_complete and game.profile.ships.has("relic_100")
		and cinematic.visible and cinematic.movie_id == "first_day_dawn" and finale_save.story_index == 0,
		"G100 saves the reward and opens the story finale")
	var last_titles := archive_ids(game).slice(-2)
	check(last_titles == Story.FINALE_CINEMATICS, "The completed archive lists the story finale and credits in order")
	for locale in Loc.LANGUAGES:
		cinematic.load_subtitles(locale, OpeningCinematic.MOVIES.first_day_dawn[1])
		check(cinematic.lines.size() == 13 and not cinematic.text_at(50.0).is_empty(),
			"Dawn of the First Day shows all dialogue cues in " + locale)
	if cinematic.visible:
		await wait_until(func(): return cinematic.player.stream_position > .15, 7.0)
		cinematic.player.stream_position = 92.2
		await wait_until(func(): return cinematic.movie_id == "lightyears_credits", 12.0)
	check(cinematic.visible and cinematic.movie_id == "lightyears_credits" and SaveStore.read("active").story_index == 1,
		"The natural end of the story video opens and saves the credits")
	game.preferences.music = false
	game.preferences.sound = true
	game.set_phase("menu")
	check(game.load_game() and cinematic.movie_id == "lightyears_credits"
		and cinematic.player.audio_track == 0 and cinematic.player.volume == 0.0 and cinematic.lines.is_empty(),
		"Reloading resumes the credits and honors the music setting")
	game._on_action("story_skip", "")
	check(game.phase == "story" and not cinematic.visible and SaveStore.read("active").story_index == 2
		and game.ui.widgets.story_body.text.contains("1 aid shipments"),
		"Skipping the credits saves and shows the personal voyage record")
	game._on_action("story_next", "")
	check(game.phase == "victory" and int(game.profile.wins) == wins and SaveStore.read("active").phase == "victory",
		"The report leads to the saved victory without awarding it a second time")
	SaveStore.write("active", finale_save)
	game.set_phase("menu")
	check(game.load_game() and cinematic.movie_id == "first_day_dawn", "An interrupted story finale reopens at the first film")
	game._on_action("story_skip", "")
	check(cinematic.movie_id == "lightyears_credits", "The first skip advances to the credits")
	if cinematic.visible: await play_ending(cinematic, 164.3)
	check(not cinematic.visible and game.story_index == 2, "The natural end of the credits also opens the record")

func test_game_over(game, cinematic: OpeningCinematic) -> void:
	var headless_music: AudioStreamPlayer
	if game.audio.music == null:
		headless_music = AudioStreamPlayer.new()
		game.audio.add_child(headless_music)
		game.audio.music = headless_music
		game.audio.music_slots.append(headless_music)
		headless_music.finished.connect(game.audio.repeat_music)
	var music: AudioStreamPlayer = game.audio.music
	game.preferences.music = true
	game.preferences.sound = false
	game.audio.music_enabled = true
	game.audio.music_volume = 1.0
	game.run = RunState.create()
	game.world.begin(game.run)
	game.set_phase("flight")
	game.run.credits = 1
	game.run.hull = 0
	game._on_defeat()
	check(game.phase == "defeat" and not cinematic.visible, "A replaceable loss goes straight to the replacement screen")
	game.set_phase("flight")
	game.run.credits = 0
	game._on_defeat()
	check(cinematic.visible and cinematic.movie_id == "game_over" and cinematic.player.audio_track == 1
		and cinematic.player.volume == 0.0 and game.audio.track == MusicCatalog.GAME_OVER
		and music.stream.resource_path == MusicCatalog.path("dark_caves"),
		"Game Over plays Dark Caves through the music player with narration muted")
	check(SaveStore.read("active").phase == "game_over" and not game.ui.screens.gameover_story.visible,
		"The terminal loss is saved before the narration ends")
	await wait_until(func(): return music.get_playback_position() >= SoundSystem.GAME_OVER_MUSIC_OFFSET, 2.0)
	check(music.playing and music.get_playback_position() >= SoundSystem.GAME_OVER_MUSIC_OFFSET,
		"The score starts at the cinematic's original musical cue")
	music.seek(24.85)
	await wait_until(func(): return music.get_playback_position() >= 24.85, 2.0)
	if cinematic.visible and not cinematic.timings.is_empty():
		await play_ending(cinematic, float(cinematic.timings.back()[1]))
	check(not cinematic.visible and game.ui.screens.gameover_story.visible
		and music.playing and music.get_playback_position() > 24.85,
		"The natural film ending opens results without restarting or stopping the score")
	check(game.load_game() and game.phase == "game_over" and not cinematic.visible
		and game.ui.screens.gameover_story.visible and music.get_playback_position() > 24.85,
		"Reloading a terminal loss opens results without restarting the playing score")
	game.set_phase("flight")
	game._on_defeat()
	await wait_until(func(): return music.get_playback_position() >= SoundSystem.GAME_OVER_MUSIC_OFFSET, 2.0)
	music.seek(12.0)
	await wait_until(func(): return music.get_playback_position() >= 12.0, 2.0)
	game._on_action("story_skip", "")
	check(not cinematic.visible and game.ui.screens.gameover_story.visible
		and music.playing and music.get_playback_position() >= 12.0,
		"Skipping the film opens the results immediately while Dark Caves continues")
	music.seek(music.stream.get_length() - .15)
	await wait_until(func(): return not music.playing, 2.0)
	check(not music.playing and game.ui.screens.gameover_story.visible,
		"Dark Caves rests after its own ending instead of repeating on the results")
	game.preferences.music = false
	game.preferences.sound = true
	game.audio.music_enabled = false
	game.set_phase("flight")
	game._on_defeat()
	check(cinematic.player.audio_track == 1 and cinematic.player.volume > 0.0 and music.stream_paused,
		"Narration stays audible when only the music is turned off")
	game._on_action("story_skip", "")
	check(not cinematic.visible and game.ui.screens.gameover_story.visible and music.stream_paused,
		"The results keep Dark Caves silent while music is disabled")
	game.audio.music_enabled = true
	game.set_phase("menu")
	check(game.audio.track == "menu" and music.stream.resource_path == MusicCatalog.path("menu"),
		"Leaving Game Over replaces its score with the main menu song")
	if headless_music != null:
		game.audio.music = null
		game.audio.music_slots.erase(headless_music)
		headless_music.queue_free()

func test_colony_transport(game) -> void:
	var reply := load("res://assets/audio/colony_transport.ogg") as AudioStreamOggVorbis
	check(reply != null and absf(reply.get_length()-3.54) < .08 and not reply.loop,
		"The colony reply has its full one-shot audio")
	if reply == null: return
	# Headless runs skip the engine's normal audio player initialization.
	if game.audio.music == null:
		var preview_voice := AudioStreamPlayer.new()
		var music := AudioStreamPlayer.new()
		game.audio.add_child(preview_voice)
		game.audio.add_child(music)
		game.audio.voices.append(preview_voice)
		game.audio.pools.ui.append(preview_voice)
		game.audio.music = music
		game.audio.music_slots.append(music)
	game.audio.sounds["colony_transport"] = reply
	game.audio.effects_enabled = true
	game.audio.music_enabled = true
	game._on_victory()
	game.finish_boss_exit()
	var voice: AudioStreamPlayer
	for candidate in game.audio.pools.ui:
		if candidate.stream == reply:
			voice = candidate
			break
	check(game.phase == "galaxy_clear" and game.ui.widgets.galaxy_colony_reply.is_visible_in_tree()
		and game.audio.counters.get("colony_transport", 0) == 1 and voice != null,
		"Defeating Orvex plays one colony reply on the galaxy result screen")
	var credits: int = game.run.credits
	var cargo: Dictionary = game.run.cargo.duplicate(true)
	await create_timer(1.40).timeout
	check(is_equal_approx(game.audio.music_transition_db, SoundSystem.CINEMATIC_MUSIC_START_DB),
		"Hangar music stays low past the usual fade-in while the colony speaks")
	await wait_until(func(): return voice != null and not voice.playing and game.audio.music_transition_db > SoundSystem.CINEMATIC_MUSIC_START_DB, 6.0)
	check(voice != null and not voice.playing and game.audio.music_transition_db > SoundSystem.CINEMATIC_MUSIC_START_DB,
		"The complete reply finishes before the hangar track rises")
	game.set_phase("menu")
	check(game.load_game() and game.phase == "galaxy_clear" and game.run.credits == credits and game.run.cargo == cargo
		and game.audio.counters.get("colony_transport", 0) == 1,
		"Reloading the result preserves the rewards and does not replay the reply")
	var translations: Dictionary = {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		game.ui.localize_visible()
		translations[game.ui.widgets.galaxy_colony_reply.text] = true
	check(translations.size() == Loc.LANGUAGES.size(), "The result screen reply is localized in all six languages")
