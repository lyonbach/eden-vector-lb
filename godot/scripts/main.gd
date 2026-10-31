extends Node

var world: FlightWorld
var painter: SpacePainter
var ui: GameUI
var audio: SoundSystem
var run: RunState
var phase: String = "menu"
var selected_ship: String = "kestrel"
var profile: Dictionary = {}
var autosave: float = 0.0
var hud_timer: float = 0.0

func _ready() -> void:
	if OS.get_cmdline_user_args().has("--test-session"):
		SaveStore.directory_override = "res://tests/.tmp/session"
	if OS.get_cmdline_user_args().has("--phone-preview"):
		get_window().size = Vector2i(1280, 590)
	get_tree().auto_accept_quit = false
	profile = SaveStore.read("profile")
	if profile.is_empty(): profile = {"routes": 0, "wins": 0, "best_score": 0, "bank": Catalog.inventory()}
	world = FlightWorld.new(); add_child(world)
	painter = SpacePainter.new(); painter.world = world; add_child(painter)
	audio = SoundSystem.new(); add_child(audio)
	ui = GameUI.new(); add_child(ui)
	ui.action.connect(_on_action)
	world.route_finished.connect(_on_route_finished)
	world.victory.connect(_on_victory)
	world.defeat.connect(_on_defeat)
	world.sound.connect(audio.effect)
	world.notice.connect(_on_notice)
	ui.select_ship(selected_ship)
	set_phase("menu")

func set_phase(next: String) -> void:
	phase = next
	world.active = next == "flight"
	if not world.active: world.cancel_drag()
	painter.mode = next
	ui.set_phase("result" if next in ["victory", "defeat"] else next)
	audio.suspend(next == "paused")
	if next == "menu":
		painter.selected_ship = selected_ship
		audio.set_track("menu")
		ui.widgets.continue_button.disabled = SaveStore.read("active").is_empty()
		ui.select_ship(selected_ship)
	elif next == "hangar":
		audio.set_track("hangar"); ui.update_hangar(run)
	elif next == "flight":
		audio.set_track("boss" if world.boss_spawned else "sector_%d" % run.route)
	elif next in ["victory", "defeat"]:
		audio.set_track("menu"); ui.show_result(next == "victory", run)
	if run != null: ui.update_hud(run, world)

func start_run() -> void:
	run = RunState.create(selected_ship, profile)
	world.begin(run)
	autosave = 0
	set_phase("flight")
	save_game(true)
	show_route_banner()

func show_route_banner() -> void:
	ui.banner("İLK GALAKSİ / 0%d" % (run.route + 1), Catalog.ROUTES[run.route].title, Catalog.ROUTES[run.route].subtitle)

func save_game(checkpoint: bool = false) -> void:
	if run == null or phase == "menu": return
	var snapshot = {"phase": "flight" if phase == "paused" else phase, "run": run.serialize(), "world": world.snapshot()}
	if not SaveStore.write("active", snapshot):
		ui.toast("KAYIT YAZILAMADI · DOSYA ERİŞİMİNİ KONTROL ET")
	if checkpoint: SaveStore.write("checkpoint", snapshot)

func load_game(slot: String = "active") -> bool:
	var data = SaveStore.read(slot)
	if data.is_empty() or not data.get("run") is Dictionary or not data.get("world") is Dictionary:
		return false
	var loaded = RunState.restore(data.run)
	if loaded == null: return false
	run = loaded; selected_ship = run.ship_id
	world.restore(run, data.world)
	var saved_phase = data.get("phase", "flight")
	set_phase("paused" if saved_phase == "flight" else saved_phase)
	return true

func pause_game() -> void:
	if phase != "flight": return
	set_phase("paused"); save_game()

func resume_game() -> void:
	if phase != "paused": return
	world.invulnerable = maxf(world.invulnerable, 1.1)
	set_phase("flight")

func _on_route_finished() -> void:
	run.cleared_routes += 1
	profile.routes = maxi(int(profile.get("routes", 0)), run.total_progress())
	SaveStore.write("profile", profile)
	run.route += 1; run.route_time = 0.0; run.shield = run.max_shield()
	world.reset_field()
	set_phase("hangar"); save_game(true); audio.effect("upgrade")

func _on_victory() -> void:
	run.cleared_routes += 1
	profile.routes = maxi(int(profile.get("routes", 0)), run.total_progress())
	profile.wins = int(profile.get("wins", 0)) + 1
	profile.best_score = maxi(int(profile.get("best_score", 0)), run.score)
	profile.bank = run.cargo.duplicate()
	SaveStore.write("profile", profile)
	set_phase("victory"); save_game(); audio.effect("upgrade")

