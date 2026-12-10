extends SceneTree

var passed: int = 0
var failed: int = 0

func check(condition: bool, message: String) -> void:
	if condition: passed += 1; print("PASS ", message)
	else: failed += 1; push_error("FAIL " + message)

func _initialize() -> void:
	call_deferred("run_tests")

func finish_stage(main, galaxy: int, stage: int, complete_relay := false) -> int:
	main.run = RunState.create("kestrel", main.profile)
	main.run.galaxy = galaxy; main.run.stage = stage
	main.world.begin(main.run); main.set_phase("flight")
	var stops = 0
	for leg in Campaign.LEGS:
		main.world.entities.clear(); main.world.hazards.clear(); main.world.enemy_shots.clear()
		if complete_relay and leg == 1:
			main.world.player = main.world.mission.p
			main.world.tick_mission(4.0)
		main.run.route_time = main.run.route_spec().duration
		main.world.tick(0.001)
		if leg < Campaign.STOPS:
			if main.phase == "hangar" and main.run.route == leg + 1: stops += 1
			main._on_action("depart", "")
	if main.world.get_boss().is_empty(): return -1
	main.world.hit(main.world.get_boss(), 1000000000)
	if BossCollapse.active(main.world):BossCollapse.tick(main.world,BossCollapse.DURATION)
	return stops

