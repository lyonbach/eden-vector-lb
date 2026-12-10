extends Node

var world: FlightWorld
var painter: SpacePainter
var ui: GameUI
var audio: SoundSystem
var haptics: HapticFeedback
const FIRE_KEYS := {"fire_key": KEY_J, "missile_key": KEY_K}
const FLIGHT_SHORTCUTS := [KEY_NONE, KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_LEFT, KEY_DOWN, KEY_RIGHT,
	KEY_ESCAPE, KEY_P, KEY_N, KEY_SPACE, KEY_R, KEY_F2, KEY_F5, KEY_F6, KEY_F11, KEY_F12,
	KEY_ALT, KEY_CTRL, KEY_META, KEY_SHIFT, KEY_TAB, KEY_ENTER, KEY_KP_ENTER]
var preferences: Dictionary = {"music": true, "sound": true, "haptics": true, "parallax": true, "shake": true,
	"music_volume": 1.0, "sound_volume": 1.0, "auto_fire": true, "fire_key": KEY_J, "missile_key": KEY_K}
var binding_weapon_key := ""
var preference_save_timer: Timer
var selected_difficulty: String = "standard"
var postgame_preview:=false
var run: RunState
var phase: String = "menu"
var selected_ship: String = "kestrel"
var profile: Dictionary = {}
var profiles_enabled := SaveStore.directory_override.is_empty()
var player_id := ""
var player_name := ""
var pending_player_deletion := ""
var autosave: float = 0.0
var hud_timer: float = 0.0
var outcome_left: float = 0.0
var fleet_index: int = 0
var replacement_fleet: bool = false
var fleet_preview: bool = false
var gear_index: int = 0
var excursion_return: Dictionary = {}
var window_focused: bool = true
var quitting: bool = false
var story_index: int = 0
var story_target: String = "flight"
var story_kind: String = "intro"
var story_payload: Dictionary = {}
var cinematic_enabled := DisplayServer.get_name() != "headless"
var transition_busy := false
var animate_transitions := DisplayServer.get_name() != "headless"
var fast_forwarding := false

func _ready() -> void:
	if OS.get_cmdline_user_args().has("--test-session"):
		SaveStore.directory_override = "res://tests/.tmp/session"
		profiles_enabled = false
		cinematic_enabled = false
	if OS.get_cmdline_user_args().has("--phone-preview"):
		get_window().size = Vector2i(1280, 590)
	get_tree().auto_accept_quit = false
	if profiles_enabled: PlayerProfiles.cleanup()
	var saved_profile := {} if profiles_enabled else SaveStore.read("profile")
	profile = CampaignProfile.normalize(saved_profile)
	if not profiles_enabled: profile.cinematic_progress = CinematicArchive.restore_progress(saved_profile, "", true)
	var saved_preferences = SaveStore.read("preferences")
	for key in ["sound", "haptics", "parallax", "shake", "auto_fire"]: preferences[key] = bool(saved_preferences.get(key, true))
	for action_name in FIRE_KEYS:
		var key := int(saved_preferences.get(action_name, FIRE_KEYS[action_name]))
		if key not in FLIGHT_SHORTCUTS and not OS.get_keycode_string(key).is_empty():
			preferences[action_name] = key
	if preferences.fire_key == preferences.missile_key:
		preferences.merge(FIRE_KEYS, true)
	preferences.music = bool(saved_preferences.get("music", preferences.sound))
	for key in ["music_volume", "sound_volume"]:
		preferences[key] = clampf(float(saved_preferences.get(key, 1.0)), 0, 1)
	preference_save_timer = Timer.new()
	preference_save_timer.one_shot = true
	preference_save_timer.wait_time = .30
	preference_save_timer.timeout.connect(save_audio_preferences)
	add_child(preference_save_timer)
	if saved_preferences.has("difficulty"): preferences.difficulty = Difficulty.preference(saved_preferences)
	preferences.difficulty_version=2
	Loc.configure(str(saved_preferences.get("language","tr")))
	if not profiles_enabled:
		selected_difficulty = Difficulty.allowed(Difficulty.preference(saved_preferences),profile)
	preferences.language = Loc.locale
	world = FlightWorld.new(); add_child(world)
	world.auto_fire = preferences.auto_fire
	painter = SpacePainter.new(); painter.world = world; add_child(painter)
	painter.parallax_enabled = preferences.parallax
	painter.shake_enabled = preferences.shake
	haptics = HapticFeedback.new(); haptics.enabled = preferences.haptics; add_child(haptics)
	audio = SoundSystem.new()
	audio.music_enabled = preferences.music
	audio.effects_enabled = preferences.sound
	audio.music_volume = preferences.music_volume
	audio.effects_volume = preferences.sound_volume
	add_child(audio)
	ui = GameUI.new(); ui.profiles_enabled = profiles_enabled; add_child(ui)
	ui.action.connect(_on_action)
	ui.station_notice_read.connect(_on_station_notice_read)
	ui.weapon_trigger.connect(world.set_weapon_trigger)
	world.route_finished.connect(_on_route_finished)
	world.victory.connect(_on_victory)
	world.defeat.connect(_on_defeat)
	world.sound.connect(audio.effect)
	world.notice.connect(_on_notice)
	world.mission_receipt.connect(ui.show_mission_receipt)
	world.comms.connect(_on_comms)
	world.tactile.connect(haptics.request)
	ui.update_preferences(preferences, binding_weapon_key)
	ui.select_ship(selected_ship)
	set_phase("menu")
	if profiles_enabled: show_profiles()

func _on_station_notice_read(_key: String) -> void:
	# Persist a read marker even if iOS later retires the app in the hangar.
	save_game()

