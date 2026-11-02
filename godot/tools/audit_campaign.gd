extends SceneTree

# Economic projection, not a claim that a bot played the 70-hour campaign.
# Samples actual asteroid drops, then models destruction/pickup rates and paid upgrades.
var rows: Array[String] = ["profile,seed,start,fleet,difficulty,galaxy,power,speed,reactor,refit,ferrite,crystal,iridium,cobalt,boss_seconds,repair_shortfalls"]
var summaries: Array = []
var drops: Dictionary = {}
var world: FlightWorld

func _initialize() -> void:
	call_deferred("audit")

func audit() -> void:
	world = FlightWorld.new(); root.add_child(world)
	for g in 100:
		var sample = RunState.create(); sample.galaxy = g; sample.stage = 4; sample.route = 0; world.begin(sample)
		var total = Catalog.inventory()
		for i in 200:
			world.entities.clear(); world.minerals.clear(); world.particles.clear(); world.explosions.clear(); world.special_delay = 100
			world.spawn_asteroid(900); world.destroy(world.entities[-1],false)
			for ore in world.minerals: total[ore.type] += ore.value
		drops[g] = {}
		for key in total: drops[g][key] = total[key] / 200.0
	for profile in [{"name":"temkinli","destroy":.35,"pickup":.40,"damage":.30,"mission":.45},{"name":"orta","destroy":.55,"pickup":.60,"damage":.18,"mission":.65},{"name":"usta","destroy":.75,"pickup":.75,"damage":.10,"mission":.85}]:
		for seed in [17813,91441,77383]:
			for keep in [true,false]:
				for starter in ["kestrel","aegis","ravager"]:
					for mode in Difficulty.ORDER: simulate(profile,seed,keep,starter,mode)
	var folder = ProjectSettings.globalize_path("res://tests/.tmp/economy_final"); DirAccess.make_dir_recursive_absolute(folder)
	var file = FileAccess.open(folder.path_join("economy.csv"),FileAccess.WRITE); file.store_string("\n".join(rows)); file.close()
	file = FileAccess.open(folder.path_join("summary.json"),FileAccess.WRITE); file.store_string(JSON.stringify({"method":"actual loot samples; assumed destruction/pickup, damage and optional mission success; potential boss DPS with shape coverage; no movement or human playtime simulation", "scenarios":summaries},"  ")); file.close()
	for summary in summaries: print(JSON.stringify(summary))
	print("ECONOMY AUDIT: %d scenarios, %d galaxy checkpoints" % [summaries.size(),rows.size()-1])
	world.queue_free(); await process_frame; Catalog.ship_cache.clear(); SignatureArsenal.cache.clear(); quit()

func simulate(profile: Dictionary, seed: int, keep: bool, starter: String, mode: String = "standard") -> void:
	var state = RunState.create(starter,{},mode); var fractions = {"ferrite":0.0,"crystal":0.0,"iridium":0.0,"cobalt":0.0}
	var random = RandomNumberGenerator.new(); random.seed = seed
	var low = INF; var high = 0.0; var shortfalls = 0; var first_max = -1; var checkpoints = []
	for g in 100:
		state.galaxy = g
		if not keep and g > 0:
			state.equip_ship("relic_%03d" % g)
			state.store_weapon(); state.weapon_id = "hybrid"; state.load_weapon()
		for s in 10:
			state.stage = s; state.cleared_stages = g*10+s
			var rocks = 0.0
			for leg in 4:
				var interval = maxf(.60,1.25-leg*.08-s*.022-minf(.18,g*.004))
				rocks += Campaign.route(g,s,leg).duration / interval
			var ore_bonus = 1.29 if Scenario.mission(g,s) == "ore" else 1.0
			for key in fractions:
				fractions[key] += drops[g][key]*rocks*profile.destroy*profile.pickup*ore_bonus*random.randf_range(.8,1.2)
				var gained = int(fractions[key]); fractions[key] -= gained; state.collect(key,gained)
			# Drones and stage rewards use the live game's actual value/yield rules.
			state.collect("ferrite",16*state.mineral_yield()); state.collect("crystal",8*state.mineral_yield()); state.collect("iridium",2*state.mineral_yield())
			state.collect("iridium",int(12*profile.destroy*profile.pickup)*state.mineral_yield())
			if s == 9: state.collect("cobalt",3*state.mineral_yield())
			if Scenario.mission(g,s) in ["rescue","escort","relay"] and random.randf() < profile.mission:
				state.collect("ferrite",12*state.mineral_yield()); state.collect("crystal",8*state.mineral_yield())
			state.hull = maxf(1,state.hull-state.max_hull()*profile.damage*Difficulty.rules(mode).damage)
			state.shield = state.max_shield()*maxf(.2,1-.4*Difficulty.rules(mode).damage)
			if not state.repair(): shortfalls += 1
			state.recharge()
			while state.upgrade_weapon(): pass
			while state.upgrade_speed(): pass
			while state.upgrade_missile(): pass
			while state.upgrade_side(): pass
			while state.upgrade_magnet(): pass
			while state.upgrade_shield(): pass
			while state.upgrade_engine(): pass
			while state.upgrade_reactor(): pass
			if s%3 == 0: state.upgrade_refit()
			if not keep: state.upgrade_signature()
			if s == 9: state.send_aid()
			var stats = state.weapon_stats()
			var coverage = 1.0 if keep or g == 0 else [1.0,.95,.8,.70,.65,.85,.95,1.0,.90,.75][(g-1)%10]
			var dps = stats.damage*stats.rays/stats.interval*coverage
			if state.missile_level > 0: dps += state.missile_stats().damage*state.missile_stats().count/state.missile_stats().interval*state.damage_power()
			var seconds = Campaign.boss_health(g,s)*Difficulty.rules(mode).health/dps
			low = minf(low,seconds); high = maxf(high,seconds)
			if state.level == Armory.MAX_POWER and state.speed_level == Armory.MAX_SPEED and first_max < 0: first_max = g+1
			if s == 9:
				rows.append("%s,%d,%s,%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%.2f,%d" % [profile.name,seed,starter,"original" if keep else "rewards",mode,g+1,state.level,state.speed_level,state.reactor_level,state.hull_refit,state.cargo.ferrite,state.cargo.crystal,state.cargo.iridium,state.cargo.cobalt,seconds,shortfalls])
				if g in [0,9,24,49,74,98,99]: checkpoints.append({"g":g+1,"power":state.level,"speed":state.speed_level,"reactor":state.reactor_level,"engine":state.engine_level,"shield":state.shield_level,"ttk":snappedf(seconds,.1)})
	var summary = {"difficulty":mode,"profile":profile.name,"seed":seed,"fleet":"original" if keep else "rewards","starter":starter,"boss_min":snappedf(low,.1),"boss_max":snappedf(high,.1),"repair_shortfalls":shortfalls,"first_full_weapon_galaxy":first_max,"checkpoints":checkpoints}
	summaries.append(summary)
