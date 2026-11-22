class_name ExpeditionFlight
extends RefCounted
const Hull = preload("res://scripts/player_hull.gd")

static func setup(world) -> void:
	world.mission={"type":"expedition","nodes":[],"taken":0,"emitted":0,"next_node":3.0,"progress":0.0,"hp":100.0,"done":false,"failed":false,"age":0.0,"p":Vector2(world.bounds().x*.62,world.bounds().y*.5)}

static func terrain_travel(world, profile: Dictionary) -> float:
	var speed = float(profile.speed) if world.run.exploration.activity.has("min_duration") else 150.0
	return world.run.route_time * speed

static func corridor(world,x: float) -> Vector2:
	var profile = ExpeditionBiomes.for_world(world)
	var rect = ViewportLayout.flight_rect(world.get_viewport())
	return corridor_at(profile, rect, x + terrain_travel(world, profile), not world.run.exploration.activity.has("min_duration"))

static func corridor_at(profile: Dictionary, rect: Rect2, distance: float, legacy: bool) -> Vector2:
	# An in-flight 1.1 save keeps its old terrain until that sortie ends.
	if legacy:
		var seed = float(int(profile.seed) % 97)
		var center=rect.get_center().y+sin(distance*.0025+seed)*rect.size.y*.13+sin(distance*.006)*12
		var half=maxf(90,rect.size.y*(.30+sin(distance*.0013+seed)*.035))
		var ledge=pow(maxf(0,sin(distance*.009+seed)),10)*34
		return Vector2(center-half+ledge,center+half-ledge*.7)
	return ExpeditionBiomes.gap_at(profile, rect, distance)

static func surface_floor(world,x: float) -> float:
	var profile = ExpeditionBiomes.for_world(world)
	var rect = ViewportLayout.flight_rect(world.get_viewport())
	return floor_at(profile, rect, x + terrain_travel(world, profile), not world.run.exploration.activity.has("min_duration"))

static func floor_at(profile: Dictionary, rect: Rect2, distance: float, legacy: bool) -> float:
	if legacy:
		return rect.end.y - 12.0 - sin(distance * .003) * 22.0
	return ExpeditionBiomes.floor_at(profile, rect, distance)

static func tick(world,dt: float) -> void:
	var event: Dictionary = world.run.exploration.activity
	world.mission.age+=dt
	if event.type=="rescue":
		world.mission.p=companion(world) if world.mission.done else world.mission.p+Vector2(-12*dt,0)
		if not world.mission.done:
			world.mission.progress=clampf(world.mission.progress+(dt if world.player.distance_to(world.mission.p)<120 else -dt*.35),0,5)
		world.mission.done=world.mission.progress>=5 and world.mission.hp>0
		world.mission.failed=world.mission.hp<=0
		return
	if event.type=="probe":
		world.mission.p=Vector2(world.player.x+90,world.player.y+sin(world.mission.age)*18)
		world.mission.done=world.run.route_time>=float(event.duration)-1 and world.mission.hp>0
		world.mission.failed=world.mission.hp<=0
		return
	if world.mission.get("failed",false):return
	if world.run.route_time>=float(event.duration) and not world.mission.done:
		world.mission.failed=true;return
	if world.run.route_time>=world.mission.next_node and int(world.mission.emitted)<(7 if event.has("target") else 4):
		var x = world.bounds().x*.85
		var y = world.bounds().y*.5+sin(world.mission.emitted*2.2)*95
		if event.type=="cave":
			var gap = corridor(world,x); y=(gap.x+gap.y)*.5
		world.mission.nodes.append({"p":Vector2(x,y),"dead":false,"lane":.5+sin(world.mission.emitted*2.2)*(.34 if int(event.get("challenge",0))>=1 else 0)})
		world.mission.emitted+=1; world.mission.next_node+=14 if event.has("target") else 9
	for node in world.mission.nodes:
		node.p.x-=dt*75
		if event.type=="cave":
			var gap=corridor(world,node.p.x);node.p.y=lerpf(gap.x+44,gap.y-44,float(node.get("lane",.5)))
		else:node.p.y=minf(node.p.y,surface_floor(world,node.p.x)-85)
		if not node.dead and world.player.distance_to(node.p)<ExpeditionChallenge.profile(world.run).scan_radius:
			node.dead=true; world.mission.taken+=1
			world.sound.emit("pickup");world.burst(node.p,Color("c5a6ff"),8,80)
	world.mission.nodes=world.mission.nodes.filter(func(n):return not n.dead and n.p.x>-50)
	world.mission.done=world.mission.taken>=ExpeditionBiomes.target_count(event)

