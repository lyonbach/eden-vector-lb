class_name Economy
extends RefCounted

# Guaranteed fabrication stock at the three ordinary maintenance stops.
# Steeper early attrition receives more support before a build has tools to absorb it.
const EARLY_RESUPPLY := {
	"explorer": Vector2i(10, 5), "standard": Vector2i(6, 4),
	"veteran": Vector2i(6, 4), "hardest": Vector2i(10, 5),
	"extreme": Vector2i(12, 5), "insane": Vector2i(15, 6),
	"hell": Vector2i(17, 6), "impossible": Vector2i(19, 7),
}

static func maintenance_resupply(state) -> Dictionary:
	var early: Vector2i = EARLY_RESUPPLY[Difficulty.valid(state.difficulty_id)]
	var taper := 1.0 - smoothstep(5.0, 300.0, state.galaxy * Campaign.STAGES + state.stage)
	var sustained_ferrite := maxf(2.0, early.x * .34)
	return {"ferrite": roundi(lerpf(sustained_ferrite, early.x, taper)), "crystal": roundi(lerpf(2.0, early.y, taper))}

static func award_maintenance_resupply(state) -> Dictionary:
	var resupply := maintenance_resupply(state)
	for mineral in resupply:
		state.cargo[mineral] += resupply[mineral]
	return resupply

static func award_stage_salvage(state) -> void:
	var yield_scale: int = state.mineral_yield()
	var progress: int = state.galaxy * Campaign.STAGES + state.stage
	var late := smoothstep(80.0, 240.0, progress)
	state.collect("ferrite", 16 * yield_scale)
	state.collect("crystal", roundi(lerpf(8.0, 9.0, late) * yield_scale))
	state.collect("iridium", roundi(lerpf(2.0, 1.0, late) * yield_scale))
	if state.stage == Campaign.STAGES - 1:
		state.collect("cobalt", roundi(lerpf(3.0, 2.0, late) * yield_scale))

static func asteroid_loot(world,entity: Dictionary) -> void:
	var grade = int(entity.get("vein",1))
	if entity.get("motherlode",false):
		for piece in 5: world.loot(entity.p,entity.ore,2)
		return
	if grade==0 or (entity.get("split",false) and world.rng.randf()>.18): return
	var count = 2 if grade==3 else 1
	for piece in count: world.loot(entity.p,entity.ore,3 if grade==3 else 2)

static func grade(rng: RandomNumberGenerator) -> int:
	var roll = rng.randf()
	return 0 if roll<.25 else 1 if roll<.91 else 3

static func research_price(tier: int) -> float:
	return 1.15+minf(.55,tier*.005)

# Shared manufacturing prices consume common hull material as technology advances.
# Existing cargo is retained; repair remains an emergency-accessible separate cost.
static func fabrication(cost:Dictionary,state) -> Dictionary:
	var progress=clampf(state.total_progress()/999.0,0,1)
	var result={}
	for key in cost:
		var growth=1.10 if key=="ferrite" else .70 if key=="crystal" else .10 if key=="iridium" else .0
		result[key]=ceili(float(cost[key])*(1+growth*progress))
	return result

static func enemy_recipe(state,kind:String) -> Dictionary:
	var tutorial=state.galaxy==0 and state.stage<4
	return {"ferrite":2 if tutorial else 1,"iridium_chance":1.0 if tutorial or kind=="carrier" else .18}

static func enemy_loot(world,entity:Dictionary) -> void:
	var recipe=enemy_recipe(world.run,entity.kind)
	world.loot(entity.p,"ferrite",recipe.ferrite)
	if world.rng.randf()<float(recipe.iridium_chance):world.loot(entity.p,"iridium",1)

static func mean_enemy(state,kind:String="") -> Dictionary:
	if not kind.is_empty():return enemy_recipe(state,kind)
	var pool=Scenario.enemy_pool(state.galaxy,state.stage)
	if CosmicRegions.dyson(state.galaxy):pool=CosmicRegions.wave(state)
	elif Scenario.region(state.galaxy)=="swarm":pool=CreatureEcology.population(state.galaxy)
	elif Scenario.region(state.galaxy)=="cartel":pool=["scavenger","interceptor"]
	var chance=0.0
	for id in pool:chance+=float(enemy_recipe(state,id).iridium_chance)/pool.size()
	if not CosmicRegions.dyson(state.galaxy) and not Scenario.region(state.galaxy) in ["swarm","cartel"] and state.route==1 and Scenario.mission(state.galaxy,state.stage)=="siege":
		chance=chance*.35+float(enemy_recipe(state,"carrier").iridium_chance)*.65
	return {"ferrite":enemy_recipe(state,"drone").ferrite,"iridium_chance":chance}

static func ore_weights(state) -> Dictionary:
	var scarce=clampf(state.galaxy/15.0,0,1)*.08
	var late := smoothstep(8.0, 32.0, float(state.galaxy))
	return {"ferrite":.50 + scarce*.6 + .002*late, "crystal":.33 + scarce*.4 + .029*late,
		"iridium":.14 - scarce - .015*late, "cobalt":.03 - .016*late}

static func ore_type(state,random:RandomNumberGenerator) -> String:
	var roll=random.randf();var weights=ore_weights(state)
	var cumulative=0.0
	for key in weights:
		cumulative+=weights[key]
		if roll<cumulative:return key
	return "cobalt"
