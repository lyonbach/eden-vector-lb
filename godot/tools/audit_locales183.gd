extends SceneTree

var main
var examined := 0
var issues: Dictionary = {}
var turkish_only = RegEx.create_from_string("[çğışÇĞİŞ]")
var turkish_any = RegEx.create_from_string("[çğışöüÇĞİÖŞÜ]")

func _initialize() -> void: call_deferred("audit")

func inspect(label: String) -> void:
	main.ui.localize_visible()
	for node in main.ui.localized_nodes:
		if not is_instance_valid(node) or not node.is_visible_in_tree() or node.has_meta("verbatim"): continue
		var shown: String = node.text
		var source = str(node.get_meta("localized_source", shown))
		if source in Loc.LANGUAGES.values(): continue
		examined += 1
		if Loc.locale == "tr": continue
		var explicit_same = Loc.messages.has(source) and str(Loc.messages[source]) == shown
		# ExpeditionText supplies an already localized source. German umlauts
		# and Spanish/Italian accents are not evidence of a Turkish leak.
		var leftover = turkish_only.search(shown) != null and not explicit_same
		if leftover:
			var key = Loc.locale + ":" + shown
			issues[key] = {"locale":Loc.locale, "screen":label, "source":source, "shown":shown}

func audit() -> void:
	SaveStore.directory_override = "res://tests/.tmp/locale-audit183"
	main = load("res://scenes/main.tscn").instantiate()
	main.cinematic_enabled = false; main.animate_transitions = false
	root.add_child(main); main.audio.enabled = false; main.set_process(false)
	main.world.set_physics_process(false); main.world.set_process(false)
	main.run = RunState.create(); main.world.begin(main.run)
	for locale in Loc.LANGUAGES:
		Loc.configure(locale); main.ui.rebuild()
		main.set_phase("menu"); inspect("menu")
		main.ui.show_new_game("standard", ["kestrel","aegis","ravager","relic_001"]); inspect("new voyage")
		main.ui.screens.new_game.hide()
		for phase in ["flight", "paused", "stage_clear", "galaxy_clear", "defeat", "game_over", "victory"]:
			main.set_phase(phase); inspect(phase)
		for stage in range(10):
			main.run.stage = stage; main.run.route = 3; main.set_phase("flight"); inspect("boss stage " + str(stage))
		for id in Catalog.WEAPONS:
			main.run.weapon_id = id; main.run.ship_id = "relic_004" if id == "hybrid" else "kestrel"
			main.run.galaxy = 4; main.run.stage = 4; main.run.route = 2; main.run.cleared_stages = 44
			main.world.begin(main.run); main.set_phase("hangar")
			for tab in main.ui.hangar_pages:
				main.ui.select_hangar_tab(tab); inspect("hangar " + id + "/" + tab)
		main.ui.show_operations(main.run); inspect("Earth missions"); main.ui.screens.operations.hide()
		ExpeditionLog.unlock(main.run,"wingmate"); main.ui.show_exploration(main.run,0); inspect("Explore and gear"); main.ui.screens.exploration.hide()
		main.ui.show_discovery(main.run); inspect("discovery briefing"); main.ui.screens.discovery.hide()
		for kind in ["surface","cave","rescue","probe"]:
			main.run.exploration.activity = {"key":"audit", "type":kind, "biome":0, "seed":17813, "duration":124.0, "min_duration":92.0, "target":5}
			main.world.begin(main.run); main.set_phase("flight"); inspect("mission HUD " + kind)
		main.run.exploration.activity.clear(); main.world.mission.clear()
		main.set_phase("menu"); main.ui.screens.help.show(); inspect("guide"); main.ui.screens.help.hide()
		main.ui.show_settings(); inspect("settings"); main.ui.screens.settings.hide()
		main.show_saves(); inspect("save slots"); main.ui.screens.saves.hide()
		main.start_intro("flight")
		for page in range(3): main.story_index=page; main.show_story_page(); inspect("intro " + str(page))
		for chapter in range(10):
			main.run.galaxy = chapter * 10; main.story_kind = "transmission"; main.show_story_page(); inspect("chapter " + str(chapter))
		main.story_kind="ending"
		for page in range(3): main.story_index=page; main.show_story_page(); inspect("ending " + str(page))
	var dir = ProjectSettings.globalize_path("res://../artifacts/boss183")
	DirAccess.make_dir_recursive_absolute(dir)
	var file = FileAccess.open(dir.path_join("locale-audit.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"fields":examined,"issues":issues.values()},"  ")); file.close()
	main.queue_free(); await process_frame
	print("LOCALE AUDIT 183: ", examined, " fields, ", issues.size(), " unresolved strings")
	quit(1 if not issues.is_empty() else 0)
