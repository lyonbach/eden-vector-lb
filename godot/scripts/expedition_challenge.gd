class_name ExpeditionChallenge
extends RefCounted

# Only newly offered sorties opt in. An already active old save keeps its terrain.
static func profile(state,event:Dictionary={}) -> Dictionary:
	var e=state.exploration.activity if event.is_empty() else event
	var active=int(e.get("challenge",0))>=1
	var p=clampf(float(e.get("challenge_progress",state.galaxy*10+state.stage))/999.0,0,1)
	return {"active":active,"progress":p,"health":1.2+p*.5 if active else 1.0,
		"spawn":7.0-p*2.2 if active else 9.0,"attack":1.08+p*.20 if active else 1.0,
		"gap":.86-p*.15 if active else 1.0,"terrain":1.15+p*.35 if active else 1.0,
		"speed":1.10+p*.10 if active else 1.0,"scan_radius":48.0 if active else 75.0}

static func complete(world) -> bool:
	if not ExpeditionLog.active(world.run):return false
	return bool(world.mission.get("failed",false)) or (bool(world.mission.get("done",false)) and world.run.route_time>=ExpeditionBiomes.minimum_time(world.run.exploration.activity))

static func spawn_interval(state) -> float:
	if state.exploration.activity.get("type","")=="probe":return 5.5
	return profile(state).spawn

static func wave_size(state, wave: int) -> int:
	var active = profile(state).active
	var extra = active and wave % 3 == 2
	if active and state.exploration.activity.get("type") == "surface" and wave % 3 == 1: extra = true
	return 2 if extra else 1

static func planned_enemies(state, waves: int) -> int:
	var count = 0
	for wave in waves: count += wave_size(state, wave)
	return maxi(1,count)
