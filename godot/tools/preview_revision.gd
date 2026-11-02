extends SceneTree

func _initialize() -> void:
	SaveStore.directory_override = "res://tests/.tmp/revision-preview"
	call_deferred("preview")

func preview() -> void:
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main); current_scene = main
	root.close_requested.connect(main.request_quit)
	await process_frame; await process_frame
	DisplayServer.window_set_title("Galaxy Miner 0.11 · Yeni Ufuk / Ayrı Deneme Kaydı")
	main.start_run()
	if OS.get_cmdline_user_args().has("--capture-revision"):
		await capture("story-earth")
		main._on_action("story_next", ""); await capture("story-fleet")
		main._on_action("story_next", ""); await capture("story-hope")
		main.finish_story(); main.run.cargo = {"ferrite": 200, "crystal": 100, "iridium": 40, "cobalt": 12}
		main.run.stage = 3; main.run.cleared_stages = 3; main.run.route = 1
		main.ui.banner_left = 0; main.ui.widgets.banner.hide()
		main.world.entities.clear(); main.world.invulnerable = 100
		for i in 4: main.world.spawn_asteroid(650 + i * 150, {"y": 260 + i % 2 * 170, "r": 55, "special": i if i < 2 else -1})
		await capture("asteroids")
		for galaxy in 6:
			main.run.galaxy = galaxy
			await capture("region-%d" % galaxy)
		main.run.galaxy = 0
		for weapon in ["plasma", "magma", "microwave"]:
			main.run.weapon_id = weapon; main.world.shots.clear(); main.world.fire_weapon(); main.world.fire_timer = 10
			await create_timer(0.24).timeout; await capture(weapon)
		main.set_phase("hangar")
		for tab in ["weapons", "speed", "support", "maintenance"]:
			main.ui.select_hangar_tab(tab); await capture("hangar-" + tab)
		main.run.in_belt = true; main.run.route_time = 0; main.world.reset_field(); main.world.spawn_belt_wall()
		main.set_phase("flight"); main.world.invulnerable = 100
		await create_timer(2.4).timeout; await capture("belt")
		main.run.in_belt = false; main.story_kind = "transmission"; main.story_target = "hangar"; main.set_phase("story")
		await capture("transmission")
		main.request_quit()

func capture(name: String) -> void:
	await process_frame; await RenderingServer.frame_post_draw
	var folder = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
	DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder.path_join("godot-06-" + name + ("-phone" if ViewportLayout.phone_mode() else "") + ".png"))
