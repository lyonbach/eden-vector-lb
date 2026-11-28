extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("test")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; push_error("FAIL " + label)

func test() -> void:
	var s = RunState.create()
	var w = FlightWorld.new()
	root.add_child(w)
	w.set_process(false)
	w.set_physics_process(false)
	var last := 1.0
	var giant_count := 0
	for g in 100:
		s.galaxy = g
		var heard := {}
		var boss_heard := {}
		for stage in 10:
			s.stage = stage
			s.route = 0
			var multiplier = EncounterRates.resilience(s)
			check(multiplier >= last and multiplier <= 2.75, "Enemy endurance progresses within fixed bounds")
			last = multiplier
			if stage < 9: heard[MusicCatalog.flight(s, false, true)] = true
			boss_heard[MusicCatalog.flight(s, true)] = true
			if stage == 9: check(MusicCatalog.flight(s, true) == "boss_battle_mode", "Final galaxy duel has the new battle track")
			s.route = 1
			if EncounterRates.motherlode_time(s) >= 0: giant_count += 1
		check(heard.size() == MusicCatalog.FLIGHT_PLAYLIST.size(), "Every ordinary score is heard once across each galaxy's first nine stages")
		check(boss_heard.size() > 1, "Boss music has variety")
	check(giant_count >= 300 and giant_count <= 340, "Large rock events are present but sparse across the campaign")
	s.galaxy = 0
	s.stage = 0
	for leg in Campaign.STOPS:
		s.route = leg
		check(MusicCatalog.flight(s) == MusicCatalog.LAUNCH, "The opening sequence spans the early flight legs")
		check(MusicCatalog.flight(s, false, true) in MusicCatalog.FLIGHT_PLAYLIST, "Normal music returns after Launch Sequence finishes")
	s.route = Campaign.STOPS
	check(MusicCatalog.flight(s) in MusicCatalog.FLIGHT_PLAYLIST, "The first boss approach uses the usual flight rotation")
	var exploration_scores := {}
	var rescue_scores := {}
	var probe_scores := {}
	var encounter_scores := {}
	for galaxy in 6:
		s.galaxy = galaxy
		for stage in 10:
			s.stage = stage
			encounter_scores[MusicCatalog.flight(s, true)] = true
			for kind in ["surface", "cave"]:
				s.exploration.activity = {"type": kind}
				exploration_scores[MusicCatalog.flight(s)] = true
				s.exploration.activity = {}
			s.exploration.activity = {"type":"rescue"}
			rescue_scores[MusicCatalog.flight(s)] = true
			s.exploration.activity = {"type":"probe"}
			probe_scores[MusicCatalog.flight(s)] = true
			s.exploration.activity = {}
	check(exploration_scores.has("unknown_planet") and exploration_scores.has("particles"),
		"New full-length tracks are reachable through ordinary surface and cave missions")
	check(exploration_scores.has("digital_dojo") and exploration_scores.has("anomaly")
		and exploration_scores.has("lightyears_away") and exploration_scores.has("dark_caves"),
		"The general exploration and themed cave tracks are reachable")
	for track in ["sector_7_glitch", "hyperspace"]:
		check(MusicCatalog.FLIGHT_PLAYLIST.has(track) and not exploration_scores.has(track),
			"The energetic track plays in space: " + track)
	check(rescue_scores.has("lost_signal") and rescue_scores.has("escape") and rescue_scores.has("sector_1"),
		"Rescue voyages rotate Lost Signal with their existing music")
	check(probe_scores.has("lost_signal") and probe_scores.has("sector_1"),
		"Probe flights can play either Lost Signal or the previous score")
	s.galaxy = 0
	s.route = 2
	for stage in [4, 7]:
		s.stage = stage
		s.exploration.activity = ExpeditionLog.offer(s)
		check(MusicCatalog.flight(s) == ("anomaly" if stage == 4 else "lost_signal"),
			"The first galaxy schedules both new tracks through real optional missions")
		s.exploration.activity = {}
	s.galaxy = 1
	s.stage = 1
	s.exploration.activity = ExpeditionLog.offer(s)
	check(s.exploration.activity.get("type") == "cave" and MusicCatalog.flight(s) == "lightyears_away",
		"The second galaxy's early cave expedition plays Lightyears Away")
	s.exploration.activity = {}
	var scheduled_cave_scores := {}
	for galaxy in 100:
		s.galaxy = galaxy
		for stage in 10:
			s.stage = stage
			var proposal := ExpeditionLog.offer(s)
			if proposal.get("type") != "cave": continue
			s.exploration.activity = proposal
			var track := MusicCatalog.flight(s)
			scheduled_cave_scores[track] = scheduled_cave_scores.get(track, 0) + 1
			s.exploration.activity = {}
	for track in MusicCatalog.CAVE_ROTATION:
		check(scheduled_cave_scores.get(track, 0) >= 15,
			"Each rotation track is heard across the scheduled cave expeditions: " + track)
	for appearance in [[3,4,"magnetic"], [4,1,"archive"]]:
		s.galaxy = appearance[0]
		s.stage = appearance[1]
		s.exploration.activity = ExpeditionLog.offer(s)
		var biome := ExpeditionBiomes.profile(s.exploration.activity, s.galaxy)
		check(biome.cave and biome.kind == appearance[2] and MusicCatalog.flight(s) == "dark_caves",
			"Dark Caves plays in the scheduled " + str(appearance[2]) + " expedition")
		s.exploration.activity = {}
	check(encounter_scores.has("unknown_planet_boss") and encounter_scores.has("boss"),
		"Intermediate boss fights rotate both original and new battle tracks")
	s.galaxy = 0
	s.stage = 3
	var selected_score = MusicCatalog.flight(s, true)
	s.route_time += 25.0
	check(MusicCatalog.flight(s, true) == selected_score, "Music selection is stable during the same boss fight")
	s.galaxy = 1; s.in_belt = true
	check(MusicCatalog.flight(s) == "escape" and EncounterRates.motherlode_time(s) < 0, "Escape is in the early belt rotation; no resource giant there")
	s.in_belt = false
	var seen := {}
	for cave in [false, true]:
		for i in 6:
			var slot = ExpeditionArt.art_slot(cave, i)
			seen[slot] = true
			var texture = load(ExpeditionArt.ATLASES[slot.x])
			check(texture is Texture2D and texture.get_height() % 3 == 0, "Biome points to a complete panoramic strip")
	check(seen.size() == 12, "All twelve exploration biomes use a unique scene")
	var depth = ParallaxField.new()
	depth.focus = Vector2(.4, .2)
	check(depth.offset(0).length() < depth.offset(1).length() and depth.offset(1).length() < depth.offset(2).length(), "Planet, station and debris move in physical depth order")

	s.galaxy = 9; s.stage = 1; s.route = 1; s.route_time = 0
	w.begin(s); w.entities.clear()
	var spawn_time = EncounterRates.motherlode_time(s)
	check(spawn_time > 15.0, "The tenth galaxy includes a mid-route giant")
	s.route_time = spawn_time
	w.spawn_asteroid()
	var giant: Dictionary = w.entities.back()
	check(giant.motherlode and giant.r >= 98 and giant.hp > EncounterRates.asteroid_health(s, giant.r) * 3, "A scheduled resource giant is distinctly large and robust")
	var old_snapshot = w.snapshot()
	w.restore(s, old_snapshot)
	w.spawn_asteroid()
	check(w.entities.filter(func(e): return e.get("motherlode", false)).size() == 1, "Saving and resuming does not respawn the giant")
	w.destroy(w.entities[0], false)
	check(w.minerals.size() == 5, "Mining the giant awards a dedicated five-piece payout")

	w.entities.clear(); w.minerals.clear()
	w.spawn_drone("drone")
	var target: Dictionary = w.entities.back()
	target.p = Vector2(w.bounds().x + 10, w.bounds().y * .5)
	var hp: float = target.hp
	for source in ["laser","microwave","magma","plasma","missile"]:
		w.hit(target, hp*4, source)
	check(target.hp == hp and w.nearest_target(w.player).is_empty(), "Long range and homing shots cannot kill an unentered target")
	w.active = true; s.novas = 1
	w.nova()
	check(not target.dead, "Nova only clears targets in the fight")
	target.p.x = w.bounds().x * .73
	w.hit(target, hp * 4, "laser")
	check(target.dead, "The same shot kills the target once in play")
	w.queue_free()
	await process_frame
	print("FLIGHT POLISH 17 TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
