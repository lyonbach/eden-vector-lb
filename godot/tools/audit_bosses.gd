extends SceneTree
func _initialize():call_deferred("audit")
func audit():
	var world=FlightWorld.new();root.add_child(world);world.set_physics_process(false);world.set_process(false)
	var failures=0;var peak=0;var slowest=0.0
	for sample in 300:
		var g=sample%100
		var state=RunState.create("kestrel",{},Difficulty.ORDER[sample/100]);state.galaxy=g;state.stage=9;state.route=3;world.begin(state);world.entities.clear();world.spawn_boss()
		var boss=world.get_boss();boss.p=Vector2(world.bounds().x-270,world.bounds().y*.5);boss.age=5.2;boss.hp=boss.max_hp*.4
		world.fire_timer=1000;world.spawn_timer=1000;world.drone_timer=1000;world.hazard_timer=1000;world.gate_timer=1000;world.invulnerable=1000
		for i in 3:world.enemy_attack(boss)
		peak=maxi(peak,world.enemy_shots.size());world.hit(boss,1000000000)
		var elapsed=0.0
		while world.active and elapsed<10:
			world.tick(.05);elapsed+=.05;peak=maxi(peak,world.enemy_shots.size())
			world.tick_effects(.05)
		if world.active or not world.defeated_boss.is_empty() or world.enemy_shots.any(func(s):return not is_finite(s.p.x) or not is_finite(s.p.y)):failures+=1
		slowest=maxf(slowest,elapsed)
		if world.enemy_shots.size()>160:failures+=1
	print("BOSS CLEANUP AUDIT: 300 enraged loadouts across 3 difficulties; failures=%d; peak shots=%d/160; slowest final-threat cleanup=%.2fs"%[failures,peak,slowest])
	world.queue_free();await process_frame;Catalog.ship_cache.clear();BossRoster.clear_cache();SignatureArsenal.cache.clear();quit(1 if failures else 0)
