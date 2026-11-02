extends Node

var world: FlightWorld
var painter: SpacePainter
var ui: GameUI
var audio: SoundSystem
var haptics: HapticFeedback
var preferences: Dictionary = {"haptics": true, "parallax": true}
var selected_difficulty: String = "standard"
var run: RunState
var phase: String = "menu"
var selected_ship: String = "kestrel"
var profile: Dictionary = {}
var autosave: float = 0.0
var hud_timer: float = 0.0
var outcome_left: float = 0.0
var fleet_index: int = 0
var replacement_fleet: bool = false
var window_focused: bool = true
var quitting: bool = false
var story_index: int = 0
var story_target: String = "flight"
var story_kind: String = "intro"
var story_payload: Dictionary = {}

func _ready() -> void:
	if OS.get_cmdline_user_args().has("--test-session"):
		SaveStore.directory_override = "res://tests/.tmp/session"
	if OS.get_cmdline_user_args().has("--phone-preview"):
		get_window().size = Vector2i(1280, 590)
	get_tree().auto_accept_quit = false
	profile = CampaignProfile.normalize(SaveStore.read("profile"))
	var saved_preferences = SaveStore.read("preferences")
	for key in ["haptics","parallax"]: preferences[key] = bool(saved_preferences.get(key, true))
	Loc.configure(str(saved_preferences.get("language","tr")))
	selected_difficulty = Difficulty.valid(str(saved_preferences.get("difficulty","standard")))
	preferences.language = Loc.locale; preferences.difficulty = selected_difficulty
	world = FlightWorld.new(); add_child(world)
	painter = SpacePainter.new(); painter.world = world; add_child(painter)
	painter.parallax_enabled = preferences.parallax
	haptics = HapticFeedback.new(); haptics.enabled = preferences.haptics; add_child(haptics)
	audio = SoundSystem.new(); add_child(audio)
	ui = GameUI.new(); add_child(ui)
	ui.action.connect(_on_action)
	world.route_finished.connect(_on_route_finished)
	world.victory.connect(_on_victory)
	world.defeat.connect(_on_defeat)
	world.sound.connect(audio.effect)
	world.notice.connect(_on_notice)
	world.comms.connect(_on_comms)
	world.tactile.connect(haptics.request)
	ui.update_preferences(preferences.haptics, preferences.parallax)
	ui.select_ship(selected_ship)
	set_phase("menu")

func set_phase(next: String) -> void:
	replacement_fleet = false
	phase = next
	world.active = next == "flight"
	world.effects_paused = next in ["paused", "menu", "story"]
	if not world.active: world.cancel_drag()
	painter.mode = next
	ui.set_phase("result" if next in ["victory", "stage_clear"] else "loss" if next in ["defeat", "game_over"] else next)
	if next in ["hangar", "story", "menu", "stage_clear", "galaxy_clear", "victory", "defeat", "game_over"]:
		ui.toast_left = 0; ui.banner_left = 0; ui.widgets.toast.hide(); ui.widgets.banner.hide(); ui.clear_comms()
	if next=="boss_exit":ui.toast_left=0;ui.widgets.toast.hide()
	audio.suspend(next == "paused" or not window_focused)
	haptics.suspend(next in ["paused", "menu", "story", "hangar"] or not window_focused)
	if next == "menu":
		painter.selected_ship = selected_ship
		audio.set_track("menu")
		update_continue_label()
		ui.update_settings(selected_difficulty)
		ui.select_ship(selected_ship)
	elif next == "hangar":
		audio.set_track("hangar"); ui.update_hangar(run)
	elif next == "flight":
		audio.set_track("belt" if run.in_belt else "boss" if world.boss_spawned else "sector_%d" % ((run.galaxy * 2 + run.stage / 3 + run.route) % 6))
	elif next == "story":
		audio.set_track("menu" if story_kind == "intro" else "hangar")
		show_story_page()
	elif next in ["defeat", "game_over"]:
		audio.set_track("menu"); ui.show_loss(run, profile.ships, has_manual_save())
	elif next == "victory":
		audio.set_track("menu"); ui.show_result(next == "victory", run)
	elif next in ["stage_clear", "galaxy_clear"]:
		audio.set_track("hangar"); ui.show_clear(run)
	if run != null: ui.update_hud(run, world)
	ui.update_save_state(can_manual_save(), has_manual_save());ui.localize_visible()

