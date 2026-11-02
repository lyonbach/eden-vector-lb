extends SceneTree
func _initialize():call_deferred("audit")
func audit():
	var world=FlightWorld.new();root.add_child(world);world.set_physics_process(false);world.set_process(false)
	var rows:Array[String]=["hull,weapon,mod,distance,potential_dps,measured_dps,relative_output,peak_shots"]
	var worst=INF;var peak_all=0;var failed=0
	for id in ["kestrel","aegis","ravager"]:
		for weapon in ["pulse","laser","plasma","magma","microwave"]:
			for modded in [false,true]:
				for distance in [350,700]:
					var s=RunState.create(id);s.weapon_id=weapon;s.level=120;s.speed_level=100;s.reactor_level=s.doctrine().reactor;s.galaxy=99;s.stage=9;s.cleared_stages=999
					s.side_level=3;s.missile_level=3;s.weapon_mods[s.weapon_key()]=modded
					world.begin(s);world.entities.clear();world.spawn_timer=1000;world.drone_timer=1000;world.hazard_timer=1000;world.gate_timer=1000;world.invulnerable=10000
					world.spawn_asteroid(world.player.x+distance,{"y":world.player.y,"r":108,"split":true});var target=world.entities[0];target.v=Vector2.ZERO;target.hp=1000000000.0
					var peak=0
					for i in 120:world.tick(1.0/60);peak=maxi(peak,world.shots.size());world.particles.clear();world.explosions.clear()
					var hp=target.hp
					for i in 360:world.tick(1.0/60);peak=maxi(peak,world.shots.size());world.particles.clear();world.explosions.clear()
					var measured=(hp-target.hp)/6;var stats=s.weapon_stats();var potential=stats.damage*stats.rays/stats.interval+s.missile_stats().damage*s.missile_stats().count/s.missile_stats().interval*s.damage_power()
					var fraction=measured/potential;worst=minf(worst,fraction);peak_all=maxi(peak_all,peak)
					if fraction<.80 or peak>200:failed+=1
					rows.append("%s,%s,%s,%d,%.3f,%.3f,%.3f,%d"%[id,weapon,modded,distance,potential,measured,fraction,peak])
	var folder=ProjectSettings.globalize_path("res://tests/.tmp/economy11");DirAccess.make_dir_recursive_absolute(folder)
	var file=FileAccess.open(folder.path_join("fleet_fire.csv"),FileAccess.WRITE);file.store_string("\n".join(rows));file.close()
	print("FLEET FIRE AUDIT: %d cases; failures=%d; lowest relative damage=%.3f; peak=%d/200"%[rows.size()-1,failed,worst,peak_all])
	world.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();quit(1 if failed else 0)
