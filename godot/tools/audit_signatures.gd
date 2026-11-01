extends SceneTree
var rows: Array[String] = ["hull,form,trait,distance,potential_dps,measured_dps,relative_output,max_shots"]
func _initialize() -> void: call_deferred("audit")
func audit() -> void:
	var world = FlightWorld.new(); root.add_child(world); world.set_physics_process(false); world.set_process(false)
	var no_output = []; var max_shots = 0; var worst = 1.0; var worst_id = ""
	for n in range(1,101):
		var best = 0.0
		for distance in [350.0,700.0]:
			var state=RunState.create("relic_%03d" % n); state.galaxy=99; state.stage=9; state.cleared_stages=999; state.level=120; state.speed_level=100; state.reactor_level=199; state.signature_bank[state.ship_id]=3
			world.begin(state); world.entities.clear(); world.spawn_timer=1000; world.drone_timer=1000; world.hazard_timer=1000; world.gate_timer=1000; world.invulnerable=10000
			world.spawn_asteroid(world.player.x+distance,{"y":world.player.y,"r":108,"split":true}); var target=world.entities[0]; target.v=Vector2.ZERO; target.hp=1000000000.0
			var peak=0
			for i in 120: world.tick(1.0/60); peak=maxi(peak,world.shots.size()); world.particles.clear(); world.explosions.clear()
			var hp=target.hp
			for i in 360: world.tick(1.0/60); peak=maxi(peak,world.shots.size()); world.particles.clear(); world.explosions.clear()
			var measured=(hp-target.hp)/6.0; var stats=state.weapon_stats(); var potential=stats.damage*stats.rays/stats.interval
			var fraction=measured/potential; best=maxf(best,fraction); max_shots=maxi(max_shots,peak)
			var p=SignatureArsenal.profile(n)
			rows.append("%s,%s,%s,%d,%.3f,%.3f,%.3f,%d" % [state.ship_id,SignatureArsenal.FORMS[p.form],SignatureArsenal.TRAITS[p.trait],distance,potential,measured,fraction,peak])
		if best <= 0: no_output.append(n)
		if best < worst: worst=best; worst_id="relic_%03d" % n
	var folder=ProjectSettings.globalize_path("res://tests/.tmp/economy08"); DirAccess.make_dir_recursive_absolute(folder)
	var file=FileAccess.open(folder.path_join("signatures.csv"),FileAccess.WRITE); file.store_string("\n".join(rows)); file.close()
	print(JSON.stringify({"live_firing_cases":rows.size()-1,"non_firing_hulls":no_output,"worst_best_range_output":worst,"worst_hull":worst_id,"peak_live_shots":max_shots,"method":"live 60 Hz projectile updates; stationary boss-sized target at two ranges, 2 s warmup and 6 s measurement; no enemy return fire"}))
	world.queue_free(); await process_frame; Catalog.ship_cache.clear(); SignatureArsenal.cache.clear(); quit(1 if no_output.size()>0 or max_shots>200 or worst < .65 else 0)