func start_run() -> void:
	run = RunState.create(selected_ship, PilotLog.seed_profile(profile,selected_difficulty),selected_difficulty)
	world.begin(run)
	autosave = 0
	story_index = 0; story_kind = "intro"; story_target = "flight"; set_phase("story")
	save_game()

func show_route_banner() -> void:
	ui.clear_comms()
	ui.banner(Campaign.position_text(run.galaxy, run.stage), Campaign.stage_name(run.stage), run.route_spec().subtitle)

func save_game(_checkpoint: bool = false) -> void:
	if run == null or phase == "menu": return
	if phase == "story" and story_target == "menu": return
	record_progress()
	var snapshot = snapshot_data()
	if not SaveStore.write("active", snapshot):
		ui.toast("KAYIT YAZILAMADI · DOSYA ERİŞİMİNİ KONTROL ET")

func load_game(slot: String = "active") -> bool:
	var data = SaveStore.read(slot)
	if data.is_empty() or not data.get("run") is Dictionary or not data.get("world") is Dictionary: return false
	var loaded = RunState.restore(data.run)
	if loaded == null: return false
	run = loaded; selected_ship = run.ship_id
	var saved_phase = str(data.get("phase", "flight"))
	var legacy = int(data.run.get("schema", 1)) < 2
	if legacy and bool(data.world.get("boss_spawned", false)): run.route = Campaign.LEGS - 1
	world.restore(run, data.world)
	if legacy and saved_phase == "victory":
		run.stage = 1; run.route = 0; run.route_time = 0; run.cleared_stages = maxi(1, run.cleared_stages)
		world.reset_field(); saved_phase = "hangar"
	story_index = clampi(int(data.get("story_index", 0)), 0, 2); story_kind = str(data.get("story_kind", "intro")); story_target = str(data.get("story_target", "flight")); story_payload = data.get("story_payload", {}).duplicate()
	if not saved_phase in ["flight", "paused", "hangar", "boss_exit", "stage_clear", "galaxy_clear", "victory", "defeat", "game_over", "story"]: saved_phase = "flight"
	if saved_phase == "boss_exit": outcome_left = 2.5
	set_phase("paused" if saved_phase == "flight" else saved_phase)
	if legacy: ui.toast("ÖNCEKİ SEFER KORUNDU · UZUN KAMPANYAYA DEVAM")
	return true

func pause_game() -> void:
	if phase != "flight": return
	set_phase("paused"); save_game()

func resume_game() -> void:
	if phase != "paused": return
	set_phase("flight")

func _on_route_finished() -> void:
	if phase == "flight" and run.in_belt:
		run.in_belt = false
		run.advance_galaxy(); run.belt_completed = true
		world.reset_field(); story_index = 0; story_kind = "transmission"; story_target = "hangar"
		set_phase("story"); save_game(true); return
	if phase != "flight" or run.route >= Campaign.STOPS: return
	run.cleared_routes += 1
	profile.routes = maxi(int(profile.get("routes", 0)), run.cleared_routes)
	SaveStore.write("profile", profile)
	run.route += 1; run.route_time = 0
	world.reset_field()
	set_phase("hangar"); save_game(true); audio.effect("upgrade")

func _on_victory() -> void:
	if phase != "flight" or run.stage_resolved: return
	run.stage_resolved = true
	run.cleared_stages = maxi(run.cleared_stages, run.galaxy * Campaign.STAGES + run.stage + 1)
	run.cleared_routes += 1
	run.collect("ferrite", 16 * run.mineral_yield())
	run.collect("crystal", 8 * run.mineral_yield())
	run.collect("iridium", 2 * run.mineral_yield())
	if run.stage == Campaign.STAGES - 1: run.collect("cobalt", 3 * run.mineral_yield())
	if run.stage == Campaign.STAGES - 1: run.credits = mini(99, run.credits + 1)
	run.campaign_complete = run.galaxy == Campaign.GALAXIES - 1 and run.stage == Campaign.STAGES - 1
	profile.routes = maxi(int(profile.get("routes", 0)), run.cleared_routes)
	CampaignProfile.claim(profile, run)
	PilotLog.observe(profile,run,true)
	SaveStore.write("profile", profile)
	outcome_left = 2.8
	set_phase("boss_exit"); save_game(true)