func _on_defeat() -> void:
	set_phase("defeat"); save_game(); audio.effect("explosion")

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
		"upgrade_shield": success = run.upgrade_shield(); message = "KALKAN KAPASİTESİ ARTIRILDI"
		"repair_hull": success = run.repair(); message = "GÖVDE TAMAMEN ONARILDI"
		"buy_kit": success = run.buy_kit(); message = "TAMİR KİTİ HAZIR"
		"upgrade_missile": success = run.upgrade_missile(); message = "GÜDÜMLÜ FÜZE SİSTEMİ HAZIR"
		"upgrade_side": success = run.upgrade_side(); message = "%s / %s HAZIR" % [run.side_weapon().title, Catalog.ROMAN[run.side_level]]
		"switch_side":
			run.switch_side_weapon(); success = true; message = "%s SEÇİLDİ · TAKMAK İÇİN MADEN KULLAN" % run.side_weapon().title
		"switch_weapon":
			run.switch_weapon(); success = true; message = "%s TAKILDI / SEVİYE I / %%50 YATIRIM İADESİ" % run.weapon().title
	if not success:
		var lock = run.upgrade_lock() if command == "upgrade_weapon" else run.side_lock() if command == "upgrade_side" else ""
		ui.toast(lock if not lock.is_empty() else "YETERLİ MADEN YOK")
		return
	audio.effect("upgrade"); ui.toast(message)
	ui.update_hangar(run); ui.update_hud(run, world); save_game(true)

func _on_action(command: String, argument: String) -> void:
	match command:
		"ship":
			selected_ship = argument; painter.selected_ship = argument; ui.select_ship(argument)
		"start": start_run()
		"continue":
			if not load_game(): ui.toast("KAYIT OKUNAMADI")
		"pause": pause_game()
		"resume": resume_game()
		"menu":
			save_game(); set_phase("menu")
		"depart":
			set_phase("flight"); save_game(); show_route_banner()
		"repair_kit": world.repair_kit(); save_game()
		"nova": world.nova(); save_game()
		"upgrade_weapon", "upgrade_shield", "repair_hull", "buy_kit", "switch_weapon", "upgrade_missile", "upgrade_side", "switch_side": purchase(command)
		"hangar_tab": ui.select_hangar_tab(argument)
		"retry":
			if phase == "victory": start_run()
			elif load_game("checkpoint"):
				if phase == "paused": resume_game()
			else: start_run()
		"help": ui.screens.help.show()
		"close_help": ui.screens.help.hide()
		"sound": ui.widgets.sound.text = "SES AÇIK" if audio.toggle() else "SES KAPALI"
		"refresh":
			ui.widgets.continue_button.disabled = SaveStore.read("active").is_empty()
			ui.widgets.sound.text = "SES AÇIK" if audio.enabled else "SES KAPALI"
			if run != null:
				ui.update_hud(run, world)
				if phase == "hangar": ui.update_hangar(run)
				if phase in ["victory", "defeat"]: ui.show_result(phase == "victory", run)

func _process(dt: float) -> void:
	if run == null: return
	hud_timer += dt
	if hud_timer > 0.10:
		hud_timer = 0; ui.update_hud(run, world)
	if phase == "flight":
		autosave += dt
		if autosave > 8.0:
			autosave = 0; save_game()
		if world.boss_spawned and audio.track != "boss": audio.set_track("boss")

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	var key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	match key:
		KEY_ESCAPE, KEY_P:
			if ui.screens.help.visible: ui.screens.help.hide()
			elif phase == "flight": pause_game()
			elif phase == "paused": resume_game()
		KEY_N, KEY_SPACE:
			if phase == "flight": world.nova(); save_game()
		KEY_R:
			if phase == "flight": world.repair_kit(); save_game()
		KEY_F11:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		KEY_F12: capture()

func capture() -> void:
	await RenderingServer.frame_post_draw
	var folder = "user://screenshots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var image = get_viewport().get_texture().get_image()
	var error = image.save_png(folder.path_join("galaxy-miner-%d.png" % Time.get_unix_time_from_system()))
	ui.toast("EKRAN GÖRÜNTÜSÜ KAYDEDİLDİ" if error == OK else "EKRAN GÖRÜNTÜSÜ KAYDEDİLEMEDİ")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(world):
		pause_game()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if is_instance_valid(world): save_game()
		get_tree().quit()