func set_phase(next: String, keep_mission_receipt := false) -> void:
	var entering_ending = phase == "flight" and next == "game_over"
	var leaving_game_over := phase == "game_over" and next != "game_over"
	var colony_result := phase == "boss_exit" and next == "galaxy_clear" and run != null and run.galaxy == 1
	var relay_result := phase == "boss_exit" and next == "stage_clear" and run != null and not Story.stage_radio_reply(run).is_empty()
	if phase == "galaxy_clear" and next != "galaxy_clear":
		audio.stop_colony_transport()
	var movie := ""
	if next == "story" and cinematic_enabled:
		if story_kind == "opening":
			movie = "opening"
		elif story_kind == "event" and run != null:
			# The completed stage also identifies the event when loading older saves.
			movie = Story.stage_cinematic(run.galaxy, run.stage - 1)
		elif story_kind == "transmission" and run != null and run.stage == 0:
			movie = Story.transmission_cinematic(run.galaxy)
		elif story_kind == "chapter" and story_index == 0 and run != null and run.stage == Campaign.STAGES - 1 and run.stage_resolved:
			movie = Story.chapter_cinematic(run.galaxy)
		elif story_kind == "campaign_finale" and story_index < Story.FINALE_CINEMATICS.size() and run != null and run.campaign_complete:
			movie = Story.FINALE_CINEMATICS[story_index]
	elif entering_ending and cinematic_enabled:
		movie = "game_over"
	var leaving_cinematic := ui.opening.visible and movie.is_empty()
	if leaving_cinematic:
		ui.opening.stop_playback()
	if next != phase: binding_weapon_key = ""
	replacement_fleet = false
	phase = next
	world.active = next == "flight"
	world.effects_paused = next in ["paused", "menu", "story"]
	if next=="boss_exit":world.calm_ordnance();audio.stop_weapons()
	if not world.active:
		world.cancel_drag()
		world.clear_fire_input()
	painter.mode = next
	ui.set_phase("result" if next in ["victory", "stage_clear"] else "loss" if next in ["defeat", "game_over"] else next)
	if next in ["hangar", "story", "menu", "stage_clear", "galaxy_clear", "victory", "defeat", "game_over"]:
		ui.clear_notifications(keep_mission_receipt)
	if next == "boss_exit":
		ui.toast_left = 0
		ui.widgets.toast.hide()
	audio.suspend(next == "paused" or not window_focused)
	haptics.suspend(next in ["paused", "menu", "story", "hangar"] or not window_focused)
	if next == "menu":
		audio.set_track("menu", leaving_cinematic or leaving_game_over)
		update_continue_label()
		ui.update_settings()
		ui.update_difficulty_profile(profile,postgame_preview)
		ui.update_difficulty(selected_difficulty)
		ui.select_ship(selected_ship)
		ui.show_player_name(player_name)
	elif next == "hangar":
		audio.set_track(MusicCatalog.STATION, true)
		ui.update_hangar(run)
	elif next == "flight":
		audio.set_track(MusicCatalog.flight(run,world.boss_spawned,audio.launch_finished), leaving_cinematic)
	elif next == "story":
		if not movie.is_empty() and ui.show_cinematic(movie, preferences, window_focused):
			audio.set_track("")
		else:
			if story_kind == "opening": story_kind = "intro"
			if story_kind == "campaign_finale":
				if story_index == 0: story_kind = "ending"
				else: story_index = Story.FINALE_CINEMATICS.size()
			audio.set_track("hangar", leaving_cinematic)
			show_story_page()
	elif next in ["defeat", "game_over"]:
		audio.set_track(MusicCatalog.GAME_OVER if next == "game_over" else "menu")
		var can_load = has_manual_save()
		ui.show_loss(run, ExpeditionLog.fleet(run, profile.ships), can_load)
		if next == "game_over":
			if movie.is_empty() or not ui.show_cinematic(movie, preferences, window_focused):
				ui.show_gameover(run, can_load, entering_ending and animate_transitions)
	elif next == "victory":
		audio.set_track("menu"); ui.show_result(next == "victory", run)
	elif next in ["stage_clear", "galaxy_clear"]:
		ui.show_clear(run)
		if colony_result:
			audio.play_colony_transport()
		else:
			audio.set_track("hangar")
			if relay_result: audio.effect("radio")
	if run != null: ui.update_hud(run, world)
	ui.update_save_state(can_manual_save(), has_manual_save());ui.localize_visible()

func start_run() -> void:
	if profiles_enabled and player_id.is_empty(): return
	if not postgame_preview and not Difficulty.available(selected_difficulty,profile):
		ui.toast(Difficulty.LOCK_HELP);return
	var seed_profile=PilotLog.seed_profile(profile,selected_difficulty)
	seed_profile.bank=Catalog.inventory();seed_profile.stages=0;seed_profile.routes=0
	run = RunState.create(selected_ship,seed_profile,selected_difficulty)
	audio.restore_launch_music()
	if postgame_preview and not Difficulty.available(selected_difficulty,profile):run.practice=true
	excursion_return.clear();gear_index=0
	world.begin(run)
	autosave = 0
	start_intro("flight")
	save_game()

func start_intro(target: String) -> void:
	story_kind = "opening" if cinematic_enabled else "intro"
	story_index = 0
	story_target = target
	story_payload.clear()
	set_phase("story")

func show_route_banner(first_departure := false) -> void:
	ui.clear_comms()
	if ExpeditionLog.active(run):
		ui.banner(str(run.exploration.activity.name),ExpeditionText.t(run.exploration.activity.type),"");return
	if first_departure:
		ui.banner(Campaign.position_text(run.galaxy, run.stage), Campaign.stage_name(run.stage),
			"Atlas · " + ExpeditionText.t("atlas_first_briefing"), 10.0)
		return
	ui.banner(Campaign.position_text(run.galaxy, run.stage), ExpeditionText.t("dyson_region") if CosmicRegions.dyson(run.galaxy) else Campaign.stage_name(run.stage), ExpeditionText.t("dyson_warning") if CosmicRegions.dyson(run.galaxy) else run.route_spec().subtitle)

