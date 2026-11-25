class_name PilotLog
extends RefCounted

const BADGES = [
	["first_stage", "İLK GEÇİT", "Bir stage tamamla."],
	["first_galaxy", "YENİ UFUK", "İlk galaksiyi tamamla."],
	["galaxy_7", "YEDİNCİ YILDIZ", "Yedinci galaksiyi tamamla."],
	["galaxy_25", "UZAK KAŞİF", "25 galaksi tamamla."],
	["galaxy_50", "YOLUN YARISI", "50 galaksi tamamla."],
	["galaxy_75", "SON FİLO", "75 galaksi tamamla."],
	["clean_stage", "İZ BIRAKMADAN", "Bir stage'i kalkan dahil hiç hasar almadan tamamla."],
	["precision_7_2", "KUSURSUZ GEÇİŞ", "Galaksi 7, stage 2'yi hiç hasar almadan tamamla."],
	["hard_10", "ZOR ROTA", "Zor modda 10 galaksi tamamla."],
	["extreme_15", "YILDIZ GEZGİNİ", "Ekstrem modda 15 galaksi tamamla."],
	["hell_25", "ATEŞ HATTI", "Cehennem modunda 25 galaksi tamamla."],
	["impossible_5", "BEŞİNCİ EŞİK", "İmkânsız modda 5 galaksi tamamla."],
	["hard_clean_stage", "USTA MANEVRA", "Zor veya üstünde bir bölümü hasarsız tamamla."],
	["impossible_clean_stage", "KUSURSUZ PİLOT", "İmkânsız modda bir bölümü hasarsız tamamla."],
	["clean_galaxy", "TERTEMİZ ROTA", "Bir galaksinin 10 bölümünü hasarsız tamamla."],
	["hard_clean_galaxy", "HASARSIZ EFSANE", "Zor veya üstünde bir galaksiyi hasarsız tamamla."],
	["scout_engine", "RÜZGÂRIN ÖNÜNDE", "Bir İzci gemisinin motorunu 10. kademeye getir."],
	["guardian_shield", "SARSILMAZ", "Bir Muhafız gemisinde 15 kalkan araştırmasına ulaş."],
	["assault_50", "ATEŞ USTASI", "Bir Taarruz gemisinde ana silah gücünü 50'ye getir."],
	["max_weapon", "SON KALİBRASYON", "Bir ana silahı G120 / H100 düzeyine getir."],
	["miner", "DAMAR AVCISI", "Tek seferde 10.000 mineral topla."],
	["rescue", "BİR HAYAT DAHA", "Bir kurtarma kapsülünü filoya ulaştır."],
	["aid", "DÜNYA'YA UMUT", "Dünya'ya bir yardım kargosu gönder."],
	["belt", "SESSİZ PİLOT", "Ateşsiz asteroid kuşağını geç."],
	["win_explorer", "UMUDUN İZİNDE", "100 galaksiyi Kolay zorlukta bitir."],
	["win_standard", "İNSANLIĞIN KAPTANI", "100 galaksiyi Normal zorlukta bitir."],
	["win_veteran", "BOŞLUĞUN EFSANESİ", "100 galaksiyi Zor zorlukta bitir."],
	["win_hardest", "SON SINIR", "100 galaksiyi En Zor zorlukta bitir."],
	["win_extreme", "YENİDEN DOĞUŞ", "100 galaksiyi Ekstrem zorlukta bitir."],
	["win_insane", "ÇILGIN YÖRÜNGE", "100 galaksiyi Çılgın zorlukta bitir."],
	["win_hell", "CEHENNEMDEN DÖNÜŞ", "100 galaksiyi Cehennem zorlukta bitir."],
	["win_impossible", "İMKÂNSIZIN ÖTESİ", "100 galaksiyi İmkânsız zorlukta bitir."]
]

const MILESTONES = {
	"hard_10": ["veteran", 10],
	"extreme_15": ["extreme", 15],
	"hell_25": ["hell", 25],
	"impossible_5": ["impossible", 5],
}

