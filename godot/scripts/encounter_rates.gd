class_name EncounterRates
extends RefCounted

static func asteroids(state) -> float:
	return maxf(.60,1.25-state.route*.08-state.stage*.022-minf(.18,state.galaxy*.004))/float(Difficulty.rules(state.difficulty_id).get("rocks",1.0))

static func drones(state) -> float:
	return maxf(3.8,11.0-state.route-Campaign.threat(state.galaxy,state.stage)*.4-minf(2.0,state.galaxy*.04))/float(Difficulty.rules(state.difficulty_id).get("drones",1.0))

static func wave_size(state) -> int:
	var base=2 if CosmicRegions.dyson(state.galaxy) else 4 if Scenario.region(state.galaxy)=="swarm" else 2 if Scenario.region(state.galaxy)=="cartel" else 1
	return base+int(Difficulty.rules(state.difficulty_id).get("extra",0))

# Fixed campaign curve: new equipment stays useful, and weak builds are not
# punished by enemies secretly matching the player's level.
static func resilience(state) -> float:
	var progress = state.galaxy * Campaign.STAGES + state.stage
	var gain = .92 * smoothstep(15.0, 100.0, progress) + .83 * smoothstep(110.0, 610.0, progress)
	return 1.0 + gain * (.45 if ExpeditionLog.active(state) else 1.0)

static func motherlode_time(state) -> float:
	if state.in_belt or ExpeditionLog.active(state) or state.route != 1:
		return -1.0
	if state.galaxy == 0 and state.stage < 2:
		return -1.0
	if posmod(state.galaxy * 2 + state.stage, 3) != 1:
		return -1.0
	return minf(39.0, float(state.route_spec().duration) * .52)

static func asteroid_health(state,radius: float) -> float:
	return Difficulty.rules(state.difficulty_id).health*radius*(.75+state.route*.08)*Campaign.pressure(state.galaxy,state.stage,state.route)*sqrt(Campaign.research_pressure(state.galaxy*10+state.stage))*resilience(state)