func save_game(_checkpoint: bool = false) -> bool:
	if run == null or phase == "menu" or (profiles_enabled and player_id.is_empty()): return false
	if phase == "story" and story_target == "menu": return false
	record_progress()
	if SaveStore.write("active", snapshot_data(), player_id):
		return true
	ui.toast("KAYIT YAZILAMADI · DOSYA ERİŞİMİNİ KONTROL ET")
	return false

func load_game(slot: String = "active") -> bool:
	if profiles_enabled and player_id.is_empty(): return false
	var data = SaveStore.read(slot, player_id)
	if data.is_empty() or not data.get("run") is Dictionary or not data.get("world") is Dictionary: return false
	var loaded = RunState.restore(data.run)
	if loaded == null: return false
	var launch_music = data.get("launch_music", {})
	audio.restore_launch_music(launch_music if launch_music is Dictionary else {})
	run = loaded; selected_ship = run.ship_id; gear_index = 0
	excursion_return=data.get("excursion_return",{}).duplicate(true) if data.get("excursion_return") is Dictionary else {}
	var saved_phase = str(data.get("phase", "flight"))
	var legacy = int(data.run.get("schema", 1)) < 2
	if legacy and bool(data.world.get("boss_spawned", false)): run.route = Campaign.LEGS - 1
	world.restore(run, data.world)
	if legacy and saved_phase == "victory":
		run.stage = 1; run.route = 0; run.route_time = 0; run.cleared_stages = maxi(1, run.cleared_stages)
		world.reset_field(); saved_phase = "hangar"
	story_index = clampi(int(data.get("story_index", 0)), 0, 2); story_kind = str(data.get("story_kind", "intro")); story_target = str(data.get("story_target", "flight")); story_payload = data.get("story_payload", {}).duplicate()
	if saved_phase == "story" and story_kind == "chapter":
		var pages = CampaignStory.resolution(run, false)
		if not pages.is_empty():
			story_payload["pages"] = pages
			story_index = mini(story_index, pages.size() - 1)
	elif saved_phase == "story" and story_kind == "event" and run.galaxy >= 10:
		if str(story_payload.get("title", "")).begins_with("ATLAS / ") and Story.stage_event(run.galaxy, run.stage - 1).is_empty():
			# An old save can still be paused on one of the removed repeat messages.
			saved_phase = "flight"
	if not saved_phase in ["flight", "paused", "hangar", "boss_exit", "stage_clear", "galaxy_clear", "victory", "defeat", "game_over", "story"]: saved_phase = "flight"
	set_phase("paused" if saved_phase == "flight" else saved_phase)
	if saved_phase == "boss_exit": show_boss_departure()
	if legacy: ui.toast("ÖNCEKİ SEFER KORUNDU · UZUN KAMPANYAYA DEVAM")
	return true

func pause_game() -> void:
	if phase != "flight": return
	set_phase("paused"); save_game()

func resume_game() -> void:
	if phase != "paused": return
	set_phase("flight")

func transition_to(change: Callable) -> void:
	if transition_busy or quitting: return
	if not animate_transitions or fast_forwarding:
		change.call()
		return
	transition_busy = true
	world.active = false
	world.cancel_drag()
	var cover = ui.transition_cover
	cover.show()
	var tween = create_tween()
	tween.tween_property(cover, "color:a", 1.0, .16).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		if quitting: return
		change.call()
		world.active = false)
	tween.tween_property(cover, "color:a", 0.0, .22).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		cover.hide()
		transition_busy = false
		if phase == "flight":
			if window_focused: world.active = true
			else: pause_game())

func _on_route_finished() -> void:
	if phase == "flight": transition_to(complete_route)

func complete_route() -> void:
	if phase=="flight" and ExpeditionLog.active(run):
		finish_expedition(bool(world.mission.get("done",false)) and not bool(world.mission.get("failed",false)));return
	if phase == "flight" and run.in_belt:
		run.in_belt = false
		run.advance_galaxy(); run.belt_completed = true
		world.reset_field(); story_index = 0; story_kind = "transmission"; story_target = "hangar"
		set_phase("story"); save_game(true); return
	if phase != "flight" or run.route >= Campaign.STOPS: return
	run.cleared_routes += 1
	profile.routes = maxi(int(profile.get("routes", 0)), run.cleared_routes)
	SaveStore.write("profile", profile, player_id)
	var resupply := Economy.award_maintenance_resupply(run)
	run.route += 1; run.route_time = 0
	world.reset_field()
	set_phase("hangar", true); save_game(true); audio.effect("upgrade")
	ui.toast(Loc.t("BAKIM İKMALİ · %s") % Catalog.cost_text(resupply))
	var arrival_before=MissionAftermath.capture(run)
	var arrival=ExpeditionLog.arrive(run)
	if not arrival.is_empty():custom_story("arrival",ExpeditionText.t("rescue"),MissionAftermath.arrival(run,arrival,arrival_before),4,"hangar",{"after_arrival":arrival,"after_before":arrival_before})

func _on_victory() -> void:
	if phase != "flight" or run.stage_resolved: return
	run.stage_resolved = true
	run.cleared_stages = maxi(run.cleared_stages, run.galaxy * Campaign.STAGES + run.stage + 1)
	run.cleared_routes += 1
	Economy.award_stage_salvage(run)
	if run.stage == Campaign.STAGES - 1:run.award_credit()
	run.campaign_complete = run.galaxy == Campaign.GALAXIES - 1 and run.stage == Campaign.STAGES - 1
	profile.routes = maxi(int(profile.get("routes", 0)), run.cleared_routes)
	CampaignProfile.claim(profile, run)
	PilotLog.observe(profile,run,true)
	SaveStore.write("profile", profile, player_id)
	set_phase("boss_exit")
	show_boss_departure()
	save_game(true)

func show_boss_departure() -> void:
	var spec := Campaign.boss(run.galaxy)
	_on_comms(spec.name, BossDialogue.departure(run.galaxy, run.stage), true)
	outcome_left = ui.comms_left