func run_tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/campaign"
	SaveStore.write("profile", {})
	var state = RunState.create()
	var profile = CampaignProfile.normalize({"routes": 9, "wins": 1, "bank": {"ferrite": 17}})
	check(profile.stages == 3 and profile.wins == 1 and profile.bank.ferrite == 17, "Legacy profile keeps earned resources and converts three old sectors to one stage")
	check(profile.ships == ["kestrel", "aegis", "ravager"], "All three original hulls remain available")
	var names: Dictionary = {}; var seeds: Dictionary = {}; var hulls: Dictionary = {}
	var definitions_valid = true
	for galaxy in Campaign.GALAXIES:
		names[Campaign.boss(galaxy).name] = true
		var id = Campaign.reward_id(galaxy); var spec = Catalog.ship_spec(id); hulls[id] = true
		definitions_valid = definitions_valid and spec.generation == galaxy + 1 and spec.art != null and spec.weapon_power > 1
		for stage in Campaign.STAGES:
			for leg in Campaign.LEGS:
				var route = Campaign.route(galaxy, stage, leg)
				definitions_valid = definitions_valid and route.duration >= 18 and not route.title.is_empty()
				seeds[Campaign.encounter_seed(galaxy, stage, leg)] = true
	check(definitions_valid and names.size() == 100 and hulls.size() == 100, "All 100 galaxies have a named boss and a loadable, original reward hull")
	check(seeds.size() == 4000, "All 4,000 campaign flight legs have distinct deterministic encounters")
	var topology_valid = true
	for index in 1000:
		topology_valid = topology_valid and state.galaxy == index / 10 and state.stage == index % 10
		check_unresolved(state, index == 0)
		state.stage_resolved = true; state.cleared_stages = index + 1
		if state.stage < 9: topology_valid = state.advance_stage() and topology_valid
		elif state.galaxy < 99: topology_valid = state.advance_galaxy() and topology_valid
		else: state.campaign_complete = true
	check(topology_valid and state.galaxy == 99 and state.stage == 9, "All 1,000 stage transitions stay within the campaign and reach galaxy 100 stage 10")
	check(not state.advance_stage() and not state.advance_galaxy(), "The final campaign position cannot overflow into a 101st galaxy")
	test_economy_curves()
	state = RunState.create(); state.cargo = Catalog.inventory()
	var before = state.serialize()
	check(not state.upgrade_magnet() and state.serialize() == before, "Unaffordable magnet purchase is atomic")
	state.cargo = {"ferrite": 1000, "crystal": 1000, "iridium": 1000, "cobalt": 1000}
	var radius = state.magnet_radius()
	check(state.upgrade_magnet() and state.magnet_radius() == radius + 35 and state.cargo.ferrite == 988, "Magnet I costs minerals and adds 35 to the real collection radius")
	check(not state.upgrade_magnet(), "Magnet II waits for the first completed stage")
	state.cleared_stages = 8
	while state.magnet_level < 5: state.upgrade_magnet()
	check(not state.upgrade_magnet() and state.magnet_radius() <= 420, "Magnet progression has a finite radius and level cap")
	state.reactor_level = 0
	check(state.upgrade_reactor() and is_equal_approx(state.damage_power(), 1.025), "Reactor upgrade adds 2.5 percent of base damage without multiplying previous upgrades")
	state.reactor_level = state.reactor_limit(); before = state.serialize()
	check(not state.upgrade_reactor() and state.serialize() == before, "Current galaxy reactor cap cannot spend minerals")
	check(state.upgrade_refit() and state.max_hull() == 95, "Old hulls can gain additional capacity through refits")
	check(RunState.restore(state.serialize()).serialize() == state.serialize(), "Campaign position, magnet, reactor and refit survive save/restore")
	var magnet_arena = FlightWorld.new(); root.add_child(magnet_arena)
	var magnet_state = RunState.create(); magnet_arena.begin(magnet_state)
	magnet_arena.entities.clear(); magnet_arena.fire_timer = 100; magnet_arena.spawn_timer = 100; magnet_arena.drone_timer = 100
	magnet_arena.loot(magnet_arena.player, "ferrite", 1)
	magnet_arena.minerals[0].p = magnet_arena.player + Vector2(210, 0); magnet_arena.minerals[0].v = Vector2.ZERO
	magnet_arena.tick(0.016); var old_speed = magnet_arena.minerals[0].v.x
	magnet_state.magnet_level = 1; magnet_arena.tick(0.016)
	check(old_speed == 0 and magnet_arena.minerals[0].v.x < 0, "Magnet upgrade attracts a real mineral outside the original collection field")
	for i in 30: magnet_arena.explosion(Vector2(600, 400), 65, true)
	check(magnet_arena.explosions.size() <= 14 and magnet_arena.particles.size() <= 450, "A chain reaction keeps explosion and debris budgets bounded")
	magnet_arena.tick_effects(3)
	check(magnet_arena.explosions.is_empty() and magnet_arena.particles.is_empty(), "Finished explosion effects release their particles")
	magnet_arena.queue_free()
	var patterns: Dictionary = {}; var attacks_valid = true
	var attack_arena = FlightWorld.new(); root.add_child(attack_arena)
	for archetype in 5:
		var attack_state = RunState.create(); attack_state.galaxy = archetype; attack_state.stage = 9; attack_state.route = 3
		attack_arena.begin(attack_state); attack_arena.spawn_boss()
		var boss = attack_arena.get_boss(); boss.p = Vector2(attack_arena.bounds().x - 250, 450)
		attack_arena.enemy_attack(boss)
		var signature = ""
		for shot in attack_arena.enemy_shots:
			attacks_valid = attacks_valid and shot.v.is_finite() and shot.v.length() <= 316 and shot.damage > 0
			signature += str(shot.v)
		attacks_valid = attacks_valid and attack_arena.enemy_shots.size() <= 14 and not attack_arena.enemy_shots.is_empty()
		patterns[signature] = true
	check(attacks_valid and patterns.size() == 5, "All five real boss attack families produce distinct finite, bounded projectile patterns")
	attack_arena.run.galaxy = 5; attack_arena.run.stage = 0; attack_arena.drone_timer = 0; attack_arena.tick(0.016)
	check(attack_arena.entities.size() > 1, "Later galaxies add boss reinforcements even in their first stage")
	attack_arena.queue_free()
	state = RunState.create(); state.cargo = {"ferrite": 1000, "crystal": 1000, "iridium": 1000, "cobalt": 1000}
	check(state.upgrade_missile() and not state.upgrade_missile(), "Early missile module cannot immediately become a multi-missile system")
	state.cleared_stages = 2; state.upgrade_missile()
	check(state.missile_stats().count == 1 and not state.upgrade_missile(), "Missile II keeps one missile until five stages are completed")
	state.cleared_stages = 5; state.upgrade_missile()
	check(state.missile_stats().count == 2 and state.missile_stats().damage == 25, "Missile III adds a controlled two-missile salvo")
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main)
	await process_frame
	test_maintenance_resupply(main)
	check(finish_stage(main, 0, 0) == 3 and main.phase == "boss_exit", "Real controller opens exactly three maintenance stops before stage one boss resolution")
	check(not main.world.escape_actor.is_empty() and main.profile.stages >= 1, "Early boss survives as a retreating actor and records stage progress")
	var escape_x = main.world.escape_actor.p.x; main.world.tick_effects(0.1)
	check(main.world.escape_actor.p.x > escape_x and main.world.explosions.is_empty() and main.world.escape_actor.retreating, "Damaged boss escape keeps animating without a destruction fireball")
	var balance = main.run.cargo.duplicate(); main.save_game()
	check(main.load_game() and main.phase == "boss_exit" and main.run.cargo == balance and not main.world.escape_actor.is_empty(), "Loading during boss escape cannot duplicate loot or lose the escape")
	main._on_victory()
	check(main.run.cargo == balance, "Duplicate boss completion cannot award salvage twice")
	main.finish_boss_exit(); main._on_action("result_continue", "")
	check(main.phase == "flight" and main.run.stage == 1 and main.run.route == 0, "Stage clear continues into the next stage with the same galaxy")
	main.run.score += 123; var score_before = main.run.score
	main._on_action("result_continue", ""); main._on_action("depart", "")
	check(main.run.stage == 1 and main.run.score == score_before, "Duplicate continue/depart actions cannot reload a checkpoint or skip a stage")
	var identity = Campaign.boss(main.run.galaxy).name
	main.world.spawn_boss()
	check(Campaign.boss(main.run.galaxy).name == identity and main.world.get_boss().max_hp > 1100, "The returning boss keeps its identity and becomes stronger")
	check(finish_stage(main, 0, 9) == 3, "Galaxy-final stage also includes three real maintenance stops")
	check(main.world.escape_actor.is_empty() and main.profile.ships.has("relic_001"), "Tenth-stage boss is destroyed and its new hull is permanently added")
	var ship_count = main.profile.ships.size()
	CampaignProfile.claim(main.profile, main.run)
	check(main.profile.ships.size() == ship_count, "Repeated galaxy reward claim cannot duplicate ships")
	main.finish_boss_exit()
	check(main.phase == "galaxy_clear" and main.ui.widgets.new_ship_art.texture != null, "Galaxy victory offers a visible new-ship choice")
	main.next_galaxy("current")
	check(main.run.in_belt and main.run.galaxy == 0 and main.run.ship_id == "kestrel", "Keeping the original hull begins the unarmed galaxy belt")
	main.next_galaxy("reward")
	check(main.run.galaxy == 0 and main.run.ship_id == "kestrel", "Duplicate galaxy-continue actions cannot skip the belt or change ships")
	finish_belt(main)
	check(main.run.galaxy == 1 and main.phase == "hangar", "Surviving the belt reaches the next galaxy repair hangar")
	finish_stage(main, 1, 9); main.finish_boss_exit(); main.next_galaxy("reward")
	check(main.run.ship_id == "relic_002" and main.run.galaxy == 1 and main.run.in_belt, "Choosing the reward hull equips it before the unarmed belt")
	finish_belt(main)
	main.run.weapon_id = "microwave"; main.run.switch_weapon()
	main.set_phase("flight")
	check(main.run.weapon_id == "hybrid", "Reward hulls expose the new Plasma/Laser Prizma family")
	main.world.shots.clear(); main.world.fire_weapon()
	var kinds = main.world.shots.map(func(s): return s.kind)
	check(main.world.shots.size() >= 2 and main.world.shots.all(func(s): return s.source == "signature"), "Reward hull fires its own physical signature projectiles")
	main.pause_game(); main.save_game()
	check(main.load_game() and main.run.ship_id == "relic_002" and main.run.weapon_id == "hybrid", "A later galaxy save retains the reward hull and hybrid weapon")
	test_story_pacing(main)
	finish_stage(main, 99, 9); main.finish_boss_exit()
	check(main.phase == "story" and main.story_kind == "ending", "Final boss enters the illustrated ending before the campaign summary")
	for i in 3: main._on_action("story_next", "")
	check(main.phase == "victory" and main.run.campaign_complete and main.profile.ships.has("relic_100") and main.profile.wins == 1, "Galaxy 100 stage 10 grants the last hull and records the actual campaign ending once")
	var legacy = RunState.create().serialize()
	for key in ["schema", "galaxy", "stage", "cleared_stages", "magnet_level", "reactor_level", "hull_refit", "stage_resolved", "campaign_complete"]: legacy.erase(key)
	legacy.cleared_routes = 2; legacy.route = 2; legacy.milestone_base = 6
	legacy.level = 5; legacy.spent = {"ferrite": 100, "crystal": 50, "iridium": 10}
	SaveStore.write("legacy", {"phase": "victory", "run": legacy, "world": {"boss_spawned": true}})
	check(main.load_game("legacy") and main.phase == "hangar" and main.run.stage == 1 and main.run.route == 0 and main.run.milestone_base == 2 and main.run.level == 5 and main.run.spent.ferrite == 100, "Old short-galaxy victories migrate into the long campaign without losing paid equipment")
	main._on_action("menu", ""); var old_active = SaveStore.read("active")
	main._on_action("start", "")
	check(main.ui.screens.new_game.visible and SaveStore.read("active")==old_active,"New campaign opens selection without touching the current save")
	main._on_action("start_selected", "")
	check(main.ui.screens.confirm_new.visible and SaveStore.read("active") == old_active, "Starting a new campaign asks before replacing the active long save")
	main._on_action("cancel_start", "")
	check(not main.ui.screens.confirm_new.visible and SaveStore.read("active") == old_active, "Canceling a new campaign leaves the active save intact")
	var owned = main.profile.ships.duplicate(); main._on_action("confirm_start", "")
	check(main.run.galaxy == 0 and main.run.stage == 0 and main.profile.ships == owned, "Confirmed new campaigns retain the permanently unlocked fleet")
	var max_ttk = 0.0; var min_ttk = INF; var monotonic = true; var last_hp = 0.0
	var report: Array[String] = ["galaxy,stage,ship,weapon_level,reactor,boss_hp,potential_dps,theoretical_seconds"]
	for galaxy in Campaign.GALAXIES:
		for stage in Campaign.STAGES:
			var expected = RunState.create("kestrel" if galaxy == 0 else "relic_%03d" % galaxy)
			expected.weapon_id = "pulse"
			expected.galaxy = galaxy; expected.stage = stage; expected.cleared_stages = galaxy * 10 + stage
			expected.reactor_level = galaxy * 2 + stage / 5
			while expected.level < Armory.MAX_POWER and expected.upgrade_lock().is_empty(): expected.level += 1
			while expected.speed_level < Armory.MAX_SPEED and expected.speed_lock().is_empty(): expected.speed_level += 1
			expected.missile_level = 3 if expected.total_progress() >= 5 else 2 if expected.total_progress() >= 2 else 1
			var stats = expected.weapon_stats()
			var dps = stats.damage * stats.rays / stats.interval + expected.missile_stats().damage * expected.missile_stats().count / expected.missile_stats().interval * expected.damage_power()
			var hp = Campaign.boss_health(galaxy, stage)
			var ttk = hp / dps; min_ttk = minf(min_ttk, ttk); max_ttk = maxf(max_ttk, ttk)
			monotonic = monotonic and hp >= last_hp; last_hp = hp
			report.append("%d,%d,%s,%d,%d,%.1f,%.2f,%.2f" % [galaxy + 1, stage + 1, expected.ship_id, expected.level, expected.reactor_level, hp, dps, ttk])
	check(monotonic, "Boss health never resets downward at a galaxy boundary")
	check(min_ttk >= 15 and max_ttk <= 90, "All 1,000 nominal loadouts stay within a bounded boss TTK envelope (%.1f–%.1f seconds)" % [min_ttk, max_ttk])
	var old_hull = RunState.create("kestrel"); old_hull.galaxy = 99; old_hull.stage = 9; old_hull.level = Armory.MAX_POWER; old_hull.speed_level = Armory.MAX_SPEED; old_hull.reactor_level = 199; old_hull.missile_level = 3
	var old_stats = old_hull.weapon_stats()
	var old_dps = old_stats.damage * old_stats.rays / old_stats.interval + old_hull.missile_stats().damage * old_hull.missile_stats().count / old_hull.missile_stats().interval * old_hull.damage_power()
	check(Campaign.boss_health(99, 9) / old_dps < 60, "A heavily refitted original hull remains viable in the last galaxy by the same theoretical damage model")
	check(Catalog.time_text(360012) == "100:00:12" and Catalog.amount_text(2000000) == "2.0M", "Long campaign durations and inventories remain readable")
	var file = FileAccess.open("res://tests/.tmp/campaign/balance.csv", FileAccess.WRITE); file.store_string("\n".join(report)); file.close()
	main.queue_free(); await process_frame
	Catalog.ship_cache.clear()
	print("CAMPAIGN TESTS: %d passed, %d failed" % [passed, failed])
	call_deferred("finish")