func finish_boss_exit() -> void:
	if phase != "boss_exit" or not run.stage_resolved: return
	if run.campaign_complete:
		CampaignStory.resolution(run)
		story_kind = "ending"; story_index = 0; story_target = "victory"; set_phase("story")
	elif run.stage == Campaign.STAGES - 1:
		var pages = CampaignStory.resolution(run)
		if pages.is_empty(): set_phase("galaxy_clear")
		else: story_kind = "chapter"; story_index = 0; story_payload = {"pages": pages}; story_target = "galaxy_clear"; set_phase("story")
	else: set_phase("stage_clear")
	save_game(true)

func next_stage() -> void:
	if phase != "stage_clear": return
	var event = Story.stage_event(run.galaxy, run.stage)
	if not run.advance_stage(): return
	world.reset_field()
	if not event.is_empty():
		story_kind = "event"; story_index = 0; story_payload = event; story_target = "flight"; set_phase("story")
	else: set_phase("flight"); show_route_banner()
	save_game()

func next_galaxy(choice: String) -> void:
	if phase != "galaxy_clear" or not run.stage_resolved: return
	var reward = Campaign.reward_id(run.galaxy)
	if choice == "reward" and profile.ships.has(reward):
		run.equip_ship(reward); run.store_weapon(); run.weapon_id = "hybrid"; run.load_weapon(); selected_ship = reward
	run.in_belt = true; run.route_time = 0
	world.reset_field(); story_kind = "belt_warning"; story_index = 0; story_payload = Story.belt_warning(run); story_target = "flight"; set_phase("story"); save_game(true)

func _on_comms(speaker: String, line: String) -> void:
	ui.show_comms(Campaign.boss(run.galaxy), speaker, line)
	audio.effect("radio")

func _on_defeat() -> void:
	if phase != "flight": return
	run.deaths += 1
	world.explosion(world.player, 100, true)
	set_phase("game_over" if run.credits == 0 else "defeat"); save_game(); audio.effect("explosion_large")

func _on_notice(message: String) -> void:
	if message.begins_with("BÜYÜK TEHDİT"):
		ui.banner("BÜYÜK TEHDİT TESPİT EDİLDİ", "MADENCİLİK MUHAFIZI", "Saldırıların arasındaki boşlukları kullan.")
	else: ui.toast(message)

func purchase(command: String) -> void:
	if phase != "hangar": return
	var success = false
	var message = ""
	match command:
		"upgrade_weapon": success = run.upgrade_weapon(); message = "ANA SİLAH GELİŞTİRİLDİ"
		"upgrade_speed": success = run.upgrade_speed(); message = "ATIŞ HIZI GELİŞTİRİLDİ"
		"upgrade_engine": success = run.upgrade_engine(); message = "MANEVRA MOTORU GELİŞTİRİLDİ"
		"calibrate_weapon": success = run.calibrate_weapon(); message = "SİLAH GÜNCEL ARAŞTIRMAYA KALİBRE EDİLDİ"
		"upgrade_signature": success = run.upgrade_signature(); message = "ÖZEL ÇEKİRDEK GELİŞTİRİLDİ"
		"weapon_mod": success = run.toggle_mod(); message = "SİLAH MODÜLÜ GÜNCELLENDİ"
		"recharge": success = run.recharge(); message = "KALKAN KRİSTALLE DOLDURULDU"
		"upgrade_shield": success = run.upgrade_shield(); message = "KALKAN KAPASİTESİ ARTIRILDI"
		"repair_hull": success = run.repair(); message = "GÖVDE TAMAMEN ONARILDI"
		"buy_kit": success = run.buy_kit(); message = "TAMİR KİTİ HAZIR"
		"upgrade_missile": success = run.upgrade_missile(); message = "GÜDÜMLÜ FÜZE SİSTEMİ HAZIR"
		"upgrade_magnet": success = run.upgrade_magnet(); message = "MAGNET ALANI GENİŞLETİLDİ"
		"upgrade_reactor": success = run.upgrade_reactor(); message = "REAKTÖR KALİBRASYONU TAMAM"
		"upgrade_refit": success = run.upgrade_refit(); message = "GÖVDE REFİTİ TAMAMLANDI"
		"upgrade_side": success = run.upgrade_side(); message = "%s / %s HAZIR" % [run.side_weapon().title, Catalog.ROMAN[run.side_level]]
		"switch_side":
			run.switch_side_weapon(); success = true; message = "%s SEÇİLDİ · TAKMAK İÇİN MADEN KULLAN" % run.side_weapon().title
		"switch_weapon":
			run.switch_weapon(); success = true; message = "%s TAKILDI · KAYITLI GELİŞTİRMELER KORUNUYOR" % run.weapon().title
	if not success:
		var lock = run.engine_lock() if command == "upgrade_engine" else run.shield_lock() if command == "upgrade_shield" else run.speed_lock() if command == "upgrade_speed" else run.upgrade_lock() if command == "upgrade_weapon" else run.side_lock() if command == "upgrade_side" else run.magnet_lock() if command == "upgrade_magnet" else run.missile_lock() if command == "upgrade_missile" else ""
		if (command == "upgrade_reactor" and run.reactor_level >= run.reactor_limit()) or (command == "upgrade_refit" and run.hull_refit >= 3 + run.galaxy): lock = "BU GALAKSİ İÇİN SINIRA ULAŞILDI"
		ui.toast(lock if not lock.is_empty() else "YETERLİ MADEN YOK")
		return
	audio.effect("upgrade"); ui.toast(message)
	ui.update_hangar(run); ui.update_hud(run, world);ui.localize_visible(); save_game(true)

