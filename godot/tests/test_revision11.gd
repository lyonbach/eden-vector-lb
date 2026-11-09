extends SceneTree
var passed = 0
var failed = 0
func check(ok: bool, title: String) -> void:
	if ok: passed += 1; print("PASS ",title)
	else: failed += 1; push_error("FAIL "+title)
func _initialize(): call_deferred("tests")
func rich(state):
	for key in Catalog.MINERALS: state.cargo[key] = 1000000
func quiet(world):
	world.entities.clear();world.enemy_shots.clear();world.shots.clear();world.hazards.clear();world.minerals.clear()
	world.fire_timer=100;world.spawn_timer=100;world.drone_timer=100;world.hazard_timer=100;world.gate_timer=100
func tests():
	SaveStore.directory_override="res://tests/.tmp/revision11";SaveStore.write("profile",{});SaveStore.write("active",{})
	var scout=RunState.create("kestrel");var guard=RunState.create("aegis");var attack=RunState.create("ravager")
	check(scout.maneuver_speed()>attack.maneuver_speed() and attack.maneuver_speed()>guard.maneuver_speed(),"The three starters have measurably different flight speeds")
	check(guard.max_shield()>scout.max_shield() and scout.max_shield()>attack.max_shield(),"The shield hull starts with the strongest actual shield")
	check(attack.weapon_stats().damage>scout.weapon_stats().damage*1.25 and guard.hull>attack.hull*1.5,"Assault starts with a visible firepower advantage and a real durability tradeoff")
	var ids:Array=["kestrel","aegis","ravager"]
	for n in range(1,101):ids.append("relic_%03d"%n)
	for id in ids:
		var s=RunState.create(id);var d=s.doctrine();var last_s=0;var last_e=0;var valid=true
		for progress in [0,9,99,249,499,749,989,999]:
			var shield=ShipDoctrine.shield_tiers(s.ship(),progress);var engine=ShipDoctrine.engine_tiers(s.ship(),progress)
			valid=valid and shield>=last_s and engine>=last_e and shield<=d.shield and engine<=d.engine
			last_s=shield;last_e=engine
		s.level=120;s.weapon_id="pulse"
		valid=valid and s.weapon_stats().rays==d.rays and ShipDoctrine.shield_tiers(s.ship(),499)<d.shield and ShipDoctrine.engine_tiers(s.ship(),499)<d.engine
		valid=valid and last_s==d.shield and last_e==d.engine
		if s.ship().generation>0:
			var base=Catalog.SHIPS.values()[(s.ship().generation-1)%3]
			valid=valid and s.ship().specialty==base.specialty and is_equal_approx(s.ship().weapon_power,base.weapon_power*(1+s.ship().generation*.02))
		check(valid,"Hull "+id+" keeps its specialization and gradual research limits through galaxy100")
	var s=RunState.create();rich(s);var before=s.cargo.duplicate();var speed=s.maneuver_speed()
	check(s.upgrade_engine() and s.maneuver_speed()>speed and s.cargo.ferrite==before.ferrite-20,"Motor upgrade pays minerals and changes actual movement speed")
	before=s.serialize();check(not s.upgrade_engine() and s.serialize()==before,"Progress-locked motor purchase is atomic")
	s.shield_level=3;before=s.serialize();check(not s.upgrade_shield() and s.serialize()==before,"Fourth shield step waits for campaign progress without consuming minerals")
	s.cleared_stages=999;var capacity=s.max_shield();check(s.upgrade_shield() and is_equal_approx(s.max_shield()-capacity,2.5),"New shield steps use bounded gains after the legacy first three")
	s=RunState.create("aegis");s.galaxy=99;s.stage=9;s.cleared_stages=999;rich(s)
	while s.upgrade_shield():pass
	check(s.shield_level==50 and s.max_shield()<200,"Shield specialist can buy50 upgrades without runaway shield capacity")
	s.engine_level=50;s.reactor_level=250;s.shield=s.max_shield()*.42
	var shield_ratio=s.shield/s.max_shield();s.equip_ship("ravager")
	check(s.shield_level==50 and s.engine_level==50 and s.reactor_level==250 and is_equal_approx(s.max_shield(),114),"Changing hull keeps paid fleet research while applying the assault shield cap")
	check(is_equal_approx(s.shield/s.max_shield(),shield_ratio),"Switching hull does not refill shields")
	s=RunState.restore(s.serialize());s.equip_ship("aegis")
	check(s.shield_level==50 and is_equal_approx(s.max_shield(),197.75) and is_equal_approx(s.damage_power(),1+201*.025),"Save and return restore specialist capacity while capping reactor output on the guard hull")
	var legacy=s.serialize();legacy.schema=5;legacy.erase("engine_level");legacy.shield_level=3;legacy.reactor_level=201
	var restored=RunState.restore(legacy)
	check(restored.engine_level==0 and restored.shield_level==3 and restored.max_shield()==80.25,"Legacy saves preserve their first three shields and receive no free motor tiers")
	legacy.hull_refit=10;legacy.hull=97.5;restored=RunState.restore(legacy)
	check(is_equal_approx(restored.hull/restored.max_hull(),.5),"Legacy guard refits preserve the saved damage percentage when receiving their specialist hull gain")
	guard.hull_refit=102;guard.shield_level=50;attack.hull_refit=102;attack.shield_level=30
	check((guard.max_hull()+guard.max_shield())>(attack.max_hull()+attack.max_shield())*1.4,"The guard retains a substantial late-game durability tradeoff against assault firepower")
	var world=FlightWorld.new();root.add_child(world);world.set_physics_process(false)
	var distances=[]
	for id in ["kestrel","aegis","ravager"]:
		s=RunState.create(id);world.begin(s);quiet(world);world.player=Vector2(250,400);world.start_drag(0,Vector2(400,400));world.drag_current=Vector2(900,400)
		for i in 15:world.tick(1.0/60)
		distances.append(world.player.x-250)
		s.level=120;world.shots.clear();world.fire_weapon()
		check(world.shots.size()==s.doctrine().rays,id+" emits its real late-game number of primary projectiles")
	check(distances[0]>distances[2] and distances[2]>distances[1],"Identical touch gestures produce distinct scout, assault and guard acceleration")
	for id in ["aegis","ravager"]:
		for weapon in ["pulse","laser","plasma","magma","microwave"]:
			s=RunState.create(id);s.weapon_id=weapon;s.level=120;s.speed_level=100
			world.begin(s);quiet(world);world.player=Vector2(250,350)
			world.spawn_asteroid(950,{"r":112,"y":350});var target=world.entities[0];target.hp=1000000.0;target.v=Vector2.ZERO
			var potential=s.weapon_stats().damage*s.weapon_stats().rays;world.fire_weapon()
			for i in 80:world.tick(1.0/60)
			check(1000000.0-target.hp>=potential*.94,id+" "+weapon+" salvo reaches a boss-sized target at700 range (%.1f/%.1f)"%[1000000.0-target.hp,potential])
	s=RunState.create("ravager");world.begin(s);quiet(world);s.level=120
	for i in 198:world.shots.append({"dead":false})
	world.fire_weapon();check(world.shots.size()==200,"Six-direction assault salvos respect the200-shot limit at a nearly full pool")
	s=RunState.create("relic_003");s.level=120;world.begin(s);quiet(world);world.fire_weapon()
	check(s.weapon_stats().rays==3 and world.shots[0].source=="signature","Special cores retain their unique emitter shape rather than multiplying into six full emitters")
	world.queue_free()
	var field=ParallaxField.new();var size=Vector2(1600,900);var point=Vector2(.75,.8)
	var p0=field.object_position(point,1,size,0,.003,700);var p1=field.object_position(point,1,size,1,.003,700)
	var near0=field.object_position(point,2,size,0,.006,950);var near1=field.object_position(point,2,size,1,.006,950)
	check(near0.distance_to(near1)>p0.distance_to(p1)*4,"The large orbital structure scrolls independently and visibly faster than the planet")
	var a=field.object_position(Vector2.ZERO,2,size,100,.006,950)
	check(a.x>=-950 and a.x<=size.x+950,"Large landmarks wrap beyond their whole image extent")
	for path in ["ring-world-v1.png","orbital-ruin-v1.png"]:
		var image=load("res://assets/backgrounds/parallax/"+path).get_image()
		check(image!=null and image.get_pixel(0,0).a==0 and image.get_width()==1536,path+" is a separately renderable transparent image")
	var main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame
	main._on_action("start", "");main._on_action("ship","ravager");main.start_run();check(main.run.ship_id=="ravager","New campaign really starts with the selected assault hull")
	main._on_action("menu","");main._on_action("start", "");main._on_action("ship","aegis")
	check(main.ui.widgets.continue_button.text.contains("RAVAGER"),"Continue identifies the saved hull even when a different new-game hull is selected")
	main.finish_story();main.run.cargo={"ferrite":1000,"crystal":1000,"iridium":1000,"cobalt":1000};main.set_phase("hangar");main.ui.select_hangar_tab("maneuver")
	main.purchase("upgrade_engine")
	check(main.run.engine_level==1 and main.ui.widgets.engine_title.text.contains("1 / 36"),"Maneuver hangar tab purchases and displays the assault motor upgrade")
	main.queue_free();await process_frame;Catalog.ship_cache.clear();BossRoster.clear_cache();SignatureArsenal.cache.clear()
	print("REVISION11 TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
