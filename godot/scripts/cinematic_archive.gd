class_name CinematicArchive
extends RefCounted

# Each galaxy has ten stage starts and one arrival at its final result.
const STRIDE := Campaign.STAGES + 1
const FINALE_POSITION := Campaign.GALAXIES * STRIDE - 1
const CHAPTER_FILM_TITLES := {
	"earth_reply": "Dünya’dan Cevap",
	"last_order": "Son Emir",
	"nera_voice": "Nera’nın Sesi",
	"nera_legacy": "Nera’nın Emaneti",
	"fifty_galaxies": "Elli Galaksi Sonra",
	"archive_first_lock": "Arşivin İlk Kilidi",
	"orbit_reply": "Yörüngeden Gelen Yanıt",
	"before_final_jump": "Son Sıçramadan Önce",
	"new_home_sun": "Yeni Yurdun Güneşi",
}

static func position(galaxy: int, stage: int) -> int:
	return galaxy * STRIDE + stage

static func checkpoint(galaxy: int, stage: int, final_resolved: bool, in_belt: bool, phase: String, story_kind: String) -> int:
	var final_passed := final_resolved and stage == Campaign.STAGES - 1 and (
		in_belt or phase in ["galaxy_clear", "victory"] or (phase == "story" and story_kind in ["chapter", "ending", "campaign_finale", "belt_warning"]))
	return position(galaxy, stage + int(final_passed))

static func restore_progress(saved_profile: Dictionary, player_id: String, allow_practice: bool) -> int:
	if Difficulty.completed(saved_profile): return FINALE_POSITION
	if saved_profile.has("cinematic_progress"):
		return clampi(int(saved_profile.cinematic_progress), 0, FINALE_POSITION)
	# A completed stage alone does not prove the player entered the next one.
	var last_cleared := clampi(maxi(int(saved_profile.get("stages", 0)),
		int(saved_profile.get("galaxies", 0)) * Campaign.STAGES), 1, Campaign.GALAXIES * Campaign.STAGES) - 1
	var progress := position(last_cleared / Campaign.STAGES, last_cleared % Campaign.STAGES)
	for slot in PlayerProfiles.legacy_slots():
		if slot == "profile": continue
		var snapshot := SaveStore.read(slot, player_id)
		var state = snapshot.get("run")
		if not state is Dictionary or not snapshot.get("world") is Dictionary: continue
		if not allow_practice and state.get("practice", false): continue
		var galaxy := clampi(int(state.get("galaxy", 0)), 0, Campaign.GALAXIES - 1)
		var stage := clampi(int(state.get("stage", 0)), 0, Campaign.STAGES - 1)
		progress = maxi(progress, checkpoint(galaxy, stage, bool(state.get("stage_resolved", false)),
			bool(state.get("in_belt", false)), str(snapshot.get("phase", "")), str(snapshot.get("story_kind", ""))))
	return progress

static func entries(progress: int) -> Array[Dictionary]:
	var films: Array[Dictionary] = [{"id": "opening", "title": "Açılış", "location": "SEFER BAŞLANGICI", "position": 0}]
	for marker: Vector2i in Story.STAGE_CINEMATICS:
		var reached := position(marker.x, marker.y + 1)
		var id: String = Story.STAGE_CINEMATICS[marker]
		if reached <= progress and OpeningCinematic.MOVIES.has(id):
			films.append({"id": id, "title": Story.stage_event(marker.x, marker.y).title,
				"location": Loc.t("G%03d · Bölüm %02d → %02d") % [marker.x + 1, marker.y + 1, marker.y + 2], "position": reached})
	for galaxy: int in Story.TRANSMISSION_CINEMATICS:
		var reached := position(galaxy, 0)
		var id: String = Story.TRANSMISSION_CINEMATICS[galaxy]
		if reached <= progress and OpeningCinematic.MOVIES.has(id):
			films.append({"id": id, "title": Scenario.region_title(galaxy),
				"location": Loc.t("G%03d · VARIŞ") % (galaxy + 1), "position": reached})
	for galaxy: int in Story.CHAPTER_CINEMATICS:
		var reached := position(galaxy, Campaign.STAGES)
		var id: String = Story.CHAPTER_CINEMATICS[galaxy]
		if reached <= progress and OpeningCinematic.MOVIES.has(id):
			films.append({"id": id, "title": CHAPTER_FILM_TITLES.get(id, Story.CHAPTER_TITLES[galaxy / 10]),
				"location": Loc.t("G%03d · GALAKSİ FİNALİ") % (galaxy + 1), "position": reached})
	films.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.position < b.position)
	if progress >= FINALE_POSITION:
		var location := Loc.t("G%03d · GALAKSİ FİNALİ") % Campaign.GALAXIES
		for id: String in Story.FINALE_CINEMATICS:
			if OpeningCinematic.MOVIES.has(id):
				var title := Story.ENDING[2].title if id == Story.FINALE_CINEMATICS[0] else "Light Years Away"
				films.append({"id": id, "title": title, "location": location, "position": FINALE_POSITION})
	return films
