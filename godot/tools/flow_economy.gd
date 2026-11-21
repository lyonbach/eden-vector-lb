extends RefCounted
# Economic projection only. A deterministic mean replaces unplayed normal loot.
# Real piloting, dodge success, rare discoveries and reflexes are not simulated.
const PICKUP=.60
const DESTROY=.55
var pickup_fraction=PICKUP
var mean_drop:Dictionary={}
var base_weights={"ferrite":.5,"crystal":.33,"iridium":.14,"cobalt":.03}
var samples=0

func calibrate(tree: SceneTree) -> void:
	if not mean_drop.is_empty():return
	var w=FlightWorld.new();tree.root.add_child(w);w.set_physics_process(false);w.set_process(false);w.set_process_input(false);w.set_process_unhandled_input(false)
	var s=RunState.create();s.stage=4;s.route=0;w.begin(s)
	var totals={"ferrite":0.0,"crystal":0.0,"iridium":0.0,"cobalt":0.0}
	for i in 4096:
		w.entities.clear();w.minerals.clear();w.particles.clear();w.explosions.clear();w.special_delay=10000
		w.spawn_asteroid(900);w.destroy(w.entities[0],true)
		for e in w.entities.duplicate():
			if not e.dead:w.destroy(e,false)
		for ore in w.minerals:totals[ore.type]+=ore.value
	for key in totals:mean_drop[key]=totals[key]/4096.0
	samples=4096;w.queue_free()

static func count_events(seconds: float,timer: float,interval: float) -> int:
	return 0 if seconds<=maxf(0,timer) else ceili((seconds-maxf(0,timer)) / maxf(.1,interval))

static func potential(state) -> float:
	var gun=state.weapon_stats()
	var dps=float(gun.damage)*gun.rays/gun.interval
	if state.missile_level>0:
		var missile=state.missile_stats();dps+=missile.damage*missile.count/missile.interval*state.damage_power()
	return maxf(1,dps)

static func key(state) -> String:
	return "%d:%d:%d:%d:%s"%[state.galaxy,state.stage,state.route,state.deaths,"belt" if state.in_belt else str(state.exploration.activity.get("key","main"))]

