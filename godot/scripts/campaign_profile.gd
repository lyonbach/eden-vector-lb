class_name CampaignProfile
extends RefCounted

static func normalize(data: Dictionary) -> Dictionary:
	var profile = data.duplicate(true)
	profile["schema"] = 2
	profile["stages"] = clampi(int(profile.get("stages", int(profile.get("routes", 0)) / 3)), 0, Campaign.GALAXIES * Campaign.STAGES)
	profile["galaxies"] = clampi(int(profile.get("galaxies", 0)), 0, Campaign.GALAXIES)
	profile["routes"] = maxi(0, int(profile.get("routes", 0)))
	profile["wins"] = maxi(0, int(profile.get("wins", 0)))
	profile["best_score"] = maxi(0, int(profile.get("best_score", 0)))
	if not profile.get("bank") is Dictionary: profile["bank"] = Catalog.inventory()
	var ships: Array[String] = ["kestrel", "aegis", "ravager"]
	if profile.get("ships") is Array:
		for id in profile.ships:
			if id is String and Catalog.valid_ship(id) and not ships.has(id): ships.append(id)
	profile["ships"] = ships
	return profile

static func claim(profile: Dictionary, run: RunState) -> bool:
	if not run.stage_resolved: return false
	profile.stages = maxi(int(profile.get("stages", 0)), run.galaxy * Campaign.STAGES + run.stage + 1)
	profile.best_score = maxi(int(profile.get("best_score", 0)), run.score)
	if run.stage != Campaign.STAGES - 1: return false
	var id = Campaign.reward_id(run.galaxy)
	var fresh = not profile.ships.has(id)
	if fresh: profile.ships.append(id)
	profile.galaxies = maxi(int(profile.get("galaxies", 0)), run.galaxy + 1)
	profile.bank = run.cargo.duplicate()
	if fresh and run.galaxy == Campaign.GALAXIES - 1: profile.wins = int(profile.get("wins", 0)) + 1
	return fresh
