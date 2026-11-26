extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("test")

func check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(message)

func test() -> void:
	SaveStore.directory_override = "res://tests/.tmp/final_polish198"
	SaveStore.write("preferences", {"language":"en","sound":true,"music":true})
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game._on_action("settings", "")
	var music: TouchVolumeSlider = game.ui.widgets.music_volume
	var sound: TouchVolumeSlider = game.ui.widgets.sound_volume
	check(music.value == 100 and sound.value == 100, "Old preferences get full gain on both sliders")
	var down := InputEventScreenTouch.new()
	down.index = 1
	down.pressed = true
	down.position = Vector2(music.size.x * .2, 12)
	music._gui_input(down)
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = Vector2(music.size.x * .75, 12)
	music._gui_input(drag)
	check(music.value > 70 and music.value < 81 and sound.value == 100, "Finger drags the music slider independently")
	down.pressed = false
	down.position = Vector2(0, 12)
	music._gui_input(down)
	game._on_action("sound_volume", "39")
	check(game.audio.music_volume == 0 and is_equal_approx(game.audio.effects_volume, .39), "Music at zero preserves effects")
	game._on_action("music_volume", "63")
	game._on_action("shake", "")
	game._on_action("settings_close", "")
	var prefs := SaveStore.read("preferences")
	check(is_equal_approx(prefs.music_volume, .63) and is_equal_approx(prefs.sound_volume, .39) and not prefs.shake, "Close persists mixer and shake together")
	var world: FlightWorld = game.world
	game.painter.mode = "flight"
	world.shake = 12
	game.painter._process(.02)
	check(game.painter.position == Vector2.ZERO, "Disabled shake leaves the camera still")
	game._on_action("shake", "")
	game.painter._process(.02)
	check(game.painter.position.length() > 0 and game.painter.position.length() <= 3.5, "Enabled shake stays below cap")
	if DisplayServer.get_name() != "headless":
		var bus := AudioServer.get_bus_index(game.audio.sfx_bus_name)
		var expected_db := linear_to_db(.39)
		check(is_equal_approx(AudioServer.get_bus_volume_db(bus), expected_db), "Effect level is applied at its own audio bus")
		game.audio.music_volume = 0
		check(game.audio.music.stream_paused and not AudioServer.is_bus_mute(bus), "Zero music pauses only the music voice")
		game.audio.music_volume = .63
		game.audio.effects_volume = 0
		check(AudioServer.is_bus_mute(bus) and not game.audio.music.stream_paused, "Zero SFX mutes only effects")
		game.audio.effects_volume = .39
		check(not AudioServer.is_bus_mute(bus), "Effect gain recovers from zero")
	for lang in Loc.LANGUAGES:
		Loc.configure(lang)
		game.ui.rebuild()
		game._on_action("settings", "")
		var slider: HSlider = game.ui.widgets.music_volume
		var overlay: Control = game.ui.screens.settings
		check(overlay.visible and slider.get_parent().get_global_rect().encloses(slider.get_global_rect()), "Slider fits in " + lang)
		check(lang == "tr" or Loc.t("SARSINTI: AÇIK") != "SARSINTI: AÇIK", "Shake label translates in " + lang)
		for id in ["hard_10","extreme_15","hell_25","impossible_5","hard_clean_stage","impossible_clean_stage","clean_galaxy","hard_clean_galaxy"]:
			var badge := PilotLog.badge(id)
			check(lang == "tr" or (Loc.messages.has(badge[1]) and Loc.messages.has(badge[2])), id + " translates in " + lang)
	test_badges()
	var combat := FlightWorld.new()
	root.add_child(combat)
	test_boss_and_caves(combat)
	combat.free()
	game.free()
	print("FINAL POLISH 198: ", passed, " passed / ", failed, " failed")
	quit(failed)

func test_badges() -> void:
	var profile := CampaignProfile.normalize({})
	var run := RunState.create("kestrel", {}, "impossible")
	for stage in 10:
		run.stage = stage
		run = RunState.restore(run.serialize())
		PilotLog.observe(profile, run, true)
		if stage < 9:
			check(not profile.achievements.has("clean_galaxy"), "Clean galaxy needs all ten stages")
	for id in ["impossible_clean_stage","clean_galaxy","hard_clean_galaxy"]:
		check(profile.achievements.has(id), id + " earned in a clean Impossible run")
	var damaged := CampaignProfile.normalize({})
	run = RunState.create("kestrel", {}, "veteran")
	run.shield = 50
	var hull := run.hull
	run.take_damage(2)
	check(run.hull == hull and run.stage_damage > 0, "Shield-only contact is still damage")
	for stage in 10:
		run.stage = stage
		if stage > 0: run.stage_damage = 0
		PilotLog.observe(damaged, run, true)
	check(damaged.achievements.has("hard_clean_stage") and not damaged.achievements.has("clean_galaxy"), "One damaged stage blocks a clean galaxy")
	var old := run.serialize()
	old.erase("galaxy_clean_through")
	run = RunState.restore(old)
	check(run.galaxy_clean_through == -1, "Legacy late-stage save cannot invent a clean streak")
	run.cleared_stages = 100
	run.practice = true
	PilotLog.observe(damaged, run, true)
	check(not damaged.achievements.has("hard_10"), "Practice never unlocks milestones")
	run.practice = false
	PilotLog.observe(damaged, run)
	check(damaged.achievements.has("hard_10") and not damaged.achievements.has("impossible_5"), "Milestones use separate difficulty records")