static func after_move(world) -> void:
	if not ExpeditionLog.active(world.run):return
	var type=str(world.run.exploration.activity.type)
	if type not in ["cave","surface"]:return
	var profile=ExpeditionBiomes.for_world(world)
	var rect=ViewportLayout.flight_rect(world.get_viewport())
	var travel=terrain_travel(world,profile)
	var legacy=not world.run.exploration.activity.has("min_duration")
	var low=INF
	var high=-INF
	# Keep every previously safe position while adding only the tiny rim grace.
	for scale in [1.0,Hull.DODGE_SCALE]:
		var lower=-INF
		var upper=INF
		for point in Hull.shape(world.run.ship_id).support:
			var offset=(Vector2(point)*scale).rotated(world.bank)
			var distance=world.player.x+offset.x+travel
			if type=="cave":
				var gap=corridor_at(profile,rect,distance,legacy)
				lower=maxf(lower,gap.x-offset.y);upper=minf(upper,gap.y-offset.y)
			else:upper=minf(upper,floor_at(profile,rect,distance,legacy)-offset.y)
		low=minf(low,lower);high=maxf(high,upper)
	if world.player.y<low or world.player.y>high:
		world.hurt((20 if type=="cave" else 18)*Campaign.damage_scale(world.run.galaxy,world.run.stage))
		world.player.y=clampf(world.player.y,low+1.0,high-1.0) if high>low+2.0 else (low+high)*.5

static func spawn(world) -> void:
	var type = str(world.run.exploration.activity.type)
	if world.spawn_timer<=0:
		if type in ["rescue","probe"]: world.spawn_asteroid()
		world.spawn_timer=2.7*(float(world.run.exploration.activity.duration)/44.0 if type=="rescue" else 1.0)/float(Difficulty.rules(world.run.difficulty_id).get("rocks",1.0))
	if world.drone_timer<=0:
		var challenge=ExpeditionChallenge.profile(world.run)
		var wave=int(world.mission.get("wave",0));world.mission.wave=wave+1
		var count=ExpeditionChallenge.wave_size(world.run,wave)
		for i in count:
			var before=world.entities.size()
			world.spawn_drone("leech" if type=="cave" else "manta" if type=="surface" else "interceptor")
			if world.entities.size()<=before:break
			var e=world.entities[-1]
			if type in ["surface","cave"]:
				var p=ExpeditionBiomes.for_world(world)
				e.species=p.index;e.species_color=p.accent;e.species_seed=p.seed
				e.species_habitat=p.kind;e.species_cave=p.cave
				e.species_light=p.light
				e.motion=["glide","dive","swarm","hop","orbit","skitter"][p.index]
				adjust_enemy(world,e)
			e.hp*=challenge.health;e.max_hp=e.hp
			e.expedition_attack=challenge.attack
		world.drone_timer=ExpeditionChallenge.spawn_interval(world.run)/float(Difficulty.rules(world.run.difficulty_id).get("drones",1.0))

static func inside(world,at: Vector2) -> bool:
	if not ExpeditionLog.active(world.run) or world.run.exploration.activity.type!="cave":return true
	var gap=corridor(world,at.x)
	return at.y>gap.x and at.y<gap.y

static func adjust_enemy(world,entity: Dictionary) -> void:
	if not ExpeditionLog.active(world.run):return
	var type=str(world.run.exploration.activity.type)
	if entity.has("motion"):
		var age=float(entity.age);var h=ViewportLayout.flight_rect(world.get_viewport()).size.y
		match str(entity.motion):
			"dive":entity.p.y=entity.base_y+sin(age*2+entity.phase)*h*.18
			"swarm":entity.p.y=entity.base_y+sin(age*3.4+entity.phase)*h*.08
			"hop":entity.p.y=entity.base_y-absf(sin(age*1.8))*h*.16
			"orbit":entity.p.y=entity.base_y+sin(age*2.6)*h*.13
			"skitter":entity.p.y=entity.base_y+sin(age*4)*h*.055
	if type=="cave":
		var gap=corridor(world,entity.p.x)
		entity.p.y=clampf(entity.p.y,gap.x+25,gap.y-25)
	elif type=="surface":entity.p.y=minf(entity.p.y,surface_floor(world,entity.p.x)-32)

