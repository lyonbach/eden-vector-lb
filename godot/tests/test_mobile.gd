extends SceneTree

var passed: int = 0
var failed: int = 0

func check(condition: bool, message: String) -> void:
	if condition:
		passed += 1; print("PASS ", message)
	else:
		failed += 1; push_error("FAIL " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func touch(index: int, down: bool, at: Vector2, canceled: bool = false) -> void:
	var event = InputEventScreenTouch.new()
	event.index = index; event.pressed = down; event.position = at; event.canceled = canceled
	root.push_input(event, true)

func tap(target: Control, index: int = 1) -> void:
	var center = target.get_global_transform_with_canvas() * (target.size * 0.5)
	touch(index, true, center); touch(index, false, center)

func check_buttons(ui: GameUI, label: String) -> void:
	var safe = Rect2(ui.root.position - Vector2.ONE, ui.root.size * ui.root.scale + Vector2.ONE * 2)
	var violations: PackedStringArray = []
	for node in ui.root.find_children("*", "Button", true, false):
		if not node.is_visible_in_tree(): continue
		if not safe.encloses(node.get_global_rect()): violations.append(node.text.replace("\n", "/"))
		if ui.phone and node.size.y < 56: violations.append("small: " + node.text)
	for node in ui.root.find_children("*", "TextureRect", true, false):
		if not node.is_visible_in_tree() or node.texture == null: continue
		if node.texture.resource_path.begins_with("res://assets/branding/") and not safe.encloses(node.get_global_rect()): violations.append("logo outside safe area")
	check(violations.is_empty(), label + " visible controls fit safe area: " + ", ".join(violations))

func run_tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/mobile"
	SaveStore.write("profile", {})
	check(ProjectSettings.get_setting("display/window/handheld/orientation") == DisplayServer.SCREEN_SENSOR_LANDSCAPE, "Phone rotation stays in landscape")
	check(not Input.emulate_mouse_from_touch, "Touch events cannot create duplicate mouse purchases")
	var state = RunState.create()
	var old = state.serialize()
	for key in ["side_id", "side_level", "side_spent"]: old.erase(key)
	var legacy = RunState.restore(old)
	check(legacy != null and legacy.side_level == 0 and legacy.side_id == "pulse", "Version 0.3 saves receive an empty side slot")
	state.cargo = Catalog.inventory()
	var before = state.serialize()
	check(not state.upgrade_side() and state.serialize() == before, "Side installation without minerals is atomic")
	state.cargo = {"ferrite": 1000, "crystal": 1000, "iridium": 1000, "cobalt": 1000}
	check(state.upgrade_side() and state.side_level == 1 and state.cargo.ferrite == 982, "Side Pulse installation pays its complete cost")
	check(not state.upgrade_side() and state.side_level == 1, "Side Pulse II requires a completed stage")
	state.cleared_stages = 1
	check(state.upgrade_side() and not state.upgrade_side(), "Side Pulse III requires three completed stages")
	var investment = state.side_spent.duplicate()
	var refund = state.switch_side_weapon()
	check(state.side_id == "laser" and state.side_level == 0 and refund.ferrite == 0 and state.side_bank.has("pulse"), "Changing side family stores its purchased levels without a refund")
	var balance = state.cargo.duplicate()
	state.switch_side_weapon(); state.switch_side_weapon()
	check(state.cargo == balance, "Changing empty side slots cannot generate minerals")
	state.side_id = "plasma"; state.side_level = 0
	before = state.serialize()
	check(not state.upgrade_side() and state.serialize() == before, "Side Plasma is locked before two stages without charging minerals")
	state.cleared_stages = 2
	check(state.upgrade_side() and state.side_level == 1, "Side Plasma installs after two stages")
	check(not state.upgrade_side(), "Side Plasma II requires four stages")
	state.cleared_stages = 7
	check(state.upgrade_side() and state.upgrade_side() and not state.upgrade_side(), "Side Plasma reaches III after seven stages and stops there")
	check(RunState.restore(state.serialize()).serialize() == state.serialize(), "Side tier and paid investment survive a save round trip")
	var arena = FlightWorld.new(); root.add_child(arena)
	state = RunState.create(); state.side_level = 1
	arena.begin(state); arena.entities.clear(); arena.spawn_timer = 100; arena.drone_timer = 100; arena.fire_timer = 100; arena.side_timer = 100
	for flank in [-1, 1]:
		var at = arena.player + Vector2(-7, flank * 30) + Vector2.from_angle(flank * state.side_weapon().angle) * 80
		arena.spawn_asteroid(at.x, {"r": 14, "y": at.y}); arena.entities[-1].v = Vector2.ZERO; arena.entities[-1].hp = 100.0
	arena.fire_side_weapons(); arena.tick(0.1)
	check(arena.entities[0].hp == 94 and arena.entities[1].hp == 94, "Both Side Pulse ports protect their own flank using swept collisions")
	state.side_id = "laser"; state.side_level = 3
	arena.entities.clear(); arena.shots.clear()
	for distance in [80, 150, 230]:
		var at = arena.player + Vector2(-7, -30) + Vector2.from_angle(-state.side_weapon().angle) * distance
		arena.spawn_asteroid(at.x, {"r": 14, "y": at.y}); arena.entities[-1].v = Vector2.ZERO; arena.entities[-1].hp = 100.0
	arena.fire_side_weapons(); arena.tick(0.2)
	check(arena.entities[0].hp == 84 and arena.entities[1].hp == 84 and arena.entities[2].hp == 100, "Side Laser III pierces exactly two flank targets")
	arena.fire_side_weapons(); arena.side_timer = 0.73
	SaveStore.write("side-shot", {"run": state.serialize(), "world": arena.snapshot()})
	var shot_save = SaveStore.read("side-shot")
	arena.restore(RunState.restore(shot_save.run), shot_save.world)
	check(is_equal_approx(arena.side_timer, 0.73) and arena.shots[-1].source == "side", "Saved side shots and firing delay resume without a free extra volley")
	arena.queue_free()
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main)
	await process_frame; await process_frame
	main.start_run(); main.finish_story(); main.run.hull -= 25; main.ui.update_hud(main.run, main.world)
	var hud: Dictionary = main.ui.widgets
	if main.ui.phone:
		check(not hud.has("weapon") and not hud.has("missile_hud") and not hud.has("pip_0"), "Phone flight omits the persistent equipment strip")
	else:
		check(not hud.weapon.text.is_empty() and not hud.missile_hud.text.is_empty() and hud.has("pip_0"), "Desktop flight keeps its equipment strip")
	check(hud.progress.is_visible_in_tree() and not hud.progress_label.text.is_empty() and hud.cargo_ferrite.is_visible_in_tree(),
		"Flight still shows route progress and minerals")
	var at = Vector2(400, 400)
	touch(0, true, at)
	check(main.world.dragging and main.world.drag_index == 0, "First finger owns relative ship movement")
	var drag = InputEventScreenDrag.new(); drag.index = 0; drag.position = at + Vector2(35, -20); drag.relative = Vector2(35, -20)
	root.push_input(drag, true)
	check(main.world.drag_current == drag.position, "Native drag reaches the flight controller")
	var novas = main.run.novas
	tap(main.ui.widgets.nova_button)
	check(main.run.novas == novas - 1 and main.world.dragging and main.world.drag_index == 0, "Second finger fires exactly one Nova while movement stays held")
	var kits = main.run.kits
	main.run.cargo.ferrite = 100; main.run.cargo.crystal = 100; main.ui.update_hud(main.run, main.world)
	tap(main.ui.widgets.repair_button, 2)
	check(main.run.kits == kits - 1 and main.run.hull > main.run.max_hull() - 25 and main.world.dragging, "Second finger repairs without stealing the movement finger")
	touch(0, false, main.ui.widgets.nova_button.get_global_rect().get_center())
	check(not main.world.dragging and main.run.novas == novas - 1, "Ending movement over an ability releases movement without firing again")
	touch(0, true, at); touch(0, true, at, true)
	check(not main.world.dragging, "Canceled iOS touches cannot leave movement stuck")
	touch(0, true, at); main.pause_game()
	check(not main.world.dragging and main.world.drag_index == -1, "Pausing clears the owned finger")
	main.run.route = 1; main.run.cleared_stages = 1; main.run.cargo = {"ferrite": 1000, "crystal": 1000, "iridium": 1000, "cobalt": 1000}
	main.set_phase("hangar"); main.ui.select_hangar_tab("weapons")
	tap(main.ui.widgets.upgrade_side)
	check(main.run.side_level == 1, "Touch hangar purchase installs the actual side module once")
	var unspent: Dictionary = main.run.cargo.duplicate()
	var previous_weapon: String = main.run.weapon_id
	var previous_side: String = main.run.side_id
	tap(main.ui.widgets.switch_weapon)
	tap(main.ui.widgets.switch_side)
	check(main.run.weapon_id != previous_weapon and main.run.side_id != previous_side and main.run.cargo == unspent, "Dedicated weapon switches change the selected weapons without spending upgrade minerals")
	check(main.run.side_bank.has(previous_side), "Switching the side weapon keeps its installed tier in the bank")
	tap(main.ui.hangar_tabs.support)
	check(main.ui.hangar_pages.support.visible and not main.ui.hangar_pages.weapons.visible, "Touch changes equipment tabs without purchasing anything")
	main.ui.rebuild()
	check(main.ui.hangar_tab == "support" and main.ui.hangar_pages.support.visible, "A resize preserves the selected equipment tab")
	for size in [Vector2i(1280, 720), Vector2i(1280, 590), Vector2i(844, 390), Vector2i(667, 375), Vector2i(1024, 768)]:
		root.size = size
		await process_frame; await process_frame
		for phase in ["menu", "flight", "paused", "victory", "defeat", "game_over", "hangar", "stage_clear", "galaxy_clear", "story"]:
			main.run.stage = 9 if phase == "galaxy_clear" else 0
			main.set_phase(phase)
			if phase == "hangar":
				for tab in main.ui.hangar_pages:
					main.ui.select_hangar_tab(tab); check_buttons(main.ui, "%s %s %s" % [size, phase, tab])
			else: check_buttons(main.ui, "%s %s" % [size, phase])
		if main.ui.phone:
			main.run.missile_level = 1
			main.world.auto_fire = false
			main.set_phase("flight")
			var fire: Control = main.ui.widgets.fire_button
			var missile: Control = main.ui.widgets.missile_button
			check(fire.visible and missile.visible and not fire.get_global_rect().intersects(missile.get_global_rect())
				and not fire.get_global_rect().intersects(main.ui.widgets.nova_button.get_global_rect()),
				"%s manual firing controls have independent touch targets" % size)
			check_buttons(main.ui, "%s manual flight" % size)
			main.world.auto_fire = true
		main.set_phase("menu"); main.ui.show_settings(); check_buttons(main.ui, "%s settings" % size); main.ui.screens.settings.hide()
		main.set_phase("hangar"); main.ui.show_operations(main.run); check_buttons(main.ui,"%s Earth operations" % size); main.ui.screens.operations.hide()
		main.set_phase("menu"); main.ui.screens.help.show(); check_buttons(main.ui, "%s help" % size)
		main.ui.screens.help.hide(); main.ui.show_fleet(["kestrel", "relic_100"], 1); check_buttons(main.ui, "%s fleet" % size)
		main.ui.screens.fleet.hide(); main.ui.screens.confirm_new.show(); check_buttons(main.ui, "%s new-campaign confirmation" % size)
	main.queue_free(); await process_frame
	print("MOBILE/EQUIPMENT TESTS: %d passed, %d failed" % [passed, failed])
	call_deferred("finish")

func finish() -> void:
	quit(1 if failed > 0 else 0)