func test_boss_and_caves(world: FlightWorld) -> void:
	var run := RunState.create()
	world.begin(run)
	world.spawn_boss()
	var boss := world.get_boss()
	world.hit(boss, boss.max_hp*.30)
	check(boss.get("plating_damage") == 1 and world.particles.any(func(p): return p.get("boss_plate", false)), "An early hit shears textured hull plates")
	world.hit(boss, 1e9)
	check(world.defeated_boss.retreating and world.explosions.is_empty(), "Early defeat retreats without a full blast")
	run.stage = 9
	world.begin(run)
	world.spawn_boss()
	boss = world.get_boss()
	world.hit(boss, 1e9)
	check(BossCollapse.active(world) and not world.defeated_boss.get("retreating", false), "Final defeat runs the collapse sequence")
	for i in 28: BossCollapse.tick(world, .11)
	check(world.defeated_boss.collapse_done and world.explosions.any(func(e): return e.get("style", e.get("kind", "")) == "boss"), "Final collapse completes with a boss blast")
	for i in 6:
		var biome := ExpeditionBiomes.profile({"type":"surface", "biome":i})
		ExpeditionArt.prepare(biome)
		var art := ExpeditionArt.surface_ground
		check(art != null and art.get_size() == Vector2(512,512), "Surface biome has a separate solid material")
	var pilot := Vector2(200, 300)
	var lamp := ExpeditionArt.cave_lamp(pilot, .1)
	var into_lamp := lamp.inverse()
	check(lamp.origin.is_equal_approx(pilot + Vector2(32,0).rotated(.1)), "Cave lamp starts at the banking ship's nose")
	check(ExpeditionArt.cave_light(into_lamp * (lamp * Vector2(160,0))) > .9, "Cave lamp illuminates ahead along the banking ship")
	check(ExpeditionArt.cave_light(into_lamp * (pilot - lamp.x * 80)) == 0.0, "Cave lamp casts no beam behind the ship")
	check(ExpeditionArt.cave_light(Vector2(160,150)) == 0.0, "Cave lamp falls off outside the cone")
	check(ExpeditionArt.cave_light(Vector2(320,135)) > .14 and ExpeditionArt.cave_light(Vector2(320,-135)) > .14,
		"The wider beam catches both cave faces at the same distance")
	check(ExpeditionArt.cave_light(Vector2(35,150)) == 0.0 and ExpeditionArt.cave_wall_spill(Vector2(35,150)) > .35
		and ExpeditionArt.cave_wall_spill(Vector2(-180,150)) == 0.0,
		"Reflected light makes nearby collision edges visible outside the beam")
	check(ExpeditionArt.cave_light(Vector2(620,0)) > .2 and ExpeditionArt.cave_light(Vector2(790,0)) == 0.0, "Extended cave lamp still fades at its outer edge")
	check(ExpeditionArt.cave_ore_light(Vector2(160,0)) > .95 and ExpeditionArt.cave_ore_light(Vector2(-50,0)) < .35, "Ore remains visible but dark outside the beam")
	var near := ExpeditionArt.cave_tint(Vector2(160,0), ExpeditionArt.CAVE_NEAR_AMBIENT, ExpeditionArt.CAVE_NEAR_LAMP, 1)
	var distant := ExpeditionArt.cave_tint(Vector2(160,0), ExpeditionArt.CAVE_BACK_AMBIENT, ExpeditionArt.CAVE_BACK_LAMP, 1)
	check(near.get_luminance() > distant.get_luminance() * 1.5, "Near walls catch more light than the distant panorama")
	for cave in ExpeditionBiomes.CAVES:
		var art := ExpeditionCreatures.habitat_art(true, cave)
		var emission := ExpeditionCreatures.cave_emission(cave, art)
		var image := emission.get_image()
		check(image.detect_alpha() == Image.ALPHA_BLEND and emission == ExpeditionCreatures.cave_emission(cave, art),
			"Each cave creature reuses a translucent emissive layer")