static func shot(world,at: Vector2,angle: float,damage: float) -> void:
	if world.shots.size()>=190: return
	world.shots.append({"p":at,"previous":at,"v":Vector2.from_angle(angle)*1100,"kind":"pulse","width":4.0,"length":25.0,"life":1.8,"travel":0.0,"previous_travel":0.0,"damage":damage,"remaining":1,"hits":[],"dead":false,"source":"support"})

static func gear_tick(world,dt: float) -> void:
	world.support_timer-=dt;world.lattice_cooldown=maxf(0,world.lattice_cooldown-dt)
	var state = world.run
	if state.in_belt or world.support_timer>0: return
	var id = str(state.exploration.active_gear)
	var tier = ExpeditionLog.gear_tier(state)
	var stats: Dictionary = state.weapon_stats()
	var dps = stats.damage*stats.rays/stats.interval
	if id=="wingmate" and tier>0:
		shot(world,world.player+Vector2(-35,-50),0,dps*(.12+tier*.006)*.9)
		world.support_timer=.9
	elif id=="prism" and tier>0:
		for side in [-1,1]:shot(world,world.player+Vector2(14,side*9),side*.18,dps*(.065+tier*.0035))
		world.support_timer=1.1
	elif id=="repulsor" and tier>0:
		for projectile in world.enemy_shots:
			if not projectile.dead and projectile.get("delay",0)<=0 and world.player.distance_to(projectile.p)<140:
				projectile.dead=true;world.burst(projectile.p,Color("8ecaff"),5,80)
				world.support_timer=maxf(3.2,6.4-tier*.2);break
		if world.support_timer<=0:world.support_timer=.12
	elif id=="broadside" and tier>0:
		for side in [-1,1]: shot(world,world.player+Vector2(0,side*24),side*PI*.45,dps*(.06+tier*.004)*.8)
		world.support_timer=1.6

static func companion(world) -> Vector2:
	var rect = ViewportLayout.flight_rect(world.get_viewport())
	return (world.player+Vector2(-78,-65)).clamp(rect.position+Vector2(15,20),rect.end-Vector2(15,20))

static func friendly_hit(world,previous: Vector2,at: Vector2,damage: float,radius: float=0) -> bool:
	if ExpeditionLog.active(world.run) and world.run.exploration.activity.type in ["probe","rescue"] and not world.mission.failed:
		if Geometry2D.get_closest_point_to_segment(world.mission.p,previous,at).distance_to(world.mission.p)<30+radius:
			world.mission.hp=maxf(0,world.mission.hp-minf(18,damage));return true
	var passenger: Dictionary = world.run.exploration.passenger
	if not passenger.is_empty() and Geometry2D.get_closest_point_to_segment(companion(world),previous,at).distance_to(companion(world))<22+radius:
		passenger.hp-=minf(18,damage)
		if passenger.hp<=0:
			world.explosion(companion(world),38);passenger.clear();world.notice.emit(ExpeditionText.t("failure"))
		return true
	return false

static func salvage_chance(world) -> float:
	if not ExpeditionLog.active(world.run): return 1.0
	var duration = maxf(1.0, float(world.run.exploration.activity.get("duration", 124.0)))
	var interval = ExpeditionChallenge.spawn_interval(world.run)
	var waves = maxi(1, ceili(maxf(0.0, duration - 7.0) / interval))
	var enemies = ExpeditionChallenge.planned_enemies(world.run, waves)
	# Budget six normal salvage payouts across the entire planned sortie.
	return minf(.75, 6.0 / enemies)

static func salvage_allowed(world) -> bool:
	if not ExpeditionLog.active(world.run): return true
	if world.rng.randf() >= salvage_chance(world): return false
	world.mission.salvage_kills = int(world.mission.get("salvage_kills", 0)) + 1
	return true
