extends SceneTree

func _initialize() -> void:
	SaveStore.directory_override = "res://tests/.tmp/revision07-preview"
	call_deferred("preview")

func preview() -> void:
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main); current_scene = main
	root.close_requested.connect(main.request_quit)
	await process_frame; await process_frame
	DisplayServer.window_set_title("Galaxy Miner 0.7 · Yeni Yurt / Görsel Kontrol")
	main.start_run(); main.finish_story(); main.run.route = 1; main.run.stage = 3; main.run.cleared_stages = 3
	main.world.invulnerable = 1000; main.world.set_physics_process(false); main.world.set_process(false)
	main.ui.widgets.banner.hide(); main.ui.banner_left = 0; main.ui.clear_comms()
	for galaxy in 6:
		main.run.galaxy = galaxy; main.world.reset_field(); main.world.entities.clear()
		for i in 4:
			main.world.spawn_asteroid(650 + i * 190, {"y": 240 + i % 2 * 300, "r": 36 + i * 8})
		main.ui.update_hud(main.run, main.world); await capture("region-%d" % galaxy)
	main.run.galaxy = 0
	for type in 5:
		main.run.galaxy = type; main.world.spawn_boss(); main.world.get_boss().p = Vector2(main.world.bounds().x - 300, main.world.bounds().y * 0.5)
		main.ui.clear_comms(); main.world.get_boss().age = 5.0; await capture("boss-%d" % type)
	main.world.entities.clear(); main.ui.clear_comms()
	var i = 0
	for kind in ["drone", "interceptor", "carrier", "scavenger", "bulwark", "sniper", "manta", "leech"]:
		main.world.spawn_drone(kind); main.world.entities[-1].p = Vector2(650 + (i % 4) * 190, 280 + (i / 4) * 280); main.world.entities[-1].age = 5
		i += 1
	await capture("enemy-lineup")
	for entry in [[0,1], [0,4], [1,2]]:
		main.run.galaxy = entry[0]; main.run.stage = entry[1]; main.world.reset_field(); main.world.entities.clear(); main.ui.update_hud(main.run, main.world)
		await capture("mission-" + main.world.mission.type)
	main.run.galaxy = 0; main.run.stage = 3; main.set_phase("hangar")
	for key in Catalog.MINERALS: main.run.cargo[key] = 1000
	main.ui.update_hangar(main.run); main.ui.select_hangar_tab("modules"); main.manual_save(); await capture("hangar-module")
	main.run.hull = 0; main.run.credits = 2; main.set_phase("defeat"); await capture("replacement")
	main.run.credits = 0; main.set_phase("game_over"); await capture("game-over")
	main.run.hull = main.run.max_hull(); main.run.in_belt = true; main.world.reset_field(); main.world.entities.clear(); main.world.spawn_belt_wall()
	for e in main.world.entities: e.p.x -= 900
	main.set_phase("flight"); await capture("belt")
	main.story_kind = "ending"; main.story_target = "victory"
	for page in 3:
		main.story_index = page; main.set_phase("story"); await capture("ending-%d" % page)
	main.request_quit()

func capture(name: String) -> void:
	await process_frame; await RenderingServer.frame_post_draw
	var folder = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
	DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder.path_join("godot-07-" + name + ("-phone" if ViewportLayout.phone_mode() else "") + ".png"))
