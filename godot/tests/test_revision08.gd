extends SceneTree
var passed = 0
var failed = 0
func check(ok: bool, title: String) -> void:
	if ok: passed += 1; print("PASS ",title)
	else: failed += 1; push_error("FAIL "+title)
func _initialize() -> void: call_deferred("tests")
func rich(state) -> void:
	for key in Catalog.MINERALS: state.cargo[key] = 1000000
func quiet(world) -> void:
	world.entities.clear(); world.shots.clear(); world.enemy_shots.clear(); world.hazards.clear(); world.minerals.clear()
	world.fire_timer = 100; world.spawn_timer = 100; world.drone_timer = 100; world.hazard_timer = 100; world.gate_timer = 100
func tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/revision08"
	SaveStore.write("profile",{}); SaveStore.write("manual",{})
	check(Armory.unlocked_tier(499) < Armory.MAX_POWER and Armory.unlocked_tier(499,true) < Armory.MAX_SPEED,"Neither research track ends by galaxy 50")
	check(Armory.unlocked_tier(998) == 120 and Armory.unlocked_tier(999,true) == 100,"Final power and speed unlock during the final galaxy")
	var continuous = true
	for g in 99:
		continuous = continuous and (Armory.unlocked_tier((g+1)*10+9) > Armory.unlocked_tier(g*10+9) or Armory.unlocked_tier((g+1)*10+9,true) > Armory.unlocked_tier(g*10+9,true))
	check(continuous,"Every later galaxy opens another basic-weapon research step")
	var state = RunState.create(); state.cleared_stages = 700; rich(state)
	var individual = RunState.restore(state.serialize())
	while individual.upgrade_weapon(): pass
	while individual.upgrade_speed(): pass
	check(state.calibrate_weapon() and state.level == individual.level and state.speed_level == individual.speed_level and state.cargo == individual.cargo,"Bulk calibration charges the same total as individual purchases")
	var before = state.serialize(); check(not state.calibrate_weapon() and state.serialize() == before,"Repeated calibration cannot spend minerals or add research")
	state = RunState.create(); state.cleared_stages = 700; before = state.serialize()
	check(not state.calibrate_weapon() and state.serialize() == before,"Unaffordable bulk calibration is atomic")
	state = RunState.create(); state.level = 78; state.speed_level = 63; state.store_weapon(); state.equip_ship("relic_055"); state.weapon_id = "hybrid"; state.load_weapon()
	check(state.level == 78 and state.speed_level == 63,"A new hull's unique core inherits existing calibration")
	state.level = 80; state.store_weapon(); state.switch_weapon(); state.equip_ship("relic_056"); state.weapon_id = "hybrid"; state.load_weapon(); state.level = 84
	state.equip_ship("relic_055")
	check(state.level == 80,"Returning to an owned core restores that hull's saved investment")
	state.cleared_stages = 1000; rich(state); var normal = state.weapon_stats().damage
	check(state.upgrade_signature() and state.signature_tier() == 2 and state.weapon_stats().damage > normal,"Signature tiers charge minerals and improve their own hull")
	check(RunState.restore(state.serialize()).signature_bank == state.signature_bank,"Signature upgrades survive save and restore")
	state.equip_ship("kestrel"); check(state.weapon_id == "pulse" and not state.upgrade_signature(),"Original hulls keep basic research and cannot buy an unavailable signature")
	var legacy = state.serialize(); legacy.schema = 4; legacy.mission_records = {"2:1":true}; legacy.erase("story_state")
	var migrated = RunState.restore(legacy)
	check(migrated.chapter_stats(0).escort == 1,"Legacy completed missions keep their original task type")
	state = RunState.create(); state.galaxy = 3; rich(state); before = state.cargo.duplicate()
	check(state.send_aid() and state.cargo.ferrite == before.ferrite-state.aid_cost().ferrite,"Earth aid consumes its actual mineral combination")
	before = state.serialize(); check(not state.send_aid() and state.serialize() == before,"One galaxy cannot duplicate an aid delivery")
	for g in [4,5]: state.galaxy = g; state.send_aid()
	check(state.chapter_stats(0).aid == 3 and CampaignStory.aid_report(state,0).contains("tam arıtma") == false and CampaignStory.aid_report(state,0).contains("ayakta tuttu"),"Three paid shipments produce the successful shelter outcome")
	var empty = RunState.create(); check(CampaignStory.aid_report(empty,0).contains("ortak sığınağa"),"Missing aid produces a different concrete Earth outcome")
	var resolutions = {}; var clues = {}; var opens = {}
	for chapter in 10:
		state.galaxy = chapter*10+9; var pages = CampaignStory.resolution(state)
		resolutions[pages[0].text] = true; clues[CampaignStory.ARCS[chapter].clue] = true; opens[CampaignStory.ARCS[chapter].open] = true
	check(resolutions.size() == 10 and clues.size() == 10 and opens.size() == 10,"Ten story arcs each have a separate opening, discovery and conclusion")
	check(RunState.restore(state.serialize()).story_state == state.story_state,"Aid and chapter consequences persist in saves")
	var world = FlightWorld.new(); root.add_child(world)
	var original_damage = Catalog.WEAPONS.hybrid.damage[0]; var original_interval = Catalog.WEAPONS.hybrid.intervals[0]
	var keys = {}; var shape_signatures = {}; var combinations = {}
	for n in range(1,101):
		state = RunState.create("relic_%03d" % n); world.begin(state); quiet(world)
		var p = SignatureArsenal.profile(n); keys[p.id] = true; combinations[str(p.form)+":"+str(p.trait)] = true
		world.fire_weapon()
		var shot = world.shots[0]
		check(state.weapon_id == "hybrid" and world.shots.size()>0 and shot.source == "signature" and shot.trait == p.trait and shot.form == p.form,"Hull %03d fires its own physical signature pairing" % n)
		if n<=10: shape_signatures[str(world.shots.map(func(s): return [s.kind,s.v,s.width,s.length,s.remaining]))] = true
	check(Catalog.WEAPONS.hybrid.damage[0] == original_damage and Catalog.WEAPONS.hybrid.intervals[0] == original_interval,"Calibrating one signature cannot mutate another hull’s damage or cadence")
	check(keys.size()==100 and combinations.size()==100 and shape_signatures.size()==10,"One hundred unique pairings use ten genuinely different emitters")
	state = RunState.create("relic_081"); state.cleared_stages=1000; world.begin(state); quiet(world)
	for x in [600,650]:
		world.spawn_asteroid(x,{"y":400,"r":14}); world.entities[-1].hp=1000; world.entities[-1].v=Vector2.ZERO
	world.fire_weapon(); var shot = world.shots[0]; shot.damage = 100; shot.hits = [world.entities[0].id]
	var hp = world.entities[1].hp; SignatureArsenal.impact(world,shot,world.entities[0])
	check(world.entities[1].hp < hp,"Volatile signature applies its real area effect")
	state = RunState.create("relic_021"); world.begin(state); quiet(world); world.spawn_asteroid(600,{"y":400,"r":14}); world.fire_weapon(); shot = world.shots[0]; shot.hits = [world.entities[0].id]
	SignatureArsenal.impact(world,shot,world.entities[0]); check(world.entities[0].slow > 1,"Cryo signature slows actual enemies")
	state = RunState.create("relic_001"); world.begin(state); quiet(world); world.spawn_asteroid(600,{"y":400,"r":14}); world.entities[0].hp = 1000; world.fire_weapon(); shot=world.shots[0]; shot.damage=100; shot.hits=[world.entities[0].id]
	SignatureArsenal.impact(world,shot,world.entities[0]); var saved = world.snapshot(); world.restore(state,saved); world.tick_status(.31)
	check(world.entities[0].hp==985 and world.status_effects.is_empty(),"Delayed echo keeps its damage and timing through saving")
	state.galaxy=2; world.begin(state); quiet(world); world.spawn_enemy_wave()
	check(world.entities.size()==4 and world.entities.all(func(e): return e.has("flock")),"Living nebula spawns a coordinated four-creature group")
	for i in 4: world.entities[i].p=Vector2(700+i*15,400)
	hp=world.entities[0].hp; world.hit(world.entities[0],10); check(is_equal_approx(world.entities[0].hp,hp-7.5),"Nearby flock members provide bounded mutual protection")
	world.destroy(world.entities[0]); hp=world.entities[1].hp; world.hit(world.entities[1],10)
	check(is_equal_approx(world.entities[1].hp,hp-10),"Destroying the leader actually breaks flock protection")
	state.galaxy=3; world.begin(state); quiet(world); world.spawn_enemy_wave()
	check(world.entities.any(func(e): return e.kind=="scavenger") and world.entities.any(func(e): return e.kind=="interceptor"),"Cartel region pairs a resource thief with an escort")
	state.galaxy=6; state.stage=3; world.begin(state); quiet(world); world.gate_timer=0; world.tick_gates(.01)
	check(world.hazards.size()==1 and world.hazards[0].kind=="gate","Wreck region creates a moving gate with an actual gap")
	var gate=world.hazards[0]; gate.p.x=world.player.x; world.player.y=gate.p.y; world.invulnerable=0; state.shield=0; hp=state.hull; world.tick_gates(.01)
	check(state.hull==hp,"Passing inside the gate gap is safe")
	gate.p.x=world.player.x; world.player.y=gate.p.y+gate.gap; world.invulnerable=0; world.tick_gates(.01)
	check(state.hull<hp,"Hitting the gate outside its gap causes hull damage")
	state.galaxy=4; state.stage=0; state.route=1; world.begin(state)
	check(world.mission.type=="rescue" and Scenario.mission(4,1)=="escort","Colony stages alternate real rescue and protection objectives")
	world.queue_free()
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main); await process_frame
	main.start_run(); main.finish_story(); main.run.stage=9; main._on_victory(); main.finish_boss_exit(); main.next_galaxy("reward")
	check(main.phase=="story" and main.story_kind=="belt_warning" and not main.world.active and main.run.weapon_id=="hybrid","Choosing a new hull equips its signature and pauses for the belt briefing")
	check(main.manual_save(),"The pre-belt briefing permits a manual campaign save")
	main._on_action("story_next","")
	check(main.phase=="flight" and main.run.in_belt and main.world.active,"Only confirming the briefing begins the unarmed belt")
	main.run.route_time=main.run.route_spec().duration; main.world.tick(.001); main.finish_story(); main.ui.show_operations(main.run)
	check(main.ui.screens.operations.visible and main.ui.widgets.ops_body.text.contains("DÜNYA’YA YARDIM"),"Hangar exposes aid shipments and chapter progress")
	main.ui.screens.operations.hide(); main.run.galaxy=9; main.run.stage=9; main.run.stage_resolved=false; main.set_phase("flight"); main._on_victory(); main.finish_boss_exit()
	check(main.phase=="story" and main.story_kind=="chapter" and main.story_page_count()==2,"The tenth galaxy presents both chapter conclusion and Earth response")
	main._on_action("story_next",""); main.save_game(); main.load_game()
	check(main.story_index==1 and main.story_kind=="chapter","A chapter consequence page resumes at its saved position")
	main._on_action("story_next",""); check(main.phase=="galaxy_clear","Chapter consequences lead back to the actual ship reward choice")
	main.queue_free(); await process_frame; Catalog.ship_cache.clear(); SignatureArsenal.cache.clear()
	print("REVISION 08 TESTS: %d passed, %d failed" % [passed,failed]); quit(1 if failed else 0)