func estimate(w) -> Dictionary:
	var s=w.run
	var duration=float(s.route_spec().duration)
	var remaining=maxf(0,duration-s.route_time)
	var fraction=remaining/maxf(1,duration)
	var ore={"ferrite":0.0,"crystal":0.0,"iridium":0.0,"cobalt":0.0}
	var result={"key":key(s),"ore":ore,"remaining":remaining,"fraction":fraction,"wear":s.max_hull()*.03*fraction,"boss_seconds":0.0,"success":true,"blocked":false}
	if s.in_belt:
		result.wear=s.max_hull()*.04*fraction;return result
	var optional=ExpeditionLog.active(s)
	var type=str(s.exploration.activity.get("type",""))
	var interval=EncounterRates.asteroids(s)
	var flow=EncounterRates.asteroid_health(s,45)/interval
	# Estimate ordinary destruction from firepower; spending on a weak build matters.
	var destruction=minf(DESTROY,potential(s)*.9/maxf(1,flow))
	var multiplier=float(s.mineral_yield())*(2 if w.mission.get("type")=="ore" else 1)
	var rocks=count_events(remaining,w.spawn_timer,interval) if not optional else 0
	var enemies=float(count_events(remaining,w.drone_timer,EncounterRates.drones(s))*EncounterRates.wave_size(s))
	if optional:
		var spawn_interval=2.7*(duration/44.0 if type=="rescue" else 1.0)/float(Difficulty.rules(s.difficulty_id).get("rocks",1.0))
		rocks=count_events(remaining,w.spawn_timer,spawn_interval) if type in ["rescue","probe"] else 0
		var waves=count_events(remaining,w.drone_timer,ExpeditionChallenge.spawn_interval(s)/float(Difficulty.rules(s.difficulty_id).get("drones",1.0)))
		var wave_index=int(w.mission.get("wave",0))
		var extra=(wave_index+waves)/3-wave_index/3 if ExpeditionChallenge.profile(s).active else 0
		enemies=(waves+extra)*ExpeditionFlight.salvage_chance(w)
		result.wear=s.max_hull()*.12*fraction
		result.success=outcome(s, "excursion")
	if s.route==3 and not optional:
		var boss=w.get_boss()
		var hp=float(boss.hp) if not boss.is_empty() else Campaign.boss_health(s.galaxy,s.stage)*Difficulty.boss_multiplier(s)
		var full=float(boss.max_hp) if not boss.is_empty() else hp
		var eta=hp/(potential(s)*.72)
		result.boss_seconds=eta
		result.remaining+=eta
		result.blocked=eta>180
		result.wear=s.max_hull()*.09*clampf(sqrt(eta/45.0),.65,2)*hp/maxf(1,full)
		if w.boss_spawned:rocks=0;enemies=0
		if s.galaxy>0 or s.stage>=4 or Difficulty.rank(s)>0:enemies+=minf(18,eta/10.0*float(Difficulty.rules(s.difficulty_id).get("drones",1.0)))
	for ore_type in ore:
		ore[ore_type]+=mean_drop.get(ore_type,0.0)*Economy.ore_weights(s)[ore_type]/base_weights[ore_type]*rocks*destruction*pickup_fraction*multiplier
	# The planned giant replaces one ordinary spawn; skipping does not grant its
	# full reward as if the player had spent time mining it.
	var giant_at = EncounterRates.motherlode_time(s)
	if rocks > 0 and giant_at >= 0 and not w.motherlode_spawned and remaining > maxf(0, giant_at - s.route_time) + 2:
		var giant_effort = minf(destruction, potential(s) / maxf(1, EncounterRates.asteroid_health(s, 112) * 3.4))
		for ore_type in ore:
			ore[ore_type] += Economy.ore_weights(s)[ore_type] * 6 * giant_effort * pickup_fraction * multiplier
	for entity in w.entities:
		if entity.dead or entity.kind=="boss":continue
		if entity.kind=="asteroid":
			var grade=int(entity.get("vein",1))
			var amount:float=10 if entity.get("motherlode",false) else 6 if grade==3 else 2 if grade>0 else 0
			if entity.get("split",false):amount*=.18
			ore[entity.ore]+=amount*destruction*pickup_fraction*multiplier
		else:
			var actual=Economy.mean_enemy(s,entity.kind)
			var salvage=ExpeditionFlight.salvage_chance(w) if optional else 1.0
			ore.ferrite+=actual.ferrite*destruction*pickup_fraction*multiplier*salvage
			ore.iridium+=actual.iridium_chance*destruction*pickup_fraction*multiplier*salvage
	var recipe=Economy.mean_enemy(s,"manta" if optional else "")
	ore.ferrite+=enemies*recipe.ferrite*destruction*pickup_fraction*multiplier
	ore.iridium+=enemies*recipe.iridium_chance*destruction*pickup_fraction*multiplier
	for mineral in w.minerals:
		if not mineral.dead:ore[mineral.type]+=float(mineral.value)*pickup_fraction
	return result

static func outcome(state,label: String) -> bool:
	var random=RandomNumberGenerator.new()
	random.seed=Campaign.encounter_seed(state.galaxy,state.stage,state.route+13)+label.hash()
	return random.randf()<.65

static func award(state,result: Dictionary) -> Dictionary:
	var log:Dictionary=state.story_state.get("flow_test",{})
	var claimed:Dictionary=log.get("claimed",{})
	if claimed.has(result.key):return {}
	var fractions:Dictionary=log.get("fractions",{})
	var gain=Catalog.inventory()
	for mineral in gain:
		var total=float(fractions.get(mineral,0))+float(result.ore[mineral])
		gain[mineral]=floori(total);fractions[mineral]=total-gain[mineral]
		state.collect(mineral,gain[mineral])
	claimed[result.key]=true;log.claimed=claimed;log.fractions=fractions
	log.steps=int(log.get("steps",0))+1;log.last=gain;state.story_state.flow_test=log
	return gain

static func apply_wear(state,result: Dictionary) -> bool:
	var shield=state.shield
	state.shield=0
	var dead=state.take_damage(float(result.wear))
	state.shield=maxf(0,shield-state.max_shield()*.1*float(result.fraction))
	return dead