func test_economy_curves() -> void:
	var state := RunState.create()
	var total := 0
	var composition_valid := true
	var curves_valid := true
	var viewport := Rect2(0, 0, 1280, 520)
	for mode in Difficulty.ORDER:
		state.difficulty_id = mode
		state.galaxy = 0; state.stage = 0; state.route = 0
		var start := Economy.maintenance_resupply(state)
		var previous_boss := 0.0
		var previous_rocks := PackedFloat64Array()
		previous_rocks.resize(Campaign.STAGES)
		var previous_belt := BeltCourse.profile(state, viewport)
		for progress in Campaign.GALAXIES * Campaign.STAGES:
			state.galaxy = progress / Campaign.STAGES
			state.stage = progress % Campaign.STAGES
			var boss := Campaign.boss_health(state.galaxy, state.stage) * Difficulty.boss_multiplier(state)
			var rock := EncounterRates.asteroid_health(state, 45.0)
			var belt := BeltCourse.profile(state, viewport)
			curves_valid = curves_valid and boss > previous_boss and rock > previous_rocks[state.stage]
			if state.stage > 0:
				curves_valid = curves_valid and rock > previous_rocks[state.stage - 1]
			curves_valid = curves_valid and belt.speed_min >= previous_belt.speed_min
			curves_valid = curves_valid and belt.interval <= previous_belt.interval and belt.gap <= previous_belt.gap
			previous_boss = boss; previous_rocks[state.stage] = rock; previous_belt = belt
			var weights := Economy.ore_weights(state)
			var chance := 0.0
			for weight in weights.values():
				chance += weight
				composition_valid = composition_valid and weight > 0.0
			composition_valid = composition_valid and is_equal_approx(chance, 1.0)
			total += 1
		var end := Economy.maintenance_resupply(state)
		composition_valid = composition_valid and end.ferrite < start.ferrite and end.crystal < start.crystal
	check(curves_valid, "Bosses and belts grow harder, and equivalent asteroid routes grow harder across %d positions and all eight modes" % total)
	check(composition_valid and state.mineral_yield() == 6, "All four ores retain positive weights totaling one, maintenance support tapers, and late payouts stay bounded")
	var normal := RunState.create("kestrel", {}, "standard")
	var easy := RunState.create("kestrel", {}, "explorer")
	normal.hull -= 50; easy.hull -= 50
	check(easy.repair_cost().ferrite > 0 and easy.repair_cost().ferrite < normal.repair_cost().ferrite,
		"Easy repairs still use ferrite at a lower rate than Normal")

