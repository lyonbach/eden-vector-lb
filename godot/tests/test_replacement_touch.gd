extends SceneTree

var passed: int = 0
var failed: int = 0

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else: failed += 1; push_error("FAIL " + label)

func _initialize() -> void:
	call_deferred("tests")

func touch(index: int, pressed: bool, at: Vector2, canceled: bool = false) -> void:
	var event = InputEventScreenTouch.new()
	event.index = index; event.pressed = pressed; event.position = at; event.canceled = canceled
	root.push_input(event, true)

func drag(index: int, at: Vector2, relative: Vector2) -> void:
	var event = InputEventScreenDrag.new()
	event.index = index; event.position = at; event.relative = relative
	root.push_input(event, true)

func point(control: Control) -> Vector2:
	return control.get_global_transform_with_canvas() * (control.size * 0.5)

func tap(control: Control, index: int = 0) -> void:
	var at = point(control)
	touch(index, true, at); touch(index, false, at)

func tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/replacement-touch"
	for slot in ["preferences", "profile", "active", "manual", "checkpoint"]: SaveStore.write(slot, {})
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main)
	await process_frame; await process_frame
	main.start_run(); main.finish_story()
	var owned: Array = ["kestrel", "aegis", "ravager"]
	for galaxy in 100: owned.append(Campaign.reward_id(galaxy))
	main.profile.ships = owned
	for size in [Vector2i(1280, 590), Vector2i(844, 390)]:
		root.size = size; await process_frame; await process_frame
		for locale in Loc.LANGUAGES:
			Loc.configure(locale); main.ui.rebuild()
			main.run = RunState.create(); main.run.hull = 0; main.run.credits = 2
			main.run.cargo.ferrite = 100; main.set_phase("defeat")
			var before = main.run.serialize()
			tap(main.ui.widgets.loss_ship)
			check(main.ui.screens.fleet.visible and main.replacement_fleet, "Touch opens replacement fleet: %s/%s" % [size, locale])
			check(main.ui.root.get_child(main.ui.root.get_child_count()-1) == main.ui.screens.fleet, "Fleet covers the loss dialog: " + locale)
			tap(main.ui.widgets.fleet_next)
			check(main.fleet_index == 1, "Native touch browses a different ship: " + locale)
			tap(main.ui.widgets.fleet_close)
			check(not main.ui.screens.fleet.visible and main.ui.replacement_ship_id() == "kestrel" and main.run.serialize() == before, "Close cancels browsing without charging: " + locale)
			tap(main.ui.widgets.loss_ship)
			tap(main.ui.widgets.fleet_previous)
			check(main.fleet_index == 102, "All 103 owned ships are reachable with wraparound: " + locale)
			tap(main.ui.widgets.fleet_select)
			check(not main.ui.screens.fleet.visible and main.ui.replacement_ship_id() == "relic_100" and main.run.serialize() == before, "Touch selects the last ship without charging yet: " + locale)
			main.ui.rebuild()
			check(main.ui.replacement_ship_id() == "relic_100" and main.ui.widgets.loss_ship.text.contains(Catalog.ship_spec("relic_100").title), "Resize preserves the pending ship choice: " + locale)
			tap(main.ui.widgets.loss_ship)
			tap(main.ui.widgets.fleet_next)
			tap(main.ui.widgets.fleet_select)
			var purchase_at = point(main.ui.widgets.replacement)
			touch(0, true, purchase_at); touch(0, false, purchase_at, true)
			check(main.run.serialize() == before and main.phase == "defeat", "A cancelled purchase does not spend credits: " + locale)
			tap(main.ui.widgets.replacement)
			check(main.phase == "flight" and main.run.ship_id == "kestrel" and main.run.credits == 1 and main.run.cargo.ferrite == 75, "Native replacement purchase charges once and resumes flight: " + locale)
			check(not main.buy_replacement() and main.run.credits == 1, "Repeated purchase cannot charge twice: " + locale)
			var at = root.get_visible_rect().size * Vector2(0.45, 0.55)
			touch(0, true, at); drag(0, at + Vector2(50, -25), Vector2(50, -25))
			check(main.world.dragging and main.world.drag_current == at + Vector2(50, -25), "Very first movement works after replacement with the same finger index: " + locale)
			touch(0, false, at + Vector2(50, -25))
			main.run.hull = 0; main.run.credits = 0; main.set_phase("game_over")
			tap(main.ui.widgets.loss_ship); tap(main.ui.widgets.replacement)
			check(main.phase == "game_over" and not main.ui.screens.fleet.visible and main.run.credits == 0, "Zero-credit Game Over cannot open fleet or buy: " + locale)
	Loc.configure("tr"); main.ui.rebuild(); main.start_run()
	# Leave the intro through the actual native button, not a direct phase call.
	var skip: Button
	for node in main.ui.screens.story.find_children("*", "Button", true, false):
		if node.text == "ATLA": skip = node
	check(skip != null, "Story skip button exists")
	if skip != null: tap(skip)
	var at = root.get_visible_rect().size * Vector2(0.4, 0.6)
	touch(0, true, at); drag(0, at + Vector2(40, 20), Vector2(40, 20))
	check(main.phase == "flight" and main.world.dragging and main.world.drag_current == at + Vector2(40, 20), "First touch works immediately after leaving the story")
	touch(0, false, at + Vector2(40, 20))
	# Reproduce an initial press lost during activation/focus: no lift required.
	drag(0, at + Vector2(30, 10), Vector2(30, 10))
	check(main.world.dragging and main.world.drag_start == at and main.world.drag_current == at + Vector2(30, 10), "First motion recovers a missing initial press immediately")
	var previous_position = main.world.player
	main.world.tick(0.1)
	check(main.world.player.distance_to(previous_position) > 0, "Recovered initial motion actually moves the ship")
	drag(1, at + Vector2(80, 80), Vector2(20, 20))
	check(main.world.drag_index == 0 and main.world.drag_current == at + Vector2(30, 10), "A second finger cannot steal the pilot")
	touch(0, false, at)
	var nova = main.ui.widgets.nova_button
	var novas = main.run.novas
	touch(0, true, point(nova)); drag(0, at, at-point(nova)); touch(0, false, at)
	check(not main.world.dragging and main.run.novas == novas, "Dragging out of an ability cancels it without moving the ship")
	touch(0, true, at); tap(nova, 1)
	check(main.world.drag_index == 0 and main.run.novas == novas-1, "GUI release preserves simultaneous pilot and ability touches")
	touch(0, false, at)
	main.pause_game(); touch(0, true, Vector2(8, root.get_visible_rect().size.y*0.5)); main.resume_game()
	drag(0, at + Vector2(10, -10), Vector2(10, -10))
	check(main.world.dragging, "A held movement finger recovers after pause")
	touch(0, false, at)
	main.run.hull = 0; main.run.credits = 1; main.set_phase("defeat")
	tap(main.ui.widgets.loss_ship); tap(main.ui.widgets.fleet_next)
	var escape = InputEventKey.new(); escape.physical_keycode = KEY_ESCAPE; escape.pressed = true
	root.push_input(escape, true)
	check(not main.ui.screens.fleet.visible and main.phase == "defeat" and main.run.credits == 1, "Escape cancels the replacement fleet without charging")
	main.set_phase("menu"); main._on_action("start", ""); main._on_action("fleet", "")
	tap(main.ui.widgets.fleet_next); tap(main.ui.widgets.fleet_select)
	check(main.selected_ship == "aegis" and not main.ui.screens.fleet.visible, "The menu fleet still selects the starting ship")
	main.queue_free(); await process_frame
	print("REPLACEMENT/INITIAL TOUCH TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
