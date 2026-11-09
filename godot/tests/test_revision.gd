extends SceneTree

var passed: int = 0
var failed: int = 0

func check(ok: bool, message: String) -> void:
	if ok: passed += 1; print("PASS ", message)
	else: failed += 1; push_error("FAIL " + message)

func _initialize() -> void:
	call_deferred("tests")

func rich(state: RunState) -> void:
	for key in Catalog.MINERALS: state.cargo[key] = 1000000

func tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/revision"
	SaveStore.write("profile", {})
	var state = RunState.create()
	check(Catalog.MINERALS.has("cobalt") and state.cargo.cobalt == 0, "Fourth mineral is present but not freely awarded")
	state.hull -= 30; state.cargo = Catalog.inventory()
	var before = state.serialize()
	check(state.use_kit() == 0 and state.serialize() == before, "Field repair cannot heal or consume a kit without minerals")
	rich(state); before = state.cargo.duplicate(); var hull_before = state.hull
	check(state.use_kit() > 0 and state.hull - hull_before <= 30 and state.cargo.ferrite < before.ferrite and state.cargo.crystal < before.crystal, "Field repair charges ferrite and crystal for a limited heal")
	state.shield = 0; state.hull = state.max_hull(); state.take_damage(40)
	check(state.weapon_fault == 1 and state.level == 1, "Heavy hull damage causes a fault while preserving purchased levels")
	var fault_damage = state.weapon_stats().damage
	check(state.repair() and state.weapon_fault == 0 and state.weapon_stats().damage > fault_damage, "Paid hangar repair restores faulted weapon output")
	state.shield = 0; before = state.cargo.duplicate()
	check(state.recharge() and state.shield == state.max_shield() and state.cargo.crystal < before.crystal, "Full shield recharge consumes crystal")
	state.cleared_stages = 1000; rich(state)
	for id in Armory.ORDER:
		state.weapon_id = id; state.level = 1; state.speed_level = 1
		var base = state.weapon_stats()
		state.upgrade_weapon(); var power = state.weapon_stats()
		check(power.damage > base.damage and power.interval == base.interval, id + " power increases damage independently")
		state.upgrade_speed(); var speed = state.weapon_stats()
		check(speed.interval < power.interval and speed.damage == power.damage, id + " speed changes interval independently")
		while state.level < Armory.MAX_POWER: state.upgrade_weapon()
		while state.speed_level < Armory.MAX_SPEED: state.upgrade_speed()
		check(not state.upgrade_weapon() and not state.upgrade_speed() and state.weapon_stats().rays == (3 if id == "hybrid" else 4), id + " enforces research caps and the scout late-game direction limit")
	state = RunState.create("relic_001"); rich(state); state.cleared_stages = 100
	state.weapon_id = "hybrid"; state.level = 12; state.speed_level = 8
	state.switch_weapon()
	for i in 5: state.switch_weapon()
	check(state.weapon_id == "hybrid" and state.level == 12 and state.speed_level == 8, "Unique ship weapon power and speed survive a full weapon cycle")
	state.equip_ship("relic_002")
	check(state.level == 12 and state.speed_level == 8, "A newly acquired hull calibrates its unique core to existing weapon research")
	state.equip_ship("relic_001")
	check(state.level == 12 and state.speed_level == 8, "Returning to the original unique hull restores its upgrades")
	check(RunState.restore(state.serialize()).serialize() == state.serialize(), "Per-hull weapon bank survives save and restore")
	var world = FlightWorld.new(); root.add_child(world); world.begin(state)
	world.entities.clear(); world.spawn_timer = 100; world.drone_timer = 100
	world.invulnerable = 0; state.shield = 0; world.tick(1.0)
	check(state.shield <= 1.11, "Passive shield regeneration is slow and cannot fully refill the shield")
	state.in_belt = true; world.reset_field(); world.active = true
	world.fire_weapon(); world.fire_side_weapons(); world.fire_missiles(); world.nova()
	check(world.shots.is_empty() and world.missiles.is_empty() and world.shock < 0, "Belt hard-locks all weapons and Nova")
	world.spawn_belt_wall()
	check(world.entities.size() >= 2, "Belt creates actual obstacle walls with a safe passage")
	world.start_drag(0, world.player); world.drag_current += Vector2(150, 0)
	world.tick(0.016)
	check(world.velocity.length() > 0 and world.velocity.length() < state.ship().speed * 0.2, "Ship begins moving with bounded acceleration")
	var snap = world.snapshot(); world.restore(state, snap)
	check(world.velocity == snap.velocity, "Acceleration velocity persists across save and restore")
	state.in_belt = false; world.begin(state); world.entities.clear()
	for i in AsteroidCatalog.SPECIAL.size(): world.spawn_asteroid(700 + i * 130, {"special": i})
	check(world.entities.size() == AsteroidCatalog.SPECIAL.size() and world.entities.all(func(e): return e.get("special", -1) >= 0), "All researched named asteroid encounters are spawnable")
	var special = world.entities[0]; world.destroy(special)
	check(state.discoveries.has("bennu") and world.minerals.any(func(m): return m.type == "cobalt" and m.value >= 4), "Named asteroid destruction creates its distinct rare bonus")
	world.entities.clear(); world.hazards.clear(); world.spawn_hazard()
	world.hazards[0].p.y = world.player.y
	var hull = state.hull; var shield = state.shield
	world.tick_hazards(0.5)
	check(state.hull == hull and state.shield == shield, "Fast debris gives a warning before becoming hazardous")
	world.hazards[0].warning = 0; world.hazards[0].p = world.player + Vector2(80, 0); world.invulnerable = 0
	world.tick_hazards(0.2)
	check(state.hull < hull or state.shield < shield, "Swept hazard collision hits even when a fast object crosses between frames")
	state = RunState.create(); state.weapon_id = "microwave"; world.begin(state)
	world.entities.clear(); world.spawn_timer = 100; world.drone_timer = 100; world.fire_timer = 100
	for x in [420, 470, 520]:
		world.spawn_asteroid(x, {"r": 14, "y": world.player.y + 35})
		world.entities[-1].hp = 200; world.entities[-1].v = Vector2.ZERO
	world.fire_weapon(); world.tick(0.25)
	check(world.entities.all(func(e): return e.hp < 200), "Expanding Microwave front hits off-axis targets with finite piercing")
	state.weapon_id = "magma"; world.entities.clear(); world.shots.clear()
	for offset in [Vector2(430, 0), Vector2(440, 55)]:
		world.spawn_asteroid(offset.x, {"r": 14, "y": world.player.y + offset.y})
		world.entities[-1].hp = 200; world.entities[-1].v = Vector2.ZERO
	world.fire_weapon(); world.tick(0.2)
	check(world.entities[0].hp < 180 and world.entities[1].hp < 200, "Magma impact damages the primary target and nearby hull through splash")
	world.queue_free()
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main); await process_frame
	main.start_run()
	check(main.phase == "story" and main.ui.widgets.story_art.texture != null and not main.world.active, "New campaigns begin with an illustrated, paused prologue")
	main._on_action("story_next", ""); main._on_action("story_next", "")
	check(main.story_index == 2 and main.phase == "story", "Prologue presents all three written illustrated chapters")
	main._on_action("story_next", "")
	check(main.phase == "flight" and main.world.active, "Final prologue chapter enters real flight")
	main.world.invulnerable = 0; main.pause_game(); main.resume_game()
	check(main.world.invulnerable == 0, "Pause cycling cannot grant invulnerability")
	main.run.hull -= 20; main.run.shield = 0
	main._on_route_finished()
	check(main.run.shield == 0 and main.run.hull == main.run.max_hull() - 20, "Maintenance arrival does not grant free shield or hull repairs")
	main.set_phase("flight"); var kits = main.run.kits; hull = main.run.hull
	main._on_victory()
	check(main.run.hull == hull and main.run.kits == kits and main.run.shield == 0, "Boss rewards do not grant free healing or repair kits")
	main._on_action("menu", ""); var saved = SaveStore.read("active")
	main._on_action("story_replay", ""); main.save_game()
	check(SaveStore.read("active") == saved, "Replaying the introduction cannot overwrite the campaign save")
	main._on_action("story_skip", "")
	check(main.phase == "menu", "Replayed story returns to the menu")
	main.queue_free(); await process_frame
	Catalog.ship_cache.clear()
	print("REVISION TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
