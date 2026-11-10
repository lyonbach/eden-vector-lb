extends CanvasLayer

# Temporary tooling. No normal-game script references this module.
var main
var root: Control
var overlay: Control
var floating: Button
var tag: Label
var status: Label
var pages: Dictionary = {}
var tabs: Dictionary = {}
var buttons: Dictionary = {}
var galaxy: SpinBox
var stage: SpinBox
var leg: OptionButton
var ships: OptionButton
var weapons: OptionButton
var power: SpinBox
var speed: SpinBox
var side: OptionButton
var missile: SpinBox
var ship_ids: Array = []
var opened: bool = false
var god_mode: bool = true
var active_tab: String = "jump"
var selection: Dictionary = {}
var site_type: OptionButton
var site_biome: OptionButton
var gear_choice: OptionButton
var gear_level: SpinBox

func _ready() -> void:
	if SaveStore.directory_override.is_empty():
		queue_free(); return
	layer = 90; process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new(); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	root.theme = main.ui.root.theme
	ship_ids = Catalog.SHIPS.keys()
	for i in Campaign.GALAXIES: ship_ids.append(Campaign.reward_id(i))
	god_mode = bool(SaveStore.read("testbench").get("god_mode", true))
	if main.run != null and not god_mode: main.world.invulnerable = minf(main.world.invulnerable, 2.0)
	rebuild()
	get_viewport().size_changed.connect(rebuild)

func label(parent: Control, value: String, rect: Rect2, size: int = 15, color: Color = Color("dceeea")) -> Label:
	return main.ui.text(parent, value, rect, size, color)

func button(parent: Control, title: String, rect: Rect2, command: String, primary: bool = false) -> Button:
	var b = TouchActionButton.new(); b.text = title; b.position = rect.position; b.size = rect.size
	b.custom_minimum_size.y = 56
	b.add_theme_font_size_override("font_size", 17 if ViewportLayout.phone_mode() else 18)
	b.add_theme_color_override("font_color", Color("09251f") if primary else Color("e3ece9"))
	b.add_theme_stylebox_override("normal", main.ui.style(Color("79edcb") if primary else Color("142c3a"), Color("799ea966")))
	b.add_theme_stylebox_override("hover", main.ui.style(Color("a5ffdc") if primary else Color("24535b")))
	b.add_theme_stylebox_override("pressed", main.ui.style(Color("55c5a5") if primary else Color("32596b")))
	b.pressed.connect(func(): b.release_focus(); execute(command))
	parent.add_child(b); buttons[command] = b
	return b

func spinner(parent: Control, title: String, rect: Rect2, maximum: int, minimum: int = 1) -> SpinBox:
	label(parent, title, Rect2(rect.position, Vector2(rect.size.x, 20)), 12, Color("97b0bb"))
	var field = SpinBox.new(); field.min_value = minimum; field.max_value = maximum; field.step = 1
	field.position = rect.position + Vector2(0, 22); field.size = Vector2(rect.size.x, 56)
	field.add_theme_font_size_override("font_size", 19); field.get_line_edit().add_theme_font_size_override("font_size", 19)
	parent.add_child(field); return field

func dropdown(parent: Control, title: String, rect: Rect2) -> OptionButton:
	label(parent, title, Rect2(rect.position, Vector2(rect.size.x, 20)), 12, Color("97b0bb"))
	var field = OptionButton.new(); field.position = rect.position + Vector2(0, 22); field.size = Vector2(rect.size.x, 56)
	field.fit_to_longest_item = false; field.clip_text = true; field.add_theme_font_size_override("font_size", 15)
	parent.add_child(field); return field