static func icon_category(id: String) -> String:
	if id.contains("clean") or id == "precision_7_2":
		return "precision"
	if id.begins_with("win_") or MILESTONES.has(id):
		return "challenge"
	if id in ["scout_engine", "guardian_shield", "assault_50", "max_weapon", "miner", "rescue", "aid"]:
		return "service"
	return "flight"

static func seed_profile(profile: Dictionary, mode: String) -> Dictionary:
	var record = profile.get("difficulty_records", {}).get(mode, {})
	return {"bank":record.get("bank", profile.get("bank",{}) if mode == "standard" else {}),
		"stages":record.get("stages", profile.get("stages",0) if mode == "standard" else 0)}

static func observe(profile: Dictionary, run: RunState, stage_won: bool = false) -> Array[String]:
	if run == null or run.practice: return []
	var scores: Dictionary = profile.get("run_scores", {})
	var score = Difficulty.score_for(run)
	var previous = int(scores.get(run.run_id, 0))
	profile.total_score = int(profile.get("total_score", 0)) + maxi(0,score-previous)
	scores[run.run_id] = maxi(previous,score); profile.run_scores = scores
	profile.best_score = maxi(int(profile.get("best_score",0)),score)
	var records: Dictionary = profile.get("difficulty_records",{})
	var record: Dictionary = records.get(run.difficulty_id,{})
	record.best = maxi(int(record.get("best",0)),score)
	record.stages = maxi(int(record.get("stages",0)),run.cleared_stages)
	if stage_won and run.stage == 9: record.bank = run.cargo.duplicate()
	if run.campaign_complete: record.completed = true
	records[run.difficulty_id]=record; profile.difficulty_records=records
	var earned: Array[String] = []
	for id in MILESTONES:
		var target: Array = MILESTONES[id]
		if int(records.get(target[0], {}).get("stages", 0)) >= int(target[1]) * Campaign.STAGES:
			earned.append(id)
	if stage_won:
		earned.append("first_stage")
		var hard_or_higher := Difficulty.ORDER.find(run.difficulty_id) >= Difficulty.ORDER.find("veteran")
		if run.stage_damage == 0:
			earned.append("clean_stage")
			if hard_or_higher:
				earned.append("hard_clean_stage")
			if run.difficulty_id == "impossible":
				earned.append("impossible_clean_stage")
		if run.galaxy_clean_through == run.stage:
			run.galaxy_clean_through = run.stage + 1 if run.stage_damage == 0 else -1
		if run.stage == Campaign.STAGES - 1 and run.galaxy_clean_through == Campaign.STAGES:
			earned.append("clean_galaxy")
			if hard_or_higher:
				earned.append("hard_clean_galaxy")
		if run.galaxy == 6 and run.stage == 1 and run.stage_damage == 0: earned.append("precision_7_2")
		if run.stage == 9:
			for pair in [[1,"first_galaxy"],[7,"galaxy_7"],[25,"galaxy_25"],[50,"galaxy_50"],[75,"galaxy_75"]]:
				if run.galaxy+1 >= pair[0]: earned.append(pair[1])
	if run.doctrine().title == "İZCİ" and run.engine_level >= 10: earned.append("scout_engine")
	if run.doctrine().title == "MUHAFIZ" and run.shield_level >= 15: earned.append("guardian_shield")
	if run.doctrine().title == "TAARRUZ" and run.level >= 50: earned.append("assault_50")
	if run.level >= 120 and run.speed_level >= 100: earned.append("max_weapon")
	if run.mined >= 10000: earned.append("miner")
	if run.story_state.get("aid",{}).values().has(true): earned.append("aid")
	if run.story_state.get("tasks",{}).values().has("rescue"): earned.append("rescue")
	if run.belt_completed: earned.append("belt")
	if run.campaign_complete: earned.append("win_"+run.difficulty_id)
	var unlocked: Dictionary = profile.get("achievements",{})
	var fresh: Array[String]=[]
	for id in earned:
		if not unlocked.has(id):
			unlocked[id] = {"difficulty":run.difficulty_id,"galaxy":run.galaxy+1,"stage":run.stage+1};fresh.append(id)
	profile.achievements = unlocked
	return fresh

static func badge(id: String) -> Array:
	for entry in BADGES:
		if entry[0]==id: return entry
	return [id,id,""]
