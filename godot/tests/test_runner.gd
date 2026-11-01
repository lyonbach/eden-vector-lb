extends SceneTree

var passed: int = 0
var failed: int = 0

func check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("PASS ", message)
	else:
		failed += 1
		push_error("FAIL " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/unit"
	SaveStore.write("profile", {})
	for id in Catalog.SHIPS:
		var ship = RunState.create(id)
		check(ship.hull == ship.ship().hull and ship.shield == ship.max_shield(), "Ship initial health: " + id)
		check(RunState.restore(ship.serialize()).serialize() == ship.serialize(), "Save round trip: " + id)
	var state = RunState.create()
	state.cargo = {"ferrite": 0, "crystal": 0, "iridium": 0}
	var before = state.serialize()
	check(not state.upgrade_weapon() and state.serialize() == before, "Unaffordable upgrade is atomic")
	state = RunState.create("ravager")
	var balance = state.cargo.duplicate()
	state.switch_weapon()
	check(state.level == 1 and state.cargo == balance, "Free starting level cannot be recycled")
	state.cargo = {"ferrite": 1000, "crystal": 1000, "iridium": 1000, "cobalt": 1000}
	check(state.upgrade_weapon() and state.level == 2, "Laser reaches level II normally")
	check(not state.upgrade_weapon() and state.level == 2, "Laser III requires completed stages")
	state.cleared_stages = 4
	check(state.upgrade_weapon() and state.weapon_stats().rays == 1, "Early power upgrades remain a single ray")
	state.level = 10; state.cleared_stages = 1000
	state.cargo = {"ferrite": 10000, "crystal": 10000, "iridium": 10000, "cobalt": 10000}
	check(state.upgrade_weapon() and state.weapon_stats().rays == 2, "Second ray unlocks at power 11")
	state.level = 22
	check(state.upgrade_weapon() and state.weapon_stats().rays == 3, "Third ray waits until power 23")
	state.level = Armory.MAX_POWER
	check(not state.upgrade_weapon(), "Weapon maximum of 30 power levels enforced")
	state = RunState.create()
	state.cargo = {"ferrite": 100, "crystal": 100, "iridium": 100}
	state.upgrade_weapon()
	var paid = state.spent.duplicate()
	var refund = state.switch_weapon()
	check(refund.ferrite == 0 and state.weapon_bank.has("pulse"), "Changing weapons preserves paid investment without creating a refund")
	balance = state.cargo.duplicate(); state.switch_weapon(); state.switch_weapon()
	check(balance == state.cargo, "Repeated weapon switching cannot create resources")
	state = RunState.create()
	var shield_before = state.shield
	check(not state.take_damage(shield_before + 10) and state.shield == 0 and state.hull == 80, "Reduced shield absorbs damage before hull")
	state.cargo = {"ferrite": 100, "crystal": 100, "iridium": 100, "cobalt": 0}
	check(state.use_kit() == 10 and state.hull == 90 and state.kits == 0, "Mineral-consuming field repair caps at maximum hull")
	check(state.use_kit() == 0 and state.kits == 0, "Repair cannot consume supplies on a healthy ship")
	state.cargo = {"ferrite": 100, "crystal": 100, "iridium": 100}
	check(state.upgrade_missile() and state.missile_level == 1 and state.cargo.iridium == 96, "Missile installation uses ferrite and iridium")
	state.collect("iridium", 3)
	check(state.cargo.iridium == 99 and state.mined == 3, "Mineral collection updates inventory")
	check(SaveStore.write("roundtrip", {"run": state.serialize(), "position": Vector2(400, 300)}), "Atomic native save writes")
	var restored = SaveStore.read("roundtrip")
	check(restored.position == Vector2(400, 300) and restored.run == state.serialize(), "Native save retains vectors and state")
	check(RunState.restore({}) == null, "Invalid save state rejected")
	# Exercise the actual swept projectile logic with aligned targets and a saved bolt.
	var arena = FlightWorld.new()
	root.add_child(arena)
	var laser_state = RunState.create()
	laser_state.weapon_id = "laser"
	arena.begin(laser_state)
	arena.entities.clear()
	arena.spawn_timer = 100; arena.drone_timer = 100; arena.fire_timer = 100
	for x in [500, 620, 740]:
		arena.spawn_asteroid(x, {"r": 20, "y": arena.player.y, "ore": "ferrite"})
		arena.entities[-1].hp = 200.0; arena.entities[-1].v = Vector2.ZERO
	arena.fire_weapon()
	arena.tick(0.05); arena.tick(0.05)
	check(arena.entities[0].hp == 180 and arena.entities[1].hp == 200, "Fast laser bolts hit the first target without skipping")
	SaveStore.write("laser", {"run": laser_state.serialize(), "world": arena.snapshot()})
	var bolt_save = SaveStore.read("laser")
	arena.restore(RunState.restore(bolt_save.run), bolt_save.world)
	arena.active = true
	arena.tick(0.05); arena.tick(0.05)
	check(arena.entities[0].hp == 180, "Restored long bolt cannot damage the same target twice")
	check(arena.entities[1].hp == 180 and arena.entities[2].hp == 200, "Level I laser pierces exactly two targets")
	arena.queue_free()
	# Run the real scene and exercise controller transitions, not a second implementation.
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.start_run(); main.finish_story()
	check(main.phase == "flight" and main.world.active, "Native scene starts an actual flight")
	main.world.entities.clear(); main.world.hazards.clear(); main.world.enemy_shots.clear()
	main.run.route_time = main.run.route_spec().duration
	main.world.tick(0.016)
	check(main.phase == "hangar" and main.run.route == 1, "Route completion opens the first hangar")
	main.run.cargo = {"ferrite": 200, "crystal": 100, "iridium": 50, "cobalt": 0}
	main.purchase("upgrade_missile")
	check(main.run.missile_level == 1, "Hangar controller installs missile module")
	main._on_action("depart", "")
	main.world.missile_timer = 0
	main.world.spawn_drone()
	main.world.entities[-1].p = Vector2(700, 400)
	main.world.tick(0.016)
	check(main.world.missiles.size() > 0, "Missiles acquire a live target in flight")
	var old_target = main.world.missiles[0].target
	for entity in main.world.entities:
		if entity.id == old_target: entity.dead = true
	main.world.spawn_drone(); main.world.entities[-1].p = Vector2(650, 330)
	var replacement = main.world.entities[-1].id
	main.world.tick(0.016)
	check(main.world.missiles[0].target == replacement, "Homing missile reacquires a target when its first target is destroyed")
	main.pause_game(); main.save_game()
	var score = main.run.score
	check(main.load_game() and main.phase == "paused" and main.run.score == score and main.world.missiles.size() > 0, "In-flight save restores active missiles without resetting the run")
	main.resume_game()
	main.world.entities.clear(); main.world.hazards.clear(); main.world.enemy_shots.clear()
	main.run.route_time = main.run.route_spec().duration
	main.world.tick(0.016)
	check(main.phase == "hangar" and main.run.route == 2, "Second sector opens the next safe stop")
	main._on_action("depart", "")
	main.world.entities.clear(); main.world.hazards.clear(); main.world.enemy_shots.clear()
	main.run.route_time = main.run.route_spec().duration
	main.world.tick(0.016)
	check(main.phase == "hangar" and main.run.route == 3, "Third flight opens the third maintenance stop")
	main._on_action("depart", "")
	main.world.entities.clear(); main.world.hazards.clear(); main.world.enemy_shots.clear()
	main.run.route_time = main.run.route_spec().duration
	main.world.tick(0.016)
	check(main.world.boss_spawned and not main.world.get_boss().is_empty(), "Boss arrives after the third maintenance stop")
	main.world.hit(main.world.get_boss(), 10000)
	check(main.phase == "boss_exit" and main.run.stage_resolved, "Defeating an early stage boss starts its escape")
	main.finish_boss_exit()
	check(main.phase == "stage_clear" and main.profile.stages > 0, "Early boss victory records a stage without ending the campaign")
	main.start_run(); main.finish_story()
	main.world.invulnerable = 0
	main.world.hurt(10000)
	check(main.phase == "defeat", "Destroyed ship opens defeat screen")
	main._on_action("retry", "")
	check(main.phase == "flight" and main.run.hull > 0, "Replacement buys a new ship for the current flight")
	main.queue_free()
	await process_frame
	print("NATIVE TESTS: %d passed, %d failed" % [passed, failed])
	call_deferred("finish")

func finish() -> void:
	quit(1 if failed > 0 else 0)