func _on_action(command: String, argument: String) -> void:
	if quitting: return
	match command:
		"ship":
			if not profile.ships.has(argument): return
			selected_ship = argument; painter.selected_ship = argument; ui.select_ship(argument)
		"start":
			if SaveStore.read("active").is_empty(): start_run()
			else: ui.screens.confirm_new.show()
		"confirm_start": start_run()
		"story_next":
			if phase != "story": return
			if story_index < story_page_count() - 1:
				story_index += 1; set_phase("story"); save_game()
			else: finish_story()
		"story_skip":
			if phase == "story": finish_story()
		"story_replay":
			story_kind = "intro"; story_index = 0; story_target = "menu"; set_phase("story")
		"cancel_start": ui.screens.confirm_new.hide()
		"next_stage": next_stage()
		"next_galaxy": next_galaxy(argument)
		"fleet":
			if phase != "menu": return
			replacement_fleet = false
			fleet_index = maxi(0, profile.ships.find(selected_ship)); ui.show_fleet(profile.ships, fleet_index)
		"replacement_fleet":
			if phase != "defeat" or run.credits <= 0 or profile.ships.is_empty(): return
			replacement_fleet = true
			fleet_index = maxi(0, profile.ships.find(ui.replacement_ship_id())); ui.show_fleet(profile.ships, fleet_index)
		"fleet_shift":
			if not ui.screens.fleet.visible or profile.ships.is_empty(): return
			fleet_index = posmod(fleet_index + int(argument), profile.ships.size()); ui.show_fleet(profile.ships, fleet_index)
		"fleet_select":
			if not ui.screens.fleet.visible or profile.ships.is_empty(): return
			if replacement_fleet and phase == "defeat":
				ui.select_replacement_ship(profile.ships[fleet_index])
			elif phase == "menu":
				selected_ship = profile.ships[fleet_index]; painter.selected_ship = selected_ship; ui.select_ship(selected_ship)
			else: return
			close_fleet()
		"fleet_close": close_fleet()
		"continue":
			if not load_game(): ui.toast("KAYIT OKUNAMADI")
		"manual_save": manual_save()
		"load_manual": load_manual()
		"replacement": buy_replacement()
		"loss_start":
			if phase in ["defeat", "game_over"]: ui.screens.confirm_new.show()
		"pause": pause_game()
		"resume": resume_game()
		"menu":
			save_game(); set_phase("menu")
		"depart":
			if phase != "hangar": return
			set_phase("flight"); save_game(); show_route_banner()
		"repair_kit": world.repair_kit(); save_game()
		"nova": world.nova(); save_game()
		"upgrade_weapon", "upgrade_speed", "upgrade_engine", "weapon_mod", "upgrade_signature", "calibrate_weapon", "recharge", "upgrade_shield", "repair_hull", "buy_kit", "switch_weapon", "upgrade_missile", "upgrade_side", "switch_side", "upgrade_magnet", "upgrade_reactor", "upgrade_refit": purchase(command)
		"hangar_tab": ui.select_hangar_tab(argument)
		"retry", "result_continue":
			if phase == "stage_clear": next_stage()
			elif phase == "victory": start_run()
			elif phase == "defeat":
				buy_replacement()
		"operations": ui.show_operations(run)
		"operations_close": ui.screens.operations.hide()
		"send_aid":
			if phase == "hangar" and run.send_aid(): audio.effect("upgrade"); save_game(); ui.show_operations(run); ui.update_hangar(run); ui.toast("YARDIM KARGOSU ATLAS’A TESLİM EDİLDİ")
		"settings":
			ui.update_settings(selected_difficulty);ui.screens.settings.show();ui.localize_visible()
		"settings_close": ui.screens.settings.hide()
		"language":
			if phase != "menu" or not Loc.LANGUAGES.has(argument): return
			Loc.configure(argument);preferences.language=argument;SaveStore.write("preferences",preferences)
			ui.rebuild();ui.update_settings(selected_difficulty);ui.screens.settings.show();ui.localize_visible()
		"difficulty":
			if phase != "menu": return
			selected_difficulty=Difficulty.valid(argument);preferences.difficulty=selected_difficulty;SaveStore.write("preferences",preferences);ui.update_settings(selected_difficulty);ui.localize_visible()
		"records": ui.show_records(profile)
		"records_close": ui.screens.records.hide()
		"help": ui.screens.help.show();ui.localize_visible()
		"close_help": ui.screens.help.hide()
		"sound": ui.widgets.sound.text = "SES AÇIK" if audio.toggle() else "SES KAPALI"
		"haptics", "parallax":
			preferences[command] = not preferences[command]
			haptics.enabled = preferences.haptics; painter.parallax_enabled = preferences.parallax
			SaveStore.write("preferences", preferences)
			ui.update_preferences(preferences.haptics, preferences.parallax)
		"refresh":
			update_continue_label()
			ui.update_settings(selected_difficulty)
			ui.widgets.sound.text = "SES AÇIK" if audio.enabled else "SES KAPALI"
			ui.update_preferences(preferences.haptics, preferences.parallax)
			if run != null:
				ui.update_hud(run, world)
				if phase == "hangar": ui.update_hangar(run)
				if phase in ["victory", "defeat", "game_over"]: ui.show_result(phase == "victory", run)
				if phase in ["stage_clear", "galaxy_clear"]: ui.show_clear(run)
			if phase == "story": show_story_page()
			if phase in ["defeat", "game_over"]: ui.show_loss(run, profile.ships, has_manual_save())
			ui.update_save_state(can_manual_save(), has_manual_save())

