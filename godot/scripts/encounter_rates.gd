class_name EncounterRates
extends RefCounted

static func asteroids(state) -> float:
	return maxf(.60,1.25-state.route*.08-state.stage*.022-minf(.18,state.galaxy*.004))

static func drones(state) -> float:
	return maxf(3.8,11.0-state.route-Campaign.threat(state.galaxy,state.stage)*.4-minf(2.0,state.galaxy*.04))

static func wave_size(state) -> int:
	if CosmicRegions.dyson(state.galaxy):return 2
	return 4 if Scenario.region(state.galaxy)=="swarm" else 2 if Scenario.region(state.galaxy)=="cartel" else 1

static func asteroid_health(state,radius: float) -> float:
	return Difficulty.rules(state.difficulty_id).health*radius*(.75+state.route*.08)*Campaign.pressure(state.galaxy,state.stage,state.route)*sqrt(Campaign.research_pressure(state.galaxy*10+state.stage))