func finish_boss_exit() -> void:
	if phase != "boss_exit" or not run.stage_resolved: return
	transition_to(complete_boss_exit)

func complete_boss_exit() -> void:
	if run.campaign_complete:
		CampaignStory.resolution(run)
		story_kind = "campaign_finale" if cinematic_enabled else "ending"
		story_index = 0; story_target = "victory"; story_payload.clear()
		set_phase("story")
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
	if choice == "reward" and ExpeditionLog.fleet(run, profile.ships).has(reward):
		run.equip_ship(reward); selected_ship = reward
	run.in_belt = true; run.route_time = 0
	world.reset_field(); story_kind = "belt_warning"; story_index = 0; story_payload = Story.belt_warning(run); story_target = "flight"; set_phase("story"); save_game(true)

func _on_comms(speaker: String, line: String, departure := false) -> void:
	ui.show_comms(Campaign.boss(run.galaxy), speaker, line, departure)
	audio.effect("radio")

func _on_defeat() -> void:
	if phase != "flight": return
	if ExpeditionLog.active(run):
		ExpeditionLog.finish(run,false)
		if not excursion_return.is_empty():world.restore(run,excursion_return)
		excursion_return.clear()
	if run.fleet_risk and not run.lost_ships.has(run.ship_id):run.lost_ships.append(run.ship_id)
	run.exploration.passenger.clear()
	run.deaths += 1
	world.explosion(world.player, 100, true,"player")
	set_phase("game_over" if run.credits == 0 or ExpeditionLog.no_fleet(run,profile.ships) else "defeat"); save_game(); audio.effect("explosion_large")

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
		if (command == "upgrade_reactor" and run.reactor_level >= run.reactor_limit()) or (command == "upgrade_refit" and run.hull_refit >= run.refit_limit()): lock = "BU GALAKSİ İÇİN SINIRA ULAŞILDI"
		ui.toast(lock if not lock.is_empty() else "YETERLİ MADEN YOK")
		return
	audio.effect("upgrade"); ui.toast(message)
	ui.update_hangar(run); ui.update_hud(run, world);ui.localize_visible(); save_game(true)