func _process(dt: float) -> void:
	if quitting: return
	if run == null: return
	if phase == "boss_exit":
		outcome_left -= dt
		if outcome_left <= 0: finish_boss_exit()
	hud_timer += dt
	if hud_timer > 0.10:
		hud_timer = 0; ui.update_hud(run, world);ui.localize_visible()
	if phase == "flight":
		autosave += dt
		if autosave > 8.0:
			autosave = 0; save_game()
		if world.boss_spawned and not run.in_belt and audio.track != "boss": audio.set_track("boss")

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	var key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	match key:
		KEY_ESCAPE, KEY_P:
			if ui.screens.help.visible: ui.screens.help.hide()
			elif ui.screens.operations.visible: ui.screens.operations.hide()
			elif ui.screens.fleet.visible: close_fleet()
			elif ui.screens.confirm_new.visible: ui.screens.confirm_new.hide()
			elif phase == "flight": pause_game()
			elif phase == "paused": resume_game()
		KEY_N, KEY_SPACE:
			if phase == "flight": world.nova(); save_game()
		KEY_R:
			if phase == "flight": world.repair_kit(); save_game()
		KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		KEY_F12: capture()
		KEY_F5: manual_save()

func capture() -> void:
	await RenderingServer.frame_post_draw
	var folder = "user://screenshots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var image = get_viewport().get_texture().get_image()
	var error = image.save_png(folder.path_join("galaxy-miner-%d.png" % Time.get_unix_time_from_system()))
	ui.toast("EKRAN GÖRÜNTÜSÜ KAYDEDİLDİ" if error == OK else "EKRAN GÖRÜNTÜSÜ KAYDEDİLEMEDİ")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(world):
		window_focused = false; pause_game(); audio.suspend(true)
		if is_instance_valid(haptics): haptics.suspend(true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and is_instance_valid(audio):
		window_focused = true; audio.suspend(phase == "paused")
		if is_instance_valid(haptics): haptics.suspend(phase in ["paused", "menu", "story", "hangar"])
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		request_quit()

func request_quit() -> void:
	if quitting: return
	quitting = true
	if is_instance_valid(world): save_game()
	if is_instance_valid(world): world.active = false; world.effects_paused = true; world.cancel_drag()
	if is_instance_valid(audio): audio.stop_all()
	# Allow the audio mixer to retire queued WAV playbacks before its driver exits.
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()

func _exit_tree() -> void:
	Catalog.ship_cache.clear();BossRoster.clear_cache()

func finish_story() -> void:
	set_phase(story_target)
	if run != null and story_target != "menu":
		save_game(true)
		if story_target == "flight": show_route_banner()

func story_page_count() -> int:
	return 3 if story_kind in ["intro", "ending"] else story_payload.get("pages", []).size() if story_kind == "chapter" else 1

func show_story_page() -> void:
	var page = Story.intro_page(story_index) if story_kind == "intro" else Story.ending_page(story_index, run) if story_kind == "ending" else story_payload.pages[story_index] if story_kind == "chapter" else story_payload if story_kind in ["event", "belt_warning"] else Story.transmission(run.galaxy, run)
	ui.show_story(page, story_index + 1, story_page_count())

func snapshot_data() -> Dictionary:
	return {"phase": "flight" if phase == "paused" else phase, "run": run.serialize(), "world": world.snapshot(), "story_index": story_index, "story_kind": story_kind, "story_target": story_target, "story_payload": story_payload.duplicate()}

func can_manual_save() -> bool:
	return run != null and (phase in ["hangar", "stage_clear", "galaxy_clear"] or (phase == "story" and story_kind == "belt_warning"))

func has_manual_save() -> bool:
	if not SaveStore.read("manual").is_empty(): return true
	var old = SaveStore.read("checkpoint")
	return not old.is_empty() and int(old.get("run", {}).get("schema", 0)) < 4

func manual_save() -> bool:
	if not can_manual_save(): ui.toast("SEFER KAYDI İÇİN HANGARA VEYA BÖLÜM GEÇİŞİNE ULAŞ"); return false
	var ok = SaveStore.write("manual", snapshot_data())
	ui.toast("SEFER KAYDEDİLDİ · G%03d / STAGE %02d" % [run.galaxy + 1, run.stage + 1] if ok else "SEFER KAYDI YAZILAMADI")
	ui.update_save_state(can_manual_save(), has_manual_save()); return ok

func load_manual() -> bool:
	var slot = "manual" if not SaveStore.read("manual").is_empty() else "checkpoint"
	if not has_manual_save() or not load_game(slot): ui.toast("SEFER KAYDI BULUNAMADI"); return false
	save_game(); return true

func buy_replacement() -> bool:
	if phase != "defeat" or ui.screens.fleet.visible: return false
	var id = ui.replacement_ship_id()
	if not run.buy_replacement(id, profile.ships): return false
	selected_ship = id; world.begin(run); set_phase("flight"); save_game(); show_route_banner()
	return true

func close_fleet() -> void:
	replacement_fleet = false
	ui.screens.fleet.hide()

func update_continue_label() -> void:
	var active = SaveStore.read("active")
	ui.widgets.continue_button.disabled = active.is_empty()
	var id = str(active.get("run",{}).get("ship_id",""))
	ui.widgets.continue_button.text = "DEVAM · " + Catalog.ship_spec(id).title if Catalog.valid_ship(id) else "DEVAM"

func record_progress() -> void:
	if run==null: return
	PilotLog.observe(profile,run)
	SaveStore.write("profile",profile)
