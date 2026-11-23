extends SceneTree
var passed=0
var failed=0
func check(ok:bool,title:String):
	if ok:passed+=1;print("PASS ",title)
	else:failed+=1;push_error("FAIL "+title)
func _initialize():call_deferred("tests")
func tests():
	SaveStore.directory_override="res://tests/.tmp/revision09";SaveStore.write("profile",{})
	var names={};var captain_names={};var loadouts={};var portrait_paths={};var ship_paths={}
	for n in 100:
		var ship=Catalog.ship_spec("relic_%03d"%(n+1));names[ship.title]=true
		var spec=Campaign.boss(n);captain_names[spec.short_name]=true
		loadouts[str(spec.weapon.primary)+":"+str(spec.weapon.system)]=true
		portrait_paths[BossRoster.portrait(n).resource_path]=true;ship_paths[BossRoster.ship_art(n).resource_path]=true
	check(names.size()==100 and FleetNames.REWARDS.all(func(n):return not n.contains("001")),"All 100 reward hulls have separate non-numbered display names")
	check(captain_names.size()==100 and Campaign.boss(0).short_name=="VARKON" and Campaign.boss(1).short_name=="ORVEX","One hundred captains retain the established first story identities")
	check(loadouts.size()==100 and portrait_paths.size()==100 and ship_paths.size()==100,"Every galaxy maps to its own weapon pairing, portrait and hull asset")
	var state=RunState.create("relic_070");state.level=62;state.speed_level=50;state.store_weapon();var restored=RunState.restore(state.serialize())
	check(restored.ship_id=="relic_070" and restored.level==62 and restored.ship().title==FleetNames.REWARDS[69],"Renaming display names does not change save identifiers or investments")
	var world=FlightWorld.new();root.add_child(world);world.set_physics_process(false)
	var snapshots={};var peak=0
	for g in 100:
		state=RunState.create();state.galaxy=g;state.stage=4;world.begin(state);world.entities.clear();world.spawn_boss()
		var boss=world.get_boss();boss.p=Vector2(1100,500);boss.age=5.2
		for volley in 3:world.enemy_attack(boss)
		var description=[]
		for shot in world.enemy_shots:description.append([shot.v,shot.p-boss.p,shot.look,shot.get("delay",0),shot.get("homing"),shot.get("homing_turn"),shot.get("curve"),shot.get("split"),shot.get("brake"),shot.get("pulse")])
		snapshots[str(description)+str(world.hazards.size())]=true
		peak=maxi(peak,world.enemy_shots.size());check(world.enemy_shots.size()>0 and world.enemy_shots.size()<=160,"Galaxy %03d emits its real bounded boss loadout"%(g+1))
	check(snapshots.size()==100,"All 100 boss pairings have distinct physics/timing configurations beyond paint")
	state=RunState.create();state.galaxy=25;world.begin(state);world.entities.clear();world.spawn_boss();var boss=world.get_boss();boss.p=Vector2(1100,500)
	world.enemy_attack(boss);var guided=world.enemy_shots.filter(func(s):return s.get("homing",false))[0];guided.age=.6;var direction=guided.v
	world.player=Vector2(300,700);BossArsenal.update(world,guided,.2)
	check(guided.v.angle()!=direction.angle(),"Guided boss torpedoes physically turn toward the player")
	state.galaxy=40;world.begin(state);world.entities.clear();world.spawn_boss();boss=world.get_boss();boss.p=Vector2(1100,500);world.enemy_attack(boss)
	var splitter=world.enemy_shots[0];splitter.age=1.2;var count=world.enemy_shots.size();BossArsenal.update(world,splitter,.02)
	check(splitter.dead and world.enemy_shots.size()==count+2 and not world.enemy_shots[-1].split,"Splitter projectile creates two non-recursive children")
	world.enemy_shots.clear();world.spawn_boss();boss=world.get_boss();boss.p=Vector2(1100,500)
	for i in 80:world.enemy_attack(boss)
	check(world.enemy_shots.size()==160 and world.hazards.size()<=4,"Repeated boss volleys remain under projectile and beam caps")
	state=RunState.create();state.galaxy=80;state.stage=5;world.begin(state);world.entities.clear();world.spawn_boss();boss=world.get_boss();boss.p=Vector2(1100,500);world.enemy_attack(boss)
	var future=world.enemy_shots.filter(func(s):return s.delay>0)
	check(not future.is_empty(),"Echo boss visibly queues a delayed half-volley")
	world.hit(boss,1000000000)
	check(future.all(func(s):return s.dead),"A defeated boss cannot launch its still-charging shots afterward")
	state.galaxy=1;world.begin(state);world.entities.clear();world.spawn_boss();boss=world.get_boss();world.enemy_attack(boss);world.hit(boss,1000000000)
	check(world.hazards.all(func(h):return h.life==0 or h.warning<=0),"A defeated boss cancels its still-charging beams as well")
	state=RunState.create();state.stage=8;world.begin(state);world.entities.clear();world.spawn_boss();world.particles.clear();world.explosions.clear()
	world.spawn_drone("drone");var guard=world.entities[-1];world.hit(world.get_boss(),1000000000)
	check(world.explosions.is_empty() and world.defeated_boss.get("retreating",false) and world.escape_actor.is_empty(),"A stage-nine boss is damaged without a fireball while cleanup waits")
	var snap=world.snapshot();world.restore(state,snap);world.active=true
	check(world.defeated_boss.retreating,"Damaged retreat state survives saving")
	for e in world.entities:
		if not e.dead:e.dead=true
	world.enemy_shots.clear();world.hazards.clear();world.finish_transition_if_clear()
	check(not world.escape_actor.is_empty() and world.escape_actor.retreating and world.explosions.is_empty(),"Early boss escapes intact after the final guard clears")
	state.stage=9;world.begin(state);world.entities.clear();world.spawn_boss();world.explosions.clear();world.hit(world.get_boss(),1000000000)
	check(BossCollapse.active(world) and world.explosions.is_empty(), "The tenth encounter begins the visible hull breakdown")
	BossCollapse.tick(world, BossCollapse.DURATION)
	check(world.explosions.any(func(e):return e.heavy and e.r==190) and world.escape_actor.is_empty(),"Only the tenth encounter completely explodes the boss hull")
	state=RunState.create();world.begin(state);world.entities.clear();world.particles.clear();world.spawn_asteroid(800,{"r":61,"y":400});var before_rng=world.rng.state
	world.rock_debris(Vector2(800,400),61,"carbon")
	check(world.rng.state==before_rng,"Cosmetic stone debris cannot alter loot or encounter randomness")
	var chips=world.particles.filter(func(p):return p.get("rock_chip",false))
	check(chips.size()>=8 and chips.all(func(p):return p.size<=2.3 and p.life<.7),"Stone chips are tiny short-lived cosmetics rather than asteroid entities")
	world.particles.clear();world.destroy(world.entities[0],false)
	check(world.particles.any(func(p):return p.get("rock_chip",false)) and world.particles.any(func(p):return p.get("rock_dust",false)),"Asteroid destruction emits stone chips and subtle dust")
	for i in 100:world.rock_debris(Vector2(800,400),65,"ice")
	check(world.particles.size()<=450,"Repeated asteroid debris respects the mobile particle cap")
	world.tick_effects(2);check(world.particles.is_empty(),"Tiny debris expires without delaying transitions")
	world.queue_free();await process_frame;Catalog.ship_cache.clear();BossRoster.clear_cache();SignatureArsenal.cache.clear()
	print("REVISION 09 TESTS: %d passed, %d failed; peak per three-volley sample %d"%[passed,failed,peak]);quit(1 if failed else 0)