func test_maintenance_resupply(main) -> void:
	main.run = RunState.create()
	main.world.begin(main.run)
	main.set_phase("flight")
	var payout := Economy.maintenance_resupply(main.run)
	var before: Dictionary = main.run.cargo.duplicate()
	var mined: int = main.run.mined
	var score: int = main.run.score
	main.complete_route()
	check(main.phase == "hangar" and main.run.cargo.ferrite == before.ferrite + payout.ferrite
		and main.run.cargo.crystal == before.crystal + payout.crystal
		and main.run.cargo.iridium == before.iridium and main.run.cargo.cobalt == before.cobalt
		and main.run.mined == mined and main.run.score == score,
		"Ordinary route resupply grants common ore once without adding mined ore or score")
	var after: Dictionary = main.run.cargo.duplicate()
	main.complete_route()
	check(main.load_game() and main.phase == "hangar" and main.run.cargo == after,
		"Repeated callback and checkpoint reload cannot duplicate common ore")

func test_story_pacing(main) -> void:
	finish_stage(main, 4, 2)
	main.finish_boss_exit()
	check(main.phase == "stage_clear" and Story.stage_radio_reply(main.run).is_empty(),
		"Clearing the stage without using the relay does not claim contact")
	finish_stage(main, 4, 2, true)
	main.finish_boss_exit()
	var result: Label = main.ui.widgets.result_description
	var reply := Story.stage_radio_reply(main.run)
	check(main.phase == "stage_clear" and not reply.is_empty() and result.text.contains(reply),
		"The G005 relay delivers Meridyen's reply on the regular result screen")
	check(main.load_game() and main.phase == "stage_clear" and result.text.contains(reply),
		"Loading the relay result keeps the reply available")
	for locale in Loc.LANGUAGES:
		if locale == "tr": continue
		Loc.configure(locale)
		main.ui.localize_visible()
		check(Loc.t(reply) != reply and result.text.contains(Loc.t(reply)), "Relay result is translated in " + locale)
	Loc.configure("tr")
	main.ui.localize_visible()
	main.next_stage()
	check(main.phase == "flight" and main.run.stage == 3 and not main.ui.opening.visible,
		"The relay result continues directly to the next mission without a movie")
	var repeated_discoveries := 0
	for galaxy in range(10, Campaign.GALAXIES):
		if not Story.stage_event(galaxy, 4).is_empty(): repeated_discoveries += 1
	check(repeated_discoveries == 0 and not Story.stage_event(0, 4).is_empty(),
		"Repeated discoveries are removed while the authored stage transitions remain")
	var state := RunState.create()
	state.galaxy = 4
	check(CampaignStory.resolution(state)[0].text.contains("kendi vericisiyle"), "G005 accounts for a skipped relay")
	state.mission_records[Story.COLONY_RELAY_KEY] = true
	var clue: String = CampaignStory.resolution(state)[0].text
	check(clue.contains("düzenli ikmal") and not clue.contains("kendi vericisiyle"), "G005 builds on a successful relay without repeating the reply")
	state.galaxy = 9
	var pages := CampaignStory.resolution(state)
	check(pages.size() == 2 and pages[0].text.contains("sivil nakil") and pages[1].text == CampaignStory.aid_report(state, 0),
		"G010 pairs a new civilian transport outcome with the existing personalized aid report")
	check(state.story_state.outcomes["0"] == pages[0].text + "\n\n" + pages[1].text, "Both chapter pages are recorded in the voyage log")
	check(not pages[1].title.contains("BÖLÜM") and Story.transmission(10).text.contains("ilk nakli yolda")
		and Story.transmission(11).text == Scenario.region_help(11), "Only a chapter arrival brings its new story and the aid report has a distinct title")
	state.galaxy = 54
	check(CampaignStory.resolution(state)[0].text.contains("sevkiyat izi") and Story.chapter_cinematic(59) == "archive_first_lock",
		"The freight lead precedes the archive reveal")
	state.galaxy = 64
	check(CampaignStory.resolution(state)[0].text.contains("olabileceğine") and Story.chapter_cinematic(69) == "orbit_reply",
		"The archive supplies a lead until the orbital film confirms the measurements")
	state.galaxy = 69
	check(CampaignStory.resolution(state)[0].text.contains("doğruladı") and Story.transmission(70).text.contains("motoru konvoya"),
		"The confirmed atmosphere and donated engine carry forward into the next route")
	var old_snapshot: Dictionary = main.snapshot_data()
	state.galaxy = 14; state.stage = 5
	old_snapshot.run = state.serialize()
	old_snapshot.phase = "story"; old_snapshot.story_kind = "event"; old_snapshot.story_target = "flight"
	old_snapshot.story_index = 0; old_snapshot.story_payload = {"title":"ATLAS / KARANTİNA FİLOSU", "text":"Eski tekrar", "image":0}
	SaveStore.write("active", old_snapshot, main.player_id)
	check(main.load_game() and main.phase == "paused" and main.run.galaxy == 14 and main.run.stage == 5,
		"Loading a removed story repeat resumes the same stage without replaying the old message")

func check_unresolved(state: RunState, first: bool) -> void:
	if first: check(not state.advance_stage() and not state.advance_galaxy(), "Unresolved boss encounters cannot advance the campaign")

func finish() -> void:
	quit(1 if failed > 0 else 0)

func finish_belt(main) -> void:
	if main.phase == "story" and main.story_kind == "belt_warning": main.finish_story()
	main.world.entities.clear(); main.world.hazards.clear(); main.world.enemy_shots.clear()
	main.run.route_time = main.run.route_spec().duration
	main.world.tick(0.001)
	main.finish_story()
