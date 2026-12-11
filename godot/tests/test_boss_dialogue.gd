extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("test")

func check(ok: bool, description: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL " + description)

func fits(label: Label, value: String, font_size: int) -> bool:
	var font := label.get_theme_font("font")
	var space: Vector2 = label.get_meta("layout_size")
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
		return font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= space.x
	return font.get_multiline_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, space.x, font_size).y <= space.y

func test() -> void:
	SaveStore.directory_override = "res://tests/.tmp/boss-dialogue-%d" % Time.get_ticks_usec()
	var game = load("res://scenes/main.tscn").instantiate()
	game.profiles_enabled = false
	game.cinematic_enabled = false
	game.animate_transitions = false
	root.size = Vector2i(1280, 590)
	root.add_child(game)
	game.world.set_physics_process(false)
	await process_frame
	var expected := Campaign.GALAXIES * Campaign.STAGES * 2
	var radio: Label = game.ui.widgets.comms_line
	var summary: Label = game.ui.widgets.galaxy_boss_quote
	var appearances := {}
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		var sector_name: String = ["Meral sektörü", "Meral sector", "settore Meral", "Sektor Meral", "sector Meral", "секторе «Meral»"][BossDialogue.LOCALES.find(locale)]
		check(BossDialogue.departure(0, 0).contains(sector_name), locale + " identifies Meral as a named sector")
		var flagship: String = ["sancak gemim", "my flagship", "la mia ammiraglia", "mein flaggschiff", "mi nave insignia", "мой флагман"][BossDialogue.LOCALES.find(locale)]
		var thalen := BossDialogue.departure(BossRoster.NAMES.find("THALEN"), 0)
		check(thalen.contains("Veteran's Oath") and thalen.to_lower().contains(flagship),
			locale + " identifies Veteran's Oath as Thalen's flagship")
		var observed := {}
		for galaxy in Campaign.GALAXIES:
			for stage in Campaign.STAGES:
				for arriving in [true, false]:
					var line := BossDialogue.line(galaxy, stage, arriving)
					var tag := "%s %s %d %s" % [locale, BossRoster.NAMES[galaxy], stage + 1, "arrival" if arriving else "departure"]
					check(not line.is_empty() and not line.contains("{") and not observed.has(line),
						"Every authored encounter has a distinct rendered line: " + tag)
					radio.text = line
					game.ui.fit_comms()
					check(radio.get_visible_line_count() == radio.get_line_count() and game.ui.widgets.comms_panel.size.y <= 112,
						"Entire line fits at the larger radio font size: " + tag)
					observed[line] = true
					var key := Vector3i(galaxy, stage, int(arriving))
					var translations: Dictionary = appearances.get(key, {})
					translations[line] = true
					appearances[key] = translations
			var farewell := BossDialogue.departure(galaxy, Campaign.STAGES - 1)
			check(fits(summary, "%s · “%s”" % [BossRoster.NAMES[galaxy], farewell], 11),
				"The last words fit on the galaxy summary: " + locale + " " + BossRoster.NAMES[galaxy])
		check(observed.size() == expected, "All 2,000 encounter lines are unique in " + locale)
	check(appearances.values().all(func(lines): return lines.size() == Loc.LANGUAGES.size()),
		"Every encounter renders a different translation in each of the six languages")

	for locale in ["en", "ru"]:
		Loc.configure(locale)
		fight(game, 0, 0)
		check(game.phase == "stage_clear" and game.ui.widgets.result_description.text.contains(BossDialogue.departure(0, 0)),
			"A retreat reaches the regular stage-clear summary in " + locale)
		fight(game, 1, 9)
		check(game.phase == "galaxy_clear" and game.ui.widgets.galaxy_boss_quote.text.contains(BossDialogue.departure(1, 9))
			and game.ui.widgets.galaxy_colony_reply.visible, "Orvex's last words coexist with the existing colony reply in " + locale)
		var quote_rect: Rect2 = game.ui.widgets.galaxy_boss_quote.get_global_rect()
		var colony_rect: Rect2 = game.ui.widgets.galaxy_colony_reply.get_global_rect()
		check(not quote_rect.intersects(colony_rect) and not quote_rect.intersects(game.ui.widgets.galaxy_description.get_global_rect())
			and not colony_rect.intersects(game.ui.widgets.old_ship_art.get_global_rect()),
			"Orvex's dialogue and the colony reply stay within their own rows")
		fight(game, 99, 9)
		check(game.phase == "story" and game.story_kind == "ending", "The last boss still runs the campaign ending")
		game.finish_story()
		check(game.phase == "victory" and game.ui.widgets.result_description.text.contains(BossDialogue.departure(99, 9)),
			"Vorakh's final line reaches the final campaign screen in " + locale)
	game.queue_free()
	await process_frame
	PlayerProfiles.remove_directory(SaveStore.folder())
	print("BOSS DIALOGUE: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)

func fight(game, galaxy: int, stage: int) -> void:
	game.run = RunState.create()
	game.run.galaxy = galaxy
	game.run.stage = stage
	game.run.route = Campaign.LEGS - 1
	game.world.begin(game.run)
	game.world.entities.clear()
	game.set_phase("flight")
	game.world.spawn_boss()
	check(game.ui.widgets.comms_line.text == BossDialogue.arrival(galaxy, stage), "Real boss entry uses its localized radio line")
	game.world.destroy(game.world.get_boss())
	if stage == Campaign.STAGES - 1:
		BossCollapse.tick(game.world, BossCollapse.DURATION)
	check(game.phase == "boss_exit" and game.ui.widgets.comms_line.text == BossDialogue.departure(galaxy, stage),
		"Real boss defeat plays the matching retreat or final line")
	var line := BossDialogue.departure(galaxy, stage)
	var departure_time: float = game.ui.reading_time(line, 5.5, 10.0)
	check(game.outcome_left >= 5.5 and game.outcome_left <= 10.0 and is_equal_approx(game.outcome_left, departure_time)
		and is_equal_approx(game.outcome_left, game.ui.comms_left),
		"The encounter and radio use the same shorter, length-based departure timer")
	game._process(departure_time - 0.1)
	check(game.phase == "boss_exit", "The result waits until the departure line has had time to be read")
	game._process(0.2)