func _on_action(command: String, argument: String) -> void:
	if quitting or (transition_busy and command != "refresh"): return
	if profiles_enabled and player_id.is_empty() and command not in [
		"refresh", "profiles", "profile_create", "profile_select", "profile_delete_request",
		"profile_delete_cancel", "profile_delete_confirm", "settings", "settings_close",
		"language", "music", "sound", "haptics", "parallax", "shake", "music_volume", "sound_volume", "auto_fire", "bind_weapon_key"
	]: return
	match command:
		"profiles":
			if profiles_enabled and phase == "menu": show_profiles()
		"profiles_close":
			if not player_id.is_empty():
				hide_profile_keyboard()
				ui.screens.profiles.hide()
		"profile_create":
			if phase != "menu" or not profiles_enabled or not ui.screens.profiles.visible: return
			var created = PlayerProfiles.create(ui.widgets.player_input.text)
			if created.has("id"): activate_player(created)
			else: ui.show_profile_error(created.error)
		"profile_select":
			if phase != "menu" or not profiles_enabled or not ui.screens.profiles.visible: return
			var player = PlayerProfiles.find(argument)
			if not player.is_empty(): activate_player(player)
		"profile_delete_request":
			if phase != "menu" or not profiles_enabled or not ui.screens.profiles.visible: return
			var player = PlayerProfiles.find(argument)
			if player.is_empty(): return
			pending_player_deletion = argument
			ui.show_profile_delete(player.name)
		"profile_delete_cancel":
			pending_player_deletion = ""
			ui.screens.profile_delete.hide()
		"profile_delete_confirm":
			if phase != "menu" or not ui.screens.profile_delete.visible: return
			var target = pending_player_deletion
			_on_action("profile_delete_cancel", "")
			if not PlayerProfiles.delete(target):
				ui.show_profile_error("PROFİL SİLİNEMEDİ")
				return
			if target == player_id: activate_player({})
			show_profiles()
		"scores":
			if profiles_enabled and phase == "menu": ui.show_scores(PlayerProfiles.leaderboard(), player_id)
		"scores_close": ui.screens.scores.hide()
		"ship":
			if phase!="menu" or not ui.screens.new_game.visible or not profile.ships.has(argument): return
			selected_ship = argument; show_menu_ship(argument); ui.select_ship(argument)
		"start":
			if phase == "menu": ui.show_new_game(selected_difficulty,profile.ships,selected_ship)
		"new_ship_page":
			if phase=="menu" and ui.screens.new_game.visible:_on_action("ship",ui.new_game_page_ship(argument.to_int()))
		"new_game_close": ui.screens.new_game.hide();update_continue_label()
		"start_selected":
			if phase != "menu" or not ui.screens.new_game.visible: return
			if SaveStore.read("active", player_id).is_empty(): start_run()
			else:
				ui.root.move_child(ui.screens.confirm_new, ui.root.get_child_count() - 1)
				ui.screens.confirm_new.show()
				ui.localize_visible()
		"confirm_start": start_run()
		"story_next", "story_skip":
			if phase == "game_over" and ui.opening.movie_id == "game_over":
				set_phase("game_over")
				return
			if phase == "menu" and ui.opening.visible:
				ui.opening.stop_playback()
				audio.set_track("menu", true)
				return
			if phase != "story": return
			var movie_with_next_page := story_kind in ["chapter", "campaign_finale"] and ui.opening.visible
			if (command == "story_next" or movie_with_next_page) and story_index < story_page_count() - 1:
				story_index += 1; set_phase("story"); save_game()
			else: finish_story()
		"story_replay":
			if phase == "menu": show_cinematic_archive()
		"archive_watch":
			if phase != "menu" or not ui.screens.cinematic_archive.visible or ui.opening.visible: return
			if not CinematicArchive.entries(int(profile.get("cinematic_progress", 0))).any(func(film): return film.id == argument): return
			if cinematic_enabled and ui.show_cinematic(argument, preferences, window_focused, true): audio.set_track("")
			elif argument == "opening": start_intro("menu")
			else: ui.toast("VİDEO AÇILAMADI")
		"archive_close":
			if phase == "menu" and not ui.opening.visible: ui.screens.cinematic_archive.hide()
		"cancel_start": ui.screens.confirm_new.hide()
		"next_stage": next_stage()
		"next_galaxy": next_galaxy(argument)
		"fleet":
			if phase != "menu": return
			replacement_fleet = false;fleet_preview=not ui.screens.new_game.visible
			var ids=fleet_ids()
			if ids.is_empty():return
			fleet_index=maxi(0,ids.find(selected_ship));ui.show_fleet(ids,fleet_index);ui.widgets.fleet_select.disabled=fleet_preview
		"replacement_fleet":
			if phase != "defeat" or run.credits <= 0 or ExpeditionLog.fleet(run,profile.ships).is_empty(): return
			replacement_fleet = true;fleet_preview=false
			var ids=fleet_ids();fleet_index=maxi(0,ids.find(ui.replacement_ship_id()));ui.show_fleet(ids,fleet_index);ui.widgets.fleet_select.disabled=false
		"fleet_shift":
			if not ui.screens.fleet.visible or fleet_ids().is_empty(): return
			fleet_index=posmod(fleet_index+int(argument),fleet_ids().size());ui.show_fleet(fleet_ids(),fleet_index)
		"fleet_select":
			if not ui.screens.fleet.visible or fleet_ids().is_empty(): return
			if replacement_fleet and phase == "defeat":
				ui.select_replacement_ship(fleet_ids()[fleet_index])
			elif phase == "menu" and not fleet_preview:
				selected_ship = fleet_ids()[fleet_index]; show_menu_ship(selected_ship); ui.select_ship(selected_ship)
			else: return
			close_fleet()
		"fleet_close": close_fleet()
		"continue":
			if not load_game(): ui.toast("KAYIT OKUNAMADI")
		"manual_save", "load_manual":show_saves()
		"load_quick":load_manual()
		"saves_close":ui.screens.saves.hide()
		"save_named":save_named(argument.to_int())
		"load_named":
			var index=argument.to_int()
			if index>=0 and index<SaveSlots.COUNT and load_game(SaveSlots.key(index)):save_game()
		"replacement": buy_replacement()
		"loss_start":
			if phase in ["defeat","game_over"]:set_phase("menu");ui.show_new_game(selected_difficulty,profile.ships,selected_ship)
		"pause": pause_game()
		"resume": resume_game()
		"menu":
			if save_game(): set_phase("menu")
		"depart":
			if phase != "hangar": return
			if ExpeditionLog.needs_choice(run):ui.show_discovery(run);return
			set_phase("flight"); save_game(); show_route_banner()
		"finish_salvage": world.finish_salvage();save_game()
		"repair_kit": world.repair_kit(); save_game()
		"nova": world.nova(); save_game()
		"upgrade_weapon", "upgrade_speed", "upgrade_engine", "weapon_mod", "upgrade_signature", "recharge", "upgrade_shield", "repair_hull", "buy_kit", "switch_weapon", "upgrade_missile", "upgrade_side", "switch_side", "upgrade_magnet", "upgrade_reactor", "upgrade_refit": purchase(command)
		"hangar_tab": ui.select_hangar_tab(argument)
		"retry", "result_continue":
			if phase == "stage_clear": next_stage()
			elif phase == "victory": start_run()
			elif phase == "defeat":
				buy_replacement()
		"gameover_close":
			ui.screens.gameover_story.hide()
		"exploration":
			if phase=="hangar":ui.show_exploration(run,gear_index)
		"exploration_close":ui.screens.exploration.hide()
		"discovery_accept":
			if phase!="hangar":return
			ui.screens.discovery.hide();begin_expedition(false)
		"discovery_decline":
			if phase!="hangar":return
			ExpeditionLog.decide(run,"declined");ui.screens.discovery.hide();save_game()
		"expedition_start":begin_expedition(false)
		"expedition_abort":
			if phase=="paused" and ExpeditionLog.active(run):finish_expedition(false)
		"gear_shift":
			if phase != "hangar" or not ui.screens.exploration.visible: return
			var ids = ExpeditionLog.available_gears(run)
			if ids.is_empty(): return
			gear_index = posmod(gear_index + int(argument), ids.size())
			ui.show_exploration(run, gear_index)
		"gear_equip", "gear_upgrade", "gear_off":
			if phase != "hangar" or not ui.screens.exploration.visible: return
			var ids = ExpeditionLog.available_gears(run)
			if ids.is_empty(): return
			var id: String = ids[posmod(gear_index, ids.size())]
			if command=="gear_upgrade":ExpeditionLog.upgrade_gear(run,id)
			else:ExpeditionLog.equip_gear(run,"" if command=="gear_off" else id)
			save_game();ui.update_hangar(run);ui.show_exploration(run,gear_index)
		"operations": ui.show_operations(run)
		"operations_close": ui.screens.operations.hide()
		"send_aid":
			begin_expedition(true)
		"settings":
			if phase not in ["menu", "paused"]: return
			ui.update_settings()
			ui.show_settings()
		"settings_close":
			binding_weapon_key = ""
			ui.update_preferences(preferences)
			save_audio_preferences()
			ui.screens.settings.hide()
		"bind_weapon_key":
			if ui.phone or not ui.screens.settings.visible or not FIRE_KEYS.has(argument): return
			binding_weapon_key = argument
			ui.update_preferences(preferences, binding_weapon_key)
		"language":
			if phase not in ["menu", "paused"] or not Loc.LANGUAGES.has(argument): return
			Loc.configure(argument);preferences.language=argument;SaveStore.write("preferences",preferences)
			ui.rebuild()
			if not ui.screens.settings.visible: ui.show_settings()
		"difficulty_page":
			if phase=="menu" and ui.screens.new_game.visible:ui.shift_difficulty_page(argument.to_int());ui.localize_visible()
		"difficulty":
			if phase != "menu" or not ui.screens.new_game.visible or not Difficulty.MODES.has(argument): return
			if not postgame_preview and not Difficulty.available(argument,profile):
				ui.widgets.difficulty_info.text=Difficulty.LOCK_HELP;ui.localize_visible();return
			selected_difficulty = argument
			if profiles_enabled: SaveStore.write("preferences", {"difficulty": selected_difficulty,"difficulty_version":2}, player_id)
			else:
				preferences.difficulty = selected_difficulty
				preferences.difficulty_version=2
				SaveStore.write("preferences", preferences)
			ui.update_difficulty(selected_difficulty)
			ui.localize_visible()
		"records": ui.show_records(profile)
		"records_close": ui.screens.records.hide()
		"help": ui.screens.help.show();ui.localize_visible()
		"close_help": ui.screens.help.hide()
		"music_volume", "sound_volume":
			preferences[command] = clampf(argument.to_float() / 100.0, 0, 1)
			if command == "music_volume":
				audio.music_volume = preferences.music_volume
			else:
				audio.effects_volume = preferences.sound_volume
			preference_save_timer.start()
		"music", "sound", "haptics", "parallax", "shake", "auto_fire":
			preferences[command] = not preferences[command]
			match command:
				"music": audio.music_enabled = preferences.music
				"sound": audio.effects_enabled = preferences.sound
				"haptics": haptics.enabled = preferences.haptics
				"parallax": painter.parallax_enabled = preferences.parallax
				"shake": painter.shake_enabled = preferences.shake
				"auto_fire":
					world.auto_fire = preferences.auto_fire
					world.clear_fire_input()
			SaveStore.write("preferences", preferences)
			ui.update_preferences(preferences, binding_weapon_key)
			ui.localize_visible()
		"refresh":
			update_continue_label()
			ui.update_settings()
			ui.update_difficulty(selected_difficulty)
			ui.update_preferences(preferences, binding_weapon_key)
			ui.show_player_name(player_name)
			if run != null:
				ui.update_hud(run, world)
				if phase == "hangar": ui.update_hangar(run)
				if phase in ["victory", "defeat", "game_over"]: ui.show_result(phase == "victory", run)
				if phase in ["stage_clear", "galaxy_clear"]: ui.show_clear(run)
			if phase == "story" and not ui.opening.visible: show_story_page()
			if phase in ["defeat", "game_over"]: ui.show_loss(run, ExpeditionLog.fleet(run,profile.ships), has_manual_save())
			if phase == "game_over" and ui.screens.gameover_story.visible: ui.show_gameover(run, has_manual_save())
			ui.update_save_state(can_manual_save(), has_manual_save())
			ui.localize_visible()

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
		var wanted_music=MusicCatalog.flight(run,world.boss_spawned,audio.launch_finished)
		if audio.track!=wanted_music:audio.set_track(wanted_music)

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo or not is_instance_valid(ui) or ui.phone: return
	var key: int = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	if not binding_weapon_key.is_empty() and ui.screens.settings.visible:
		if not event.pressed: return
		get_viewport().set_input_as_handled()
		if key == KEY_ESCAPE:
			binding_weapon_key = ""
		elif key in FLIGHT_SHORTCUTS or OS.get_keycode_string(key).is_empty():
			ui.widgets[binding_weapon_key].text = Loc.t("BAŞKA TUŞA BAS")
			return
		else:
			var other := "missile_key" if binding_weapon_key == "fire_key" else "fire_key"
			if key == preferences[other]:
				preferences[other] = preferences[binding_weapon_key]
			preferences[binding_weapon_key] = key
			binding_weapon_key = ""
			SaveStore.write("preferences", preferences)
		ui.update_preferences(preferences, binding_weapon_key)
	elif phase == "flight" and not transition_busy and window_focused and not world.auto_fire:
		if key == preferences.fire_key or key == preferences.missile_key:
			world.set_weapon_trigger(key == preferences.missile_key, event.pressed)
			get_viewport().set_input_as_handled()