func remember_selection() -> void:
	if not is_instance_valid(galaxy): return
	selection = {"galaxy": galaxy.value, "stage": stage.value, "leg": leg.selected, "ship": ships.selected,
		"weapon": weapons.selected, "power": power.value, "speed": speed.value, "side": side.selected, "missile": missile.value,"site_type":site_type.selected if is_instance_valid(site_type) else 0,"site_biome":site_biome.selected if is_instance_valid(site_biome) else 0,"gear":gear_choice.selected if is_instance_valid(gear_choice) else 0,"gear_level":gear_level.value if is_instance_valid(gear_level) else 1}

func rebuild() -> void:
	remember_selection()
	for child in root.get_children(): root.remove_child(child); child.queue_free()
	pages.clear(); tabs.clear(); buttons.clear()
	var safe = ViewportLayout.safe_rect(get_viewport())
	root.position = safe.position; root.scale = Vector2.ONE * ViewportLayout.ui_scale(safe, ViewportLayout.phone_mode()); root.size = safe.size / root.scale
	var s = root.size
	floating = button(root, "TEST / F2", Rect2(s.x - 112, s.y * 0.5 - 28, 104, 56), "toggle")
	tag = label(root, "", Rect2(s.x * 0.5 - 210, s.y - 23, 420, 20), 12, Color("ffce89")); tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay = Control.new(); overlay.size = s; overlay.mouse_filter = Control.MOUSE_FILTER_STOP; root.add_child(overlay)
	var shade = ColorRect.new(); shade.color = Color("030b13ec"); shade.size = s; overlay.add_child(shade)
	var size = Vector2(minf(1200, s.x - 20), minf(520, s.y - 12))
	var panel = main.ui.box(overlay, Rect2((s - size) * 0.5, size), Color("0a1927"))
	label(panel, "GEÇİCİ TEST MODU", Rect2(18, 10, size.x - 36, 30), 24, Color("ffd29a"))
	label(panel, "Ayrı test kaydı · F2 ile aç/kapat · Bölüm ve geçişleri beklemeden dene", Rect2(18, 42, size.x - 36, 23), 12, Color("a7b9c2"))
	var names = {"jump": "BÖLÜM / GEÇİŞ", "loadout": "GEMİ / SİLAH", "story": "HİKÂYE / ARAÇLAR", "save": "KAYIT / KREDİ", "worlds": "DÜNYALAR / GÖREV"}
	var width = size.x - 36
	for i in names.size():
		var id = names.keys()[i]
		tabs[id] = button(panel, names[id], Rect2(18 + i * (width + 8) / 5, 72, (width - 32) / 5, 56), "tab_" + id)
		var page = Control.new(); page.position = Vector2(18, 138); page.size = Vector2(width, size.y - 216); panel.add_child(page); pages[id] = page
	var cell = (width - 20) / 3
	galaxy = spinner(pages.jump, "GALAKSİ / 1–100", Rect2(0, 0, cell, 78), 100)
	stage = spinner(pages.jump, "STAGE / 1–10", Rect2(cell + 10, 0, cell, 78), 10)
	leg = dropdown(pages.jump, "UÇUŞ / DURAK", Rect2((cell + 10) * 2, 0, cell, 78))
	for title in ["1. uçuş / 1. durak", "2. uçuş / 2. durak", "3. uçuş / 3. durak", "Boss yaklaşımı"]: leg.add_item(title)
	var commands = ["flight", "hangar", "boss", "kill_boss", "galaxy_end", "belt"]
	var titles = ["ROTAYA GİT", "HANGARI AÇ", "BOSS’U GETİR", "BOSS’U BİTİR", "GALAKSİ SONU / ÖDÜL", "ATEŞSİZ KUŞAK"]
	for i in commands.size(): button(pages.jump, titles[i], Rect2((i % 3) * (cell + 10), 94 + (i / 3) * 66, cell, 56), commands[i])
	ships = dropdown(pages.loadout, "GEMİ / 103 GÖVDE", Rect2(0, 0, width * 0.58 - 5, 78))
	for id in ship_ids:
		var title = Catalog.ship_spec(id).title
		ships.add_item(title + (" / başlangıç" if Catalog.SHIPS.has(id) else " / galaksi " + str(int(id.trim_prefix("relic_")))))
	weapons = dropdown(pages.loadout, "ANA SİLAH", Rect2(width * 0.58 + 5, 0, width * 0.42 - 5, 78))
	for id in Armory.ORDER: weapons.add_item("GEMİYE ÖZEL SİLAH" if id == "hybrid" else Catalog.WEAPONS[id].title)
	ships.item_selected.connect(func(_index): refresh_weapon_access())
	cell = (width - 30) / 4
	power = spinner(pages.loadout, "GÜÇ / 1–120", Rect2(0, 84, cell, 78), Armory.MAX_POWER)
	speed = spinner(pages.loadout, "HIZ / 1–100", Rect2(cell + 10, 84, cell, 78), Armory.MAX_SPEED)
	side = dropdown(pages.loadout, "YAN SİLAH", Rect2((cell + 10) * 2, 84, cell, 78)); side.add_item("YOK")
	for id in ["pulse", "laser", "plasma"]:
		for tier in 3: side.add_item("%s %d" % [id.to_upper(), tier + 1])
	missile = spinner(pages.loadout, "FÜZE / 0–3", Rect2((cell + 10) * 3, 84, cell, 78), 3, 0)
	cell = (width - 20) / 3
	for i in 3: button(pages.loadout, ["DONANIMI UYGULA", "MAKSİMUM DONANIM", "TÜM FİLOYU AÇ"][i], Rect2(i * (cell + 10), 176, cell, 56), ["apply", "max", "unlock"][i])
	var half = (width - 10) / 2
	button(pages.story, "", Rect2(0, 0, half, 56), "god")
	button(pages.story, "HER MADENDEN +10.000", Rect2(half + 10, 0, half, 56), "minerals")
	button(pages.story, "GEMİ / KALKAN / KİTLERİ YENİLE", Rect2(0, 66, half, 56), "heal")
	button(pages.story, "SIRADAKİ EKRAN / DURAĞA GEÇ", Rect2(half + 10, 66, half, 56), "advance")
	for i in 3: button(pages.story, ["GİRİŞ HİKÂYESİ", "GALAKSİ MESAJI", "OYUN SONU"][i], Rect2(i * (cell + 10), 132, cell, 56), ["intro", "transmission", "ending"][i])
	label(pages.story, "Galaksi mesajı seçilen galaksiye aittir. Boss’u bitirmek gerçek ödül ve geçiş akışını çalıştırır.", Rect2(0, 202, width, 32), 12, Color("9fb3bb"))
	button(pages.save, "SEFERİ KAYDET / F5", Rect2(0, 0, half, 56), "manual")
	button(pages.save, "SEFER KAYDINI YÜKLE", Rect2(half + 10, 0, half, 56), "load_manual")
	button(pages.save, "YEDEK GEMİ KREDİSİ +3", Rect2(0, 66, half, 56), "credits")
	button(pages.save, "GEMİYİ PATLAT / HASAR TESTİ", Rect2(half + 10, 66, half, 56), "destroy_ship")
	label(pages.save, "Kayıt için önce hangara / bölüm sonuna git. Son krediyle alınan gemi de patlarsa Game Over.\nBu düğmeler yalnızca ayrı test kaydını değiştirir.", Rect2(0, 140, width, 72), 15, Color("9fb3bb")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cell=(width-20)/3
	site_type=dropdown(pages.worlds,"GÖREV / GALAKSİYİ İLK SEKMENDE SEÇ",Rect2(0,0,cell,78))
	for title in ["Gezegen yüzeyi","Mağara","Kurtarma / refakat","Dünya kargosu"]:site_type.add_item(title)
	site_biome=dropdown(pages.worlds,"BİYOM / 6 FARKLI AİLE",Rect2(cell+10,0,cell,78))
	for i in 6:site_biome.add_item(str(i+1)+" / "+ExpeditionText.t("biome_"+ExpeditionBiomes.SURFACE[i]))
	site_type.item_selected.connect(func(_i):
		for i in 6:site_biome.set_item_text(i,str(i+1)+" / "+ExpeditionText.t("biome_"+(ExpeditionBiomes.CAVES[i] if site_type.selected==1 else ExpeditionBiomes.SURFACE[i])))
	)
	gear_choice=dropdown(pages.worlds,"KALICI DONANIM",Rect2((cell+10)*2,0,cell,78))
	for id in ExpeditionLog.GEARS:gear_choice.add_item(ExpeditionText.t(id))
	gear_level=spinner(pages.worlds,"DONANIM KADEMESİ / 1–12",Rect2(0,86,cell,78),12)
	button(pages.worlds,"GÖREVİ BAŞLAT",Rect2(cell+10,108,cell,56),"site_launch",true)
	button(pages.worlds,"DONANIMI AÇ / TAK",Rect2((cell+10)*2,108,cell,56),"site_gear")
	button(pages.worlds,"GÖREVİ BAŞARILI BİTİR",Rect2(0,176,cell,56),"site_complete")
	button(pages.worlds,"PATLAMA ÇEŞİTLERİ",Rect2(cell+10,176,cell,56),"site_fx")
	button(pages.worlds,"YENİ SEFER / GERÇEK DENGE",Rect2((cell+10)*2,176,cell,56),"site_new")
	status = label(panel, "", Rect2(18, size.y - 66, width - 230, 56), 12, Color("ffcf95")); status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(panel, "OYUNA DÖN / F2", Rect2(size.x - 230, size.y - 66, 212, 56), "toggle", true)
	apply_selection(); select_tab(active_tab); overlay.visible = opened; floating.visible = not opened; refresh_status()

func apply_selection() -> void:
	galaxy.value = selection.get("galaxy", 1); stage.value = selection.get("stage", 1); leg.select(selection.get("leg", 0))
	ships.select(selection.get("ship", 0)); weapons.select(selection.get("weapon", 0))
	power.value = selection.get("power", 1); speed.value = selection.get("speed", 1)
	side.select(selection.get("side", 0)); missile.value = selection.get("missile", 0)
	site_type.select(selection.get("site_type",0));site_biome.select(selection.get("site_biome",0));gear_choice.select(selection.get("gear",0));gear_level.value=selection.get("gear_level",1)
	refresh_weapon_access()

func refresh_weapon_access() -> void:
	var hybrid_index = Armory.ORDER.find("hybrid")
	var generation = Catalog.ship_spec(ship_ids[ships.selected]).generation
	var allowed = generation > 0
	weapons.set_item_text(hybrid_index,SignatureArsenal.profile(generation).title if allowed else "GEMİYE ÖZEL SİLAH")
	weapons.set_item_disabled(hybrid_index, not allowed)
	if not allowed and weapons.selected == hybrid_index: weapons.select(0)

func sync_selection() -> void:
	if main.run == null: return
	var run: RunState = main.run
	selection = {"galaxy": run.galaxy + 1, "stage": run.stage + 1, "leg": run.route,
		"ship": maxi(0, ship_ids.find(run.ship_id)), "weapon": maxi(0, Armory.ORDER.find(run.weapon_id)),
		"power": run.level, "speed": run.speed_level, "side": 0 if run.side_level == 0 else ["pulse", "laser", "plasma"].find(run.side_id) * 3 + run.side_level,
		"missile": run.missile_level,"site_type":site_type.selected,"site_biome":site_biome.selected,"gear":gear_choice.selected,"gear_level":gear_level.value}
	apply_selection()

func open_panel() -> void:
	if opened: return
	opened = true; sync_selection(); overlay.show(); floating.hide()
	main.world.cancel_drag(); get_tree().paused = true; main.audio.suspend(true); refresh_status()

func close_panel() -> void:
	if not opened: return
	opened = false; overlay.hide(); floating.show(); get_tree().paused = false
	main.audio.suspend(main.phase == "paused" or not main.window_focused)
	SaveStore.write("testbench", {"god_mode": god_mode})

func select_tab(id: String) -> void:
	if not pages.has(id): return
	active_tab = id
	for key in pages:
		pages[key].visible = key == id
		tabs[key].add_theme_color_override("font_color", Color("79edcb") if key == id else Color("9aafba"))

func ensure_run() -> void:
	if main.run == null:
		main.run = RunState.create(main.selected_ship, main.profile); main.world.begin(main.run)
		main.set_phase("flight")

func prepare_at(g: int, s: int, route: int) -> void:
	if main.run!=null: main.run.practice=true
	ensure_run()
	fx_demo=false
	main.run.galaxy = clampi(g, 0, 99); main.run.stage = clampi(s, 0, 9); main.run.route = clampi(route, 0, 3)
	main.run.route_time = 0; main.run.stage_resolved = false; main.run.campaign_complete = false
	main.run.in_belt = false; main.run.belt_completed = false
	main.run.exploration.activity.clear();main.excursion_return.clear()
	main.run.cleared_stages = main.run.galaxy * 10 + main.run.stage
	heal_run(); main.world.begin(main.run)
	main.ui.clear_comms(); main.set_phase("flight")
	if god_mode: main.world.invulnerable = 1000000

func heal_run() -> void:
	main.run.hull = main.run.max_hull(); main.run.shield = main.run.max_shield()
	main.run.weapon_fault = 0; main.run.damage_wear = 0; main.run.kits = 4; main.run.novas = 2
	main.world.repair_cooldown = 0

func apply_loadout(maximum: bool) -> void:
	main.run.practice=true
	ensure_run()
	main.run.equip_ship(ship_ids[ships.selected]); main.selected_ship = main.run.ship_id
	main.run.store_weapon(); main.run.weapon_id = Armory.ORDER[weapons.selected]
	main.run.load_weapon(); main.run.level = Armory.MAX_POWER if maximum else int(power.value)
	main.run.speed_level = Armory.MAX_SPEED if maximum else int(speed.value); main.run.store_weapon()
	main.run.side_level = 3 if maximum else 0 if side.selected == 0 else (side.selected - 1) % 3 + 1
	main.run.side_id = "plasma" if maximum else "pulse" if side.selected == 0 else ["pulse", "laser", "plasma"][(side.selected - 1) / 3]
	main.run.missile_level = 3 if maximum else int(missile.value)
	if maximum:
		main.run.magnet_level = 5; main.run.shield_level = main.run.doctrine().shield; main.run.engine_level = main.run.doctrine().engine; main.run.reactor_level = main.run.reactor_limit(); main.run.hull_refit = 3 + main.run.galaxy
	heal_run(); main.world.shots.clear(); main.world.missiles.clear()
	main.ui.update_hud(main.run, main.world)
	if main.phase == "hangar": main.ui.update_hangar(main.run)
	main.save_game(true)

func clear_test_threats() -> void:
	# Explicit fast-forward action, isolated to the temporary console.
	for entity in main.world.entities:
		if entity.kind != "boss": entity.dead = true
	main.world.enemy_shots.clear(); main.world.hazards.clear()

func kill_boss() -> void:
	clear_test_threats()
	if main.world.get_boss().is_empty(): main.world.spawn_boss()
	main.world.hit(main.world.get_boss(), 1000000000)

func execute(command: String) -> void:
	if main.run!=null: main.run.practice=true
	if main.quitting: return
	if command == "toggle":
		close_panel() if opened else open_panel(); return
	if command.begins_with("tab_"): select_tab(command.trim_prefix("tab_")); return
	var g = int(galaxy.value) - 1; var s = int(stage.value) - 1; var r = leg.selected
	if command not in ["god", "minerals", "heal", "unlock"]: close_panel()
	match command:
		"site_launch":launch_site(g,s)
		"site_gear":
			ensure_run();var id=ExpeditionLog.GEARS[gear_choice.selected]
			ExpeditionLog.unlock(main.run,id);main.run.exploration.gears[id]=int(gear_level.value);main.run.exploration.active_gear=id
			main.run.exploration.xenite=999;main.world.support_timer=0
			main.ui.toast(ExpeditionText.t(id)+" / "+str(int(gear_level.value)))
		"site_complete":
			if ExpeditionLog.active(main.run):main.finish_expedition(true)
		"site_fx":
			prepare_at(g,s,0);main.world.entities.clear();main.world.spawn_timer=999;main.world.drone_timer=999
			fx_demo=true;fx_timer=0
		"site_new":
			god_mode=false;fx_demo=false;main.world.invulnerable=0
			SaveStore.write("testbench",{"god_mode":false})
			main.set_phase("menu");main._on_action("start","")
		"flight", "hangar", "boss", "kill_boss", "galaxy_end", "belt", "ending":
			prepare_at(99 if command == "ending" else g, 9 if command in ["galaxy_end", "belt", "ending"] else s, 3 if command in ["boss", "kill_boss", "galaxy_end", "belt", "ending"] else r)
			if command == "hangar":
				main.run.route = maxi(1, r); main.set_phase("hangar")
			elif command in ["boss", "kill_boss", "galaxy_end", "belt", "ending"]:
				clear_test_threats(); main.world.spawn_boss(); main.world.get_boss().p = Vector2(main.world.bounds().x - 260, main.world.bounds().y * 0.5)
				if command != "boss": kill_boss()
				if command in ["galaxy_end", "belt", "ending"]: main.finish_boss_exit()
				if command == "belt":
					if main.run.galaxy < 99:
						god_mode = false; main.next_galaxy("current"); main.world.invulnerable = 2.0
						SaveStore.write("testbench", {"god_mode": false})
						main.ui.toast("KUŞAK HASAR TESTİ · ÖLÜMSÜZLÜK KAPALI")
					else: main.ui.toast("SON GALAKSİDEN SONRA KUŞAK YOK · KAZANMA EKRANI")
			else: main.show_route_banner()
			main.save_game(true)
		"manual": main.manual_save()
		"load_manual": main.load_manual()
		"credits":
			ensure_run(); main.run.credits = mini(99, main.run.credits + 3)
			if main.phase == "game_over": main.set_phase("defeat")
			main.save_game(); main.ui.update_hud(main.run, main.world)
		"destroy_ship":
			ensure_run(); god_mode = false; main.world.invulnerable = 0
			SaveStore.write("testbench", {"god_mode": false})
			if main.phase == "flight": main.world.hurt(main.run.max_hull() + main.run.max_shield() + 1)
		"apply", "max": apply_loadout(command == "max")
		"god":
			god_mode = not god_mode
			if main.run != null: main.world.invulnerable = 1000000 if god_mode else 0
			SaveStore.write("testbench", {"god_mode": god_mode})
			main.save_game()
		"minerals":
			ensure_run()
			for key in Catalog.MINERALS: main.run.collect(key, 10000)
		"heal": ensure_run(); heal_run()
		"unlock":
			main.profile.ships = ship_ids.duplicate(); main.profile.stages = 1000
			ensure_run(); main.run.milestone_base = 1000; SaveStore.write("profile", main.profile)
		"advance": advance()
		"intro": main.start_run()
		"transmission":
			prepare_at(g, s, r); main.story_kind = "transmission"
			main.story_index = 0; main.story_target = "hangar"; main.set_phase("story"); main.save_game(true)
	if command in ["minerals", "heal", "unlock"]:
		main.save_game(true); main.ui.update_hud(main.run, main.world)
		if main.phase == "hangar": main.ui.update_hangar(main.run)
	refresh_status()

func advance() -> void:
	ensure_run()
	match main.phase:
		"paused": main.resume_game(); advance()
		"story": main._on_action("story_next", "")
		"hangar": main._on_action("depart", "")
		"boss_exit": main.finish_boss_exit()
		"stage_clear": main.next_stage()
		"galaxy_clear": main.next_galaxy("current")
		"flight":
			if main.world.boss_spawned:
				if main.world.defeated_boss.is_empty(): kill_boss()
				else: clear_test_threats(); main.world.finish_transition_if_clear()
			else:
				clear_test_threats(); main.run.route_time = main.run.route_spec().duration; main.world.tick(0.001)
		"defeat": main._on_action("retry", "")
		_: main.ui.toast("BÖLÜM / GEÇİŞ SEKMESİNDEN BİR KONUM SEÇ")

func refresh_status() -> void:
	if not is_instance_valid(status): return
	buttons.god.text = "ÖLÜMSÜZLÜK: " + ("AÇIK" if god_mode else "KAPALI")
	tag.text = "TEST KAYDI · F2" + (" · HASAR ALMAZ" if god_mode else " · NORMAL HASAR")
	status.text = "Ayrı test profili / " + main.phase.to_upper()
	if main.run != null: status.text += "\nG%03d · STAGE %02d · %s" % [main.run.galaxy + 1, main.run.stage + 1, main.run.ship().title]

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key = event.physical_keycode if event.physical_keycode else event.keycode
		if key == KEY_F2 or (opened and key == KEY_ESCAPE):
			execute("toggle"); get_viewport().set_input_as_handled()

func _process(_dt: float) -> void:
	if fx_demo and not opened and main.phase=="flight":
		fx_timer-=_dt
		if fx_timer<=0:show_effects();fx_timer=2.5
	if god_mode and main.run != null and main.phase == "flight": main.world.invulnerable = 1000000

func _exit_tree() -> void:
	if get_tree() != null: get_tree().paused = false

var fx_demo=false
var fx_timer=0.0
func launch_site(g: int,s: int) -> void:
	fx_demo=false;prepare_at(g,s,2)
	var kind=["surface","cave","rescue","probe"][site_type.selected]
	var seed=Campaign.encounter_seed(g,s,7)
	var event={"key":"test:%d:%d:%s"%[g,s,kind],"type":kind,"duration":90.0 if kind=="rescue" else 48.0 if kind=="probe" else 124.0,"min_duration":68.0 if kind=="rescue" else 100.0,"target":5,"biome":site_biome.selected,"seed":seed,"name":ExpeditionBiomes.site_name(g,s)}
	if kind=="probe":
		main.run.exploration.contracts.erase(ExpeditionLog.contract_key(main.run))
		for key in ExpeditionLog.contract_cost(main.run):main.run.cargo[key]=maxi(main.run.cargo[key],ExpeditionLog.contract_cost(main.run)[key])
		ExpeditionLog.reserve_contract(main.run);event.contract=ExpeditionLog.contract_key(main.run)
	main.run.exploration.completed.erase(event.key)
	main.excursion_return=main.world.snapshot();ExpeditionLog.start(main.run,event);main.world.begin(main.run)
	main.custom_story("expedition_brief",MissionBriefing.title(event,g),MissionBriefing.body(main.run,event),4 if kind=="surface" else 5 if kind=="cave" else 1,"flight")
	main.save_game(true)

func show_effects() -> void:
	var area=ViewportLayout.flight_rect(main.get_viewport())
	for i in ExplosionDesign.STYLES.size():
		var at=area.position+Vector2(area.size.x*(.16+(i%3)*.33),area.size.y*(.18+(i/3)*.3))
		main.world.explosion(at,28 if i<3 else 48 if i<6 else 76,i>=6,ExplosionDesign.STYLES[i])
		main.world.floaters.append({"p":at+Vector2(-35,45),"text":ExplosionDesign.STYLES[i].to_upper(),"color":Color("d4e8f1"),"life":2.3})
