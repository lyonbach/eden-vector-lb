class_name CampaignProfile
extends RefCounted

static func normalize(data: Dictionary) -> Dictionary:
	var profile = data.duplicate(true)
	var legacy = int(profile.get("schema",0))<3
	profile["schema"] = 4
	for key in ["achievements","run_scores","difficulty_records","completed_runs"]:
		if not profile.get(key) is Dictionary: profile[key] = {}
	if int(data.get("schema",0))<4:
		if profile.difficulty_records.has("extreme"):
			var old:Dictionary=profile.difficulty_records.extreme
			var kept:Dictionary=profile.difficulty_records.get("hardest",{}).duplicate(true)
			kept.best=maxi(int(kept.get("best",0)),int(old.get("best",0)))
			kept.stages=maxi(int(kept.get("stages",0)),int(old.get("stages",0)))
			kept.completed=bool(kept.get("completed",false)) or bool(old.get("completed",false))
			if old.has("bank") and int(old.get("stages",0))>=int(profile.difficulty_records.get("hardest",{}).get("stages",0)):kept.bank=old.bank.duplicate(true)
			profile.difficulty_records.hardest=kept;profile.difficulty_records.erase("extreme")
		if profile.achievements.has("win_extreme"):
			if not profile.achievements.has("win_hardest"):profile.achievements.win_hardest=profile.achievements.win_extreme
			profile.achievements.erase("win_extreme")
		for award in profile.achievements.values():
			if award is Dictionary and award.get("difficulty","")=="extreme":award.difficulty="hardest"
	if not profile.difficulty_records.has("standard"):
		profile.difficulty_records.standard={"stages":int(profile.get("stages",0)),"bank":profile.get("bank",{}).duplicate() if profile.get("bank",{}) is Dictionary else {},"best":int(profile.get("best_score",0))}
	profile["total_score"] = maxi(0,int(profile.get("total_score",profile.get("best_score",0))))
	if legacy: profile.run_scores["legacy-campaign"]=int(profile.get("best_score",0))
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
	if not run.practice:
		profile.best_score = maxi(int(profile.get("best_score", 0)), Difficulty.score_for(run))
	if run.stage != Campaign.STAGES - 1: return false
	var id = Campaign.reward_id(run.galaxy)
	var fresh = not profile.ships.has(id)
	if fresh: profile.ships.append(id)
	profile.galaxies = maxi(int(profile.get("galaxies", 0)), run.galaxy + 1)
	if run.difficulty_id=="standard": profile.bank = run.cargo.duplicate()
	if run.galaxy == Campaign.GALAXIES-1 and not profile.completed_runs.has(run.run_id):
		profile.wins = int(profile.get("wins",0))+1;profile.completed_runs[run.run_id]=true
	return fresh
