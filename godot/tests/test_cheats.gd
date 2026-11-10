extends SceneTree

var passed: int = 0
var failed: int = 0

func check(ok: bool, message: String) -> void:
	if ok: passed += 1; print("PASS ", message)
	else: failed += 1; push_error("FAIL " + message)

func _initialize() -> void:
	call_deferred("tests")

func tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/cheats-protected"
	SaveStore.write("profile", {"sentinel": "untouched"}); SaveStore.write("active", {"sentinel": "protected active"})
	var protected_profile = FileAccess.get_file_as_bytes(SaveStore.folder().path_join("profile.sav"))
	var protected_active = FileAccess.get_file_as_bytes(SaveStore.folder().path_join("active.sav"))
	SaveStore.directory_override = "res://tests/.tmp/cheats-unit"
	SaveStore.write("profile", {}); SaveStore.write("testbench", {})
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main)
	await process_frame
	main.start_run()
	var bench = load("res://tests/fixtures/legacy_testbench.gd").new(); bench.main = main; root.add_child(bench)
	bench.open_panel()
	check(paused and bench.opened and bench.overlay.visible, "Opening the console freezes the complete game and shows the panel")
	bench.galaxy.value = 100; bench.stage.value = 10; bench.leg.select(2); bench.execute("flight")
	check(not paused and main.phase == "flight" and main.run.galaxy == 99 and main.run.stage == 9 and main.run.route == 2, "Jump enters the exact chosen galaxy/stage/leg within campaign bounds")
	var hull = main.run.hull; var shield = main.run.shield
	main.world.hurt(10000)
	check(main.run.hull == hull and main.run.shield == shield, "Default test invulnerability blocks real damage")
	bench.open_panel(); bench.execute("god")
	main.world.hurt(10)
	check(not bench.god_mode and main.run.shield < shield, "Turning invulnerability off restores actual damage")
	bench.execute("god"); bench.close_panel()
	bench.open_panel(); bench.select_tab("loadout")
	bench.ships.select(102); bench.refresh_weapon_access(); bench.weapons.select(Armory.ORDER.find("hybrid"))
	bench.power.value = 12; bench.speed.value = 7; bench.side.select(9); bench.missile.value = 2
	bench.execute("apply")
	check(main.run.ship_id == "relic_100" and main.run.weapon_id == "hybrid" and main.run.level == 12 and main.run.speed_level == 7, "Console equips a chosen reward hull and exact unique-weapon levels")
	check(main.run.side_id == "plasma" and main.run.side_level == 3 and main.run.missile_level == 2, "Side weapon and missile slot are independently configurable")
	bench.open_panel(); bench.ships.select(0); bench.refresh_weapon_access()
	check(bench.weapons.is_item_disabled(Armory.ORDER.find("hybrid")) and bench.weapons.selected != Armory.ORDER.find("hybrid"), "Original hulls keep their real unique-weapon restriction")
	bench.ships.select(3); bench.refresh_weapon_access(); bench.weapons.select(Armory.ORDER.find("hybrid")); bench.execute("max")
	check(main.run.level == Armory.MAX_POWER and main.run.speed_level == Armory.MAX_SPEED and main.run.missile_level == 3 and main.run.magnet_level == 5, "Max loadout applies real capped weapon and support levels")
	bench.open_panel(); var before = main.run.cargo.duplicate(); bench.execute("minerals")
	check(Catalog.MINERALS.keys().all(func(k): return main.run.cargo[k] == before[k] + 10000), "Resource cheat adds all four actual minerals")
	bench.execute("unlock")
	check(main.profile.ships.size() == 103 and SaveStore.read("profile").ships.size() == 103, "Fleet unlock affects only the separate test profile")
	bench.execute("intro")
	check(main.phase == "story" and main.story_kind == "intro" and main.story_index == 0 and main.run.galaxy == 0 and main.run.stage == 0 and not main.run.campaign_complete, "Introduction starts a fresh test campaign at its first real illustrated chapter")
	for i in 3: bench.execute("advance")
	check(main.phase == "flight", "Advancing the three real story chapters returns to flight")
	bench.open_panel(); bench.galaxy.value = 2; bench.stage.value = 4; bench.leg.select(0); bench.execute("transmission")
	check(main.phase == "story" and main.story_kind == "transmission" and main.run.galaxy == 1 and main.ui.widgets.story_title.text.contains("PULSAR"), "Selected galaxy opens its actual transmission and region warning")
	bench.execute("advance"); check(main.phase == "hangar", "Transmission continues into the actual maintenance hangar")
	bench.execute("advance"); check(main.phase == "flight", "Maintenance continues into the real selected flight")
	bench.open_panel(); bench.execute("boss")
	check(main.world.boss_spawned and not main.world.get_boss().is_empty(), "Spawn boss uses the actual selected stage encounter")
	bench.execute("advance")
	check(main.phase == "boss_exit" and not main.world.escape_actor.is_empty(), "Boss defeat exercises its real escape rather than faking a result screen")
	bench.execute("advance"); check(main.phase == "stage_clear", "Escape completes into the real stage-clear screen")
	bench.execute("advance"); check(main.run.stage == 4 and main.phase == "flight", "Stage-clear continues through the real controller")
	bench.open_panel(); bench.galaxy.value = 3; bench.execute("galaxy_end")
	check(main.phase == "galaxy_clear" and main.run.stage == 9 and main.run.stage_resolved, "Galaxy-end cheat reaches the actual ship reward choice")
	main.next_galaxy("reward")
	check(main.run.in_belt and main.run.ship_id == "relic_003", "Reward selection equips its real hull and begins the unarmed belt")
	bench.execute("advance"); bench.execute("advance")
	check(main.phase == "story" and main.run.galaxy == 3 and not main.run.in_belt, "Skipping the belt reaches next-galaxy story through normal progression")
	bench.execute("advance"); check(main.phase == "hangar", "Belt exit story opens the real repair hangar")
	bench.open_panel(); bench.execute("ending")
	check(main.phase == "story" and main.story_kind == "ending" and main.run.campaign_complete and main.run.galaxy == 99 and main.run.stage == 9, "Ending cheat reaches the genuine final campaign result")
	bench.open_panel(); bench.galaxy.value = 100; bench.execute("belt")
	check(main.phase == "story" and main.story_kind == "ending" and not main.run.in_belt, "Last galaxy cannot create an invalid 101st-galaxy belt")
	bench.open_panel(); bench.execute("heal")
	check(main.run.hull == main.run.max_hull() and main.run.shield == main.run.max_shield() and main.run.kits == 4, "Refill resets real hull/shield/repair supplies")
	bench.close_panel()
	var key = InputEventKey.new(); key.physical_keycode = KEY_F2; key.pressed = true
	root.push_input(key, true)
	check(bench.opened and paused, "F2 opens the console even from the final result")
	root.push_input(key, true); check(not bench.opened and not paused, "F2 closes the console without leaving the game tree paused")
	for size in [Vector2i(1280, 720), Vector2i(1280, 590), Vector2i(844, 390), Vector2i(667, 375)]:
		root.size = size; await process_frame; await process_frame
		bench.open_panel()
		for tab in ["jump", "loadout", "story", "save"]:
			bench.select_tab(tab)
			var safe = Rect2(bench.root.position - Vector2.ONE, bench.root.size * bench.root.scale + Vector2.ONE * 2)
			var valid = true
			for node in bench.root.find_children("*", "Button", true, false):
				if node.is_visible_in_tree(): valid = valid and safe.encloses(node.get_global_rect()) and node.size.y >= 56
			check(valid, "Test console buttons fit %s / %s" % [size, tab])
		bench.close_panel()
	check(FileAccess.get_file_as_bytes("res://tests/.tmp/cheats-protected/profile.sav") == protected_profile and FileAccess.get_file_as_bytes("res://tests/.tmp/cheats-protected/active.sav") == protected_active, "All cheat actions leave the independent protected campaign files byte-for-byte untouched")
	bench.queue_free(); main.queue_free(); await process_frame
	Catalog.ship_cache.clear()
	print("CHEAT TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