func _unhandled_key_input(event: InputEvent) -> void:
	if transition_busy or not event is InputEventKey or not event.pressed or event.echo: return
	var key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	match key:
		KEY_ESCAPE, KEY_P:
			if key == KEY_ESCAPE and phase == "story" and ui.opening.visible: finish_story()
			elif key == KEY_ESCAPE and phase in ["menu", "game_over"] and ui.opening.visible: _on_action("story_skip", "")
			elif ui.screens.settings.visible:_on_action("settings_close", "")
			elif ui.screens.profile_delete.visible:_on_action("profile_delete_cancel","")
			elif ui.screens.profiles.visible:_on_action("profiles_close","")
			elif ui.screens.scores.visible:ui.screens.scores.hide()
			elif ui.screens.cinematic_archive.visible: _on_action("archive_close", "")
			elif ui.screens.discovery.visible:_on_action("discovery_decline","")
			elif ui.screens.saves.visible:ui.screens.saves.hide()
			elif ui.screens.exploration.visible:ui.screens.exploration.hide()
			elif ui.screens.fleet.visible:close_fleet()
			elif ui.screens.confirm_new.visible:ui.screens.confirm_new.hide()
			elif ui.screens.new_game.visible:ui.screens.new_game.hide();update_continue_label()
			elif ui.screens.gameover_story.visible:_on_action("gameover_close","")
			elif ui.screens.records.visible:ui.screens.records.hide()
			elif ui.screens.help.visible:ui.screens.help.hide()
			elif ui.screens.operations.visible:ui.screens.operations.hide()
			elif phase=="flight":pause_game()
			elif phase=="paused":resume_game()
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
	var error = image.save_png(folder.path_join("eden-vector-%d.png" % Time.get_unix_time_from_system()))
	ui.toast("EKRAN GÖRÜNTÜSÜ KAYDEDİLDİ" if error == OK else "EKRAN GÖRÜNTÜSÜ KAYDEDİLEMEDİ")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(world):
		window_focused = false
		if not preference_save_timer.is_stopped(): save_audio_preferences()
		if not transition_busy: pause_game()
		audio.suspend(true)
		if is_instance_valid(ui): ui.opening.set_playback_paused(true)
		if is_instance_valid(haptics): haptics.suspend(true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and is_instance_valid(audio):
		window_focused = true; audio.suspend(phase == "paused")
		if is_instance_valid(ui): ui.opening.set_playback_paused(false)
		if is_instance_valid(haptics): haptics.suspend(phase in ["paused", "menu", "story", "hangar"])
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		request_quit()

func save_audio_preferences() -> void:
	preference_save_timer.stop()
	SaveStore.write("preferences", preferences)

func request_quit() -> void:
	if is_instance_valid(preference_save_timer) and not preference_save_timer.is_stopped():
		save_audio_preferences()
	if quitting: return
	quitting = true
	if is_instance_valid(world): save_game()
	if is_instance_valid(world): world.active = false; world.effects_paused = true; world.cancel_drag()
	if is_instance_valid(audio): audio.stop_all()
	if is_instance_valid(ui) and ui.opening.visible: ui.opening.stop_playback()
	# Allow the audio mixer to retire queued WAV playbacks before its driver exits.
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()

func _exit_tree() -> void:
	Catalog.ship_cache.clear();BossRoster.clear_cache();ExpeditionCreatures.clear_cache();HumanFleet.clear_cache()

func finish_story() -> void:
	transition_to(complete_story)

func complete_story() -> void:
	set_phase(story_target)
	if story_target == "menu": show_cinematic_archive()
	if run != null and story_target != "menu":
		save_game(true)
		if story_target == "flight": show_route_banner(story_kind in ["opening", "intro"])

func story_page_count() -> int:
	if story_kind == "campaign_finale": return Story.FINALE_CINEMATICS.size() + 1
	return 3 if story_kind in ["intro", "ending"] else story_payload.get("pages", []).size() if story_kind == "chapter" else 1

func show_story_page() -> void:
	if story_kind == "campaign_finale":
		ui.show_story(Story.ending_record(run))
		return
	var page = Story.intro_page(story_index) if story_kind == "intro" else Story.ending_page(story_index, run) if story_kind == "ending" else story_payload.pages[story_index] if story_kind == "chapter" else story_payload if story_kind in ["event", "belt_warning","expedition_brief","expedition_result","arrival"] else Story.transmission(run.galaxy, run)
	if story_kind=="expedition_brief" and ExpeditionLog.active(run):
		page=story_payload.duplicate()
		page.title=MissionBriefing.title(run.exploration.activity,run.galaxy)
		page.text=MissionBriefing.body(run,run.exploration.activity)
	elif story_kind=="expedition_result" and story_payload.has("after_event"):
		page=story_payload.duplicate(true)
		page.title=ExpeditionText.t("success" if story_payload.after_success else "failure")
		page.text=MissionAftermath.result(run,story_payload.after_event,story_payload.after_success,story_payload.after_before)
	elif story_kind=="arrival" and story_payload.has("after_arrival"):
		page=story_payload.duplicate(true);page.title=ExpeditionText.t("rescue")
		page.text=MissionAftermath.arrival(run,story_payload.after_arrival,story_payload.after_before)
	ui.show_story(page)
	if story_kind=="expedition_brief" and ExpeditionLog.active(run):ui.show_site_illustration(world)

func snapshot_data() -> Dictionary:
	return {"phase": "flight" if phase == "paused" else phase, "run": run.serialize(), "world": world.snapshot(), "story_index": story_index, "story_kind": story_kind, "story_target": story_target, "story_payload": story_payload.duplicate(),"excursion_return":excursion_return.duplicate(true), "launch_music":audio.launch_music_state()}

func can_manual_save() -> bool:
	return run != null and (phase in ["paused","hangar", "stage_clear", "galaxy_clear"] or (phase == "story" and story_kind in ["belt_warning","expedition_brief","expedition_result","arrival"]))

func has_manual_save() -> bool:
	if profiles_enabled and player_id.is_empty(): return false
	if not SaveStore.read("manual", player_id).is_empty() or not SaveSlots.latest(player_id).is_empty(): return true
	var old = SaveStore.read("checkpoint", player_id)
	return not old.is_empty() and int(old.get("run", {}).get("schema", 0)) < 4

func manual_save() -> bool:
	if not can_manual_save(): ui.toast("SEFER KAYDI İÇİN HANGARA VEYA BÖLÜM GEÇİŞİNE ULAŞ"); return false
	var ok = SaveStore.write("manual", snapshot_data(), player_id)
	if ok: record_progress()
	ui.toast("SEFER KAYDEDİLDİ · G%03d / STAGE %02d" % [run.galaxy + 1, run.stage + 1] if ok else "SEFER KAYDI YAZILAMADI")
	ui.update_save_state(can_manual_save(), has_manual_save()); return ok

func load_manual() -> bool:
	var latest = SaveSlots.latest(player_id)
	var slot = "manual" if not SaveStore.read("manual", player_id).is_empty() else latest if not latest.is_empty() else "checkpoint"
	if not has_manual_save() or not load_game(slot): ui.toast("SEFER KAYDI BULUNAMADI"); return false
	save_game(); return true

func buy_replacement() -> bool:
	if phase != "defeat" or ui.screens.fleet.visible: return false
	var id = ui.replacement_ship_id()
	if not run.buy_replacement(id, ExpeditionLog.fleet(run,profile.ships)): return false
	selected_ship = id; world.begin(run); set_phase("flight"); save_game(); show_route_banner()
	return true

func close_fleet() -> void:
	replacement_fleet = false
	ui.screens.fleet.hide();fleet_preview=false

func show_profiles() -> void:
	var players = PlayerProfiles.rows()
	ui.show_profiles(players, player_id, players.is_empty() and PlayerProfiles.has_legacy_progress())

func show_cinematic_archive() -> void:
	ui.show_cinematic_archive(CinematicArchive.entries(int(profile.get("cinematic_progress", 0))))

func hide_profile_keyboard() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		DisplayServer.virtual_keyboard_hide()

func activate_player(player: Dictionary) -> void:
	hide_profile_keyboard()
	player_id = str(player.get("id", ""))
	player_name = str(player.get("name", ""))
	run = null
	world.run = null
	fleet_preview = false
	fleet_index = 0
	gear_index = 0
	excursion_return.clear()
	selected_ship = "kestrel"
	var saved = {} if player_id.is_empty() else SaveStore.read("profile", player_id)
	profile = CampaignProfile.normalize(saved)
	if not player_id.is_empty(): profile.cinematic_progress = CinematicArchive.restore_progress(saved, player_id, false)
	var options = {} if player_id.is_empty() else SaveStore.read("preferences", player_id)
	selected_difficulty = Difficulty.allowed(Difficulty.preference(options),profile)
	pending_player_deletion = ""
	ui.save_name_drafts.clear()
	ui.widgets.player_input.clear()
	set_phase("menu")

func update_continue_label() -> void:
	var active = {} if profiles_enabled and player_id.is_empty() else SaveStore.read("active", player_id)
	ui.update_campaign_preview(active)
	ui.widgets.continue_button.disabled = active.is_empty()
	var id = str(active.get("run",{}).get("ship_id",""))
	if phase == "menu":
		show_menu_ship(id if Catalog.valid_ship(id) else selected_ship)
	ui.widgets.continue_button.text = "OTURUMA DEVAM"

func show_menu_ship(id: String) -> void:
	painter.selected_ship = id
	ui.widgets.menu_model.text = Catalog.ship_spec(id).title

func record_progress() -> void:
	if run == null or (profiles_enabled and player_id.is_empty()): return
	PilotLog.observe(profile,run)
	if not run.practice or not profiles_enabled:
		var reached := CinematicArchive.checkpoint(run.galaxy, run.stage, run.stage_resolved, run.in_belt, phase, story_kind)
		profile.cinematic_progress = maxi(int(profile.get("cinematic_progress", 0)), reached)
	SaveStore.write("profile",profile,player_id)

func fleet_ids() -> Array:
	if replacement_fleet and run!=null:return ExpeditionLog.fleet(run,profile.ships)
	if fleet_preview:
		var active=SaveStore.read("active", player_id)
		if active.get("run") is Dictionary:
			var state=RunState.restore(active.run)
			if state!=null:return ExpeditionLog.fleet(state,profile.ships)
	return profile.ships

func show_saves() -> void:
	var legacy=not SaveStore.read("manual", player_id).is_empty() or not SaveStore.read("checkpoint", player_id).is_empty()
	ui.show_saves(can_manual_save(),legacy,player_id)

func save_named(index: int) -> bool:
	if not can_manual_save() or index<0 or index>=SaveSlots.COUNT:return false
	var ok=SaveSlots.write(index,ui.widgets.save_names[index].text,snapshot_data(),player_id)
	if ok:
		ui.save_name_drafts.erase(index)
		record_progress()
	ui.toast(ExpeditionText.t("saved") if ok else Loc.t("KAYIT YAZILAMADI · DOSYA ERİŞİMİNİ KONTROL ET"))
	ui.update_save_state(can_manual_save(),has_manual_save());show_saves()
	return ok

func custom_story(kind: String,title: String,body: String,image: int,target: String,context: Dictionary={}) -> void:
	story_kind=kind;story_index=0;story_target=target;story_payload={"title":title,"text":body,"image":image}
	story_payload.merge(context,true)
	set_phase("story");save_game()

func begin_expedition(probe: bool) -> bool:
	if phase!="hangar" or ExpeditionLog.active(run) or run.in_belt:return false
	var proposal=ExpeditionLog.offer(run)
	if probe:
		if not ExpeditionLog.reserve_contract(run):return false
		var key=ExpeditionLog.contract_key(run)
		proposal={"challenge":1,"challenge_progress":run.galaxy*10+run.stage,"key":"probe:"+key,"type":"probe","contract":key,"duration":36.0,"seed":Campaign.encounter_seed(run.galaxy,run.stage,8),"name":"ATLAS"}
	if proposal.is_empty():return false
	excursion_return=world.snapshot()
	if not ExpeditionLog.start(run,proposal):excursion_return.clear();return false
	world.begin(run)
	if proposal.type in ["surface", "cave"]: ExpeditionArt.prepare(ExpeditionBiomes.for_world(world))
	custom_story("expedition_brief",MissionBriefing.title(proposal,run.galaxy),MissionBriefing.body(run,proposal),4 if proposal.type=="surface" else 5 if proposal.type=="cave" else 1,"flight")
	return true

func finish_expedition(success: bool) -> void:
	if not ExpeditionLog.active(run):return
	var reward_before=MissionAftermath.capture(run)
	var event=ExpeditionLog.finish(run,success)
	if not excursion_return.is_empty():world.restore(run,excursion_return)
	else:world.reset_field()
	excursion_return.clear()
	var body=MissionAftermath.result(run,event,success,reward_before)
	if success:
		var gear=ExpeditionBiomes.reward(event,run.galaxy)
		gear_index=maxi(0, ExpeditionLog.available_gears(run).find(gear))
	custom_story("expedition_result",ExpeditionText.t("success" if success else "failure"),body,4 if success else 1,"hangar",{"after_event":event,"after_success":success,"after_before":reward_before})
