extends SceneTree

var passed = 0
var failed = 0

func check(ok: bool, message: String) -> void:
	if ok: passed += 1; print("PASS ", message)
	else: failed += 1; push_error("FAIL " + message)

func _initialize() -> void:
	call_deferred("tests")

func rich(state) -> void:
	for key in Catalog.MINERALS: state.cargo[key] = 1000

func quiet(world) -> void:
	world.entities.clear(); world.shots.clear(); world.enemy_shots.clear(); world.hazards.clear()
	world.spawn_timer = 100; world.drone_timer = 100; world.fire_timer = 100; world.hazard_timer = 100

func tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/revision07"
	for slot in ["profile", "active", "manual", "checkpoint"]: SaveStore.write(slot, {})
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main); await process_frame
	main.start_run(); check(SaveStore.read("active").phase == "story", "A new session preserves its illustrated intro immediately")
	main.finish_story()
	check(not main.manual_save() and SaveStore.read("manual").is_empty(), "Manual campaign save is unavailable during flight")
	main.run.route = 1; main.set_phase("hangar"); main.run.credits = 2; rich(main.run)
	check(main.manual_save(), "A maintenance transition creates an explicit campaign save")
	var manual = SaveStore.read("manual")
	main.run.credits = 1; main.run.cargo.ferrite = 500; main._on_action("depart", ""); main.save_game(true)
	check(SaveStore.read("manual") == manual, "Automatic session updates and old checkpoint flags cannot overwrite the manual save")
	main.world.invulnerable = 0; main.world.hurt(100000)
	check(main.phase == "defeat" and main.run.credits == 1 and main.run.deaths == 1, "A lethal hit preserves the credit until replacement is purchased")
	main._on_defeat(); check(main.run.deaths == 1, "Duplicate defeat callbacks cannot charge another death")
	var dead_save = SaveStore.read("active")
	check(main.load_game() and main.phase == "defeat" and main.run.hull == 0, "Reopening the active session retains the loss screen")
	check(main.buy_replacement() and main.phase == "flight" and main.run.credits == 0 and main.run.route == 1 and main.run.cargo.ferrite == 375, "Replacement charges exactly one credit and 25% cargo, restarting only the failed flight")
	var before = main.run.serialize()
	check(not main.buy_replacement() and main.run.serialize() == before, "Double-clicking replacement cannot buy a second ship")
	main.world.invulnerable = 0; main.world.hurt(100000)
	check(main.phase == "game_over" and main.ui.widgets.replacement.disabled, "Losing the final replacement produces Game Over")
	check(main.load_game() and main.phase == "game_over" and not main.buy_replacement(), "Active-session reload cannot bypass Game Over")
	check(main.load_manual() and main.phase == "hangar" and main.run.credits == 2 and main.run.cargo.ferrite == 1000, "Loading the explicit save restores its resources, credits and exact transition")
	SaveStore.write("manual", {})
	var old = manual.duplicate(true); old.run.schema = 3; old.run.erase("credits"); SaveStore.write("checkpoint", old)
	check(main.has_manual_save() and main.load_manual() and main.run.credits == 3, "Existing 0.6 checkpoints remain available with default replacement credits")
	var state = RunState.create(); state.hull = 0; state.credits = 1; rich(state); before = state.serialize()
	check(not state.buy_replacement("relic_100", ["kestrel"]) and state.serialize() == before, "Buying an unowned replacement is atomic and cannot spend credits")
	main.start_run(); main.finish_story(); main.run.stage = 9; main.set_phase("flight"); var credits = main.run.credits
	main._on_victory(); main._on_victory()
	check(main.run.credits == credits + 1, "Galaxy completion replenishes one credit only once")
	var world = main.world
	state = RunState.create(); state.route = 1; state.stage = 1; world.begin(state); quiet(world)
	world.player = world.mission.p; world.tick_mission(0.01)
	check(world.mission.done and state.credits == 4 and state.cargo.ferrite > 0, "Approaching a rescue capsule awards minerals and one replacement credit")
	world.reset_field(); world.player = world.mission.p; world.tick_mission(0.01)
	check(state.credits == 4, "Restarting a rescue flight cannot farm the mission reward")
	state.galaxy = 1; state.stage = 2; world.begin(state); quiet(world); world.player = world.mission.p
	world.tick_mission(3); check(not world.mission.done, "Relay needs sustained proximity rather than a single touch")
	world.tick_mission(1.01); check(world.mission.done, "Holding the relay zone for four seconds completes its objective")
	state.stage = 4; world.begin(state); quiet(world); world.mission.hp = 1
	world.spawn_asteroid(world.mission.p.x, {"y": world.mission.p.y, "r": 40}); world.tick_mission(0.1)
	check(world.mission.failed and not world.mission.done and not state.mission_records.has("1:4"), "An undefended convoy can be destroyed without receiving its reward")
	world.reset_field(); quiet(world); state.route_time = state.route_spec().duration - 1; world.tick_mission(0.01)
	check(world.mission.done and state.mission_records.has("1:4"), "A surviving convoy earns its completion at the flight end")
	state.galaxy = 5; state.stage = 2; world.begin(state); quiet(world)
	world.loot(Vector2(800,400), "cobalt", 3); var original_value = world.minerals[-1].value
	world.spawn_drone("scavenger"); var thief = world.entities[-1]; thief.p = world.minerals[-1].p
	world.scavenge(thief, 0.01); world.minerals.clear(); world.destroy(thief)
	check(world.minerals.any(func(m): return m.type == "cobalt" and m.value == original_value), "Recovering stolen ore preserves its value without multiplying galaxy yield again")
	var snapshot = world.snapshot(); world.restore(state, snapshot)
	check(world.mission == snapshot.mission and RunState.restore(state.serialize()).mission_records == state.mission_records, "Mission state and one-time rewards survive saving")
	state = RunState.create(); state.in_belt = true; world.begin(state); quiet(world); world.spawn_belt_wall()
	var xs = {}; var rs = {}; var speeds = {}
	for e in world.entities: xs[e.p.x] = true; rs[e.r] = true; speeds[e.v.x] = true
	check(xs.size()>3 and rs.size()>3 and speeds.size()==1, "Belt rocks vary in position and size while one wave preserves its safe corridor")
	var first_speed=world.entities[0].v.x
	world.entities.clear();world.spawn_belt_wall()
	check(not is_equal_approx(world.entities[0].v.x,first_speed), "Successive belt waves vary their velocity without internal overtaking")
	quiet(world); world.spawn_asteroid(world.player.x + 100, {"y": world.player.y, "r": 45}); world.entities[-1].v = Vector2(-1200, 0)
	world.invulnerable = 0; state.shield = 0; var hull = state.hull; world.tick(0.15)
	check(state.hull < hull and world.entities.is_empty(), "Swept belt collision damages the hull and destroys the colliding rock")
	world.spawn_asteroid(world.player.x, {"y": world.player.y, "r": 45}); world.entities[-1].v = Vector2.ZERO
	world.invulnerable = 0; state.hull = 1; main.run = state; main.set_phase("flight"); world.tick(0.01)
	check(state.hull == 0 and main.phase == "defeat", "Belt impacts can actually destroy the player ship")
	state = RunState.create("relic_001"); rich(state); before = state.serialize()
	check(not state.toggle_mod() and state.serialize() == before, "Weapon modules cannot be purchased before three stages")
	state.cleared_stages = 3
	for id in Armory.ORDER:
		state.weapon_id = id
		var base = state.weapon_stats(); var cargo = state.cargo.duplicate()
		check(state.toggle_mod() and state.mod_active() and state.cargo != cargo, id + " module installs by paying its mineral combination")
		var modded = state.weapon_stats(); cargo = state.cargo.duplicate()
		check(state.toggle_mod() and not state.mod_active() and state.toggle_mod() and state.cargo == cargo, id + " module can be toggled without losing its investment")
		if id == "laser": check(modded.damage > base.damage and modded.interval > base.interval and modded.pierce == base.pierce + 1, "Charge laser trades cadence for damage and piercing")
		if id == "microwave": check(modded.rays == 1 and modded.damage > base.damage, "Focused Microwave concentrates its damage into one direction")
	check(RunState.restore(state.serialize()).weapon_mods == state.weapon_mods, "Purchased module access survives saves")
	state.weapon_id = "pulse"; state.in_belt = false; state.route = 0; world.begin(state); quiet(world)
	for x in [700, 780]:
		world.spawn_asteroid(x, {"y": 400, "r": 14}); world.entities[-1].hp = 1000; world.entities[-1].v = Vector2.ZERO
	var primary = world.entities[0]; var secondary = world.entities[1]
	var shot = {"kind": "pulse", "p": primary.p, "previous": primary.p, "v": Vector2(1150,0), "damage": 100.0, "remaining": 1, "source": "", "hits": [primary.id], "travel": 0.0, "previous_travel": 0.0, "life": 1.0, "dead": false, "width": 3.0, "length": 20.0}
	world.apply_mod_hit(shot, primary); world.tick(0.08)
	check(secondary.hp == 955, "A ricochet physically reaches a second target for 45% damage")
	state.weapon_id = "plasma"; world.shots.clear(); shot.kind = "plasma"; world.apply_mod_hit(shot, primary)
	check(secondary.hp == 920, "Plasma chaining applies 35% damage to a nearby secondary target")
	state.weapon_id = "magma"; shot.kind = "magma"; world.apply_mod_hit(shot, primary); world.tick_player_mines(0.4)
	check(primary.hp == 960 and world.player_mines.is_empty(), "Magma's proximity mine arms and deals its capped secondary damage")
	var positions = []; var signatures = []
	for galaxy in 5:
		state.galaxy = galaxy; state.stage = 8; world.begin(state); quiet(world); world.spawn_boss()
		var boss = world.get_boss(); boss.p = Vector2(1100,450); boss.age = 6.2
		world.move_boss(boss, 0.2); positions.append(boss.p)
		world.enemy_shots.clear(); world.enemy_attack(boss)
		signatures.append(str(world.enemy_shots.map(func(s): return s.v)) + str(world.hazards.size()))
	check(positions[0] != positions[1] and positions[1] != positions[2] and positions[2] != positions[3] and positions[3] != positions[4], "Five boss classes use distinct movement paths")
	check(signatures[0] != signatures[1] and signatures[1] != signatures[2] and signatures[2] != signatures[3] and signatures[3] != signatures[4], "Five boss classes emit different attack patterns")
	state.galaxy = 1; world.begin(state); quiet(world); world.invulnerable = 0; state.shield = 0
	world.spawn_pulsar_beam(world.player.y); hull = state.hull; world.tick_hazards(0.5)
	check(state.hull == hull, "Pulsar lane is harmless throughout its warning")
	world.hazards[0].warning = 0; world.tick_hazards(0.1)
	check(state.hull < hull, "A visible active pulsar lane inflicts real damage")
	main.run = RunState.create(); main.run.galaxy = 99; main.run.stage = 9; main.run.route = 3; world.begin(main.run); main.set_phase("flight"); main._on_victory(); main.finish_boss_exit()
	check(main.phase == "story" and main.story_kind == "ending" and main.ui.widgets.story_art.texture == Story.IMAGES[3], "Campaign finale starts with the new arrival illustration")
	main._on_action("story_next", ""); main.save_game(); main.load_game()
	check(main.phase == "story" and main.story_kind == "ending" and main.story_index == 1, "The active session resumes the exact ending page")
	main._on_action("story_next", ""); check(main.ui.widgets.story_art.texture == Story.IMAGES[4], "Final story page shows the human colony")
	main._on_action("story_next", ""); check(main.phase == "victory", "Three illustrated ending pages lead to the campaign summary")
	var bench = load("res://tests/fixtures/legacy_testbench.gd").new(); bench.main = main; root.add_child(bench)
	bench.open_panel(); bench.galaxy.value = 1; bench.execute("belt")
	check(not bench.god_mode and main.run.in_belt and world.invulnerable <= 2, "Test belt explicitly turns invulnerability off for collision testing")
	bench.queue_free(); main.queue_free(); await process_frame; Catalog.ship_cache.clear()
	print("REVISION 07 TESTS: %d passed, %d failed" % [passed, failed]); quit(1 if failed else 0)
