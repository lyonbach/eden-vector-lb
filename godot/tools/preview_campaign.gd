extends SceneTree

func _initialize() -> void:
	SaveStore.directory_override = "res://tests/.tmp/campaign-preview"
	call_deferred("preview")

func boss_scene(main, stage: int) -> void:
	main.run = RunState.create("kestrel", main.profile)
	main.run.stage = stage; main.run.route = 3; main.run.cleared_stages = stage
	main.run.level = 5 if stage == 9 else 2
	main.run.side_level = 2 if stage == 9 else 1; main.run.missile_level = 3 if stage == 9 else 1
	main.run.magnet_level = 2; main.run.cargo = {"ferrite": 160, "crystal": 90, "iridium": 18}
	main.world.begin(main.run); main.world.entities.clear(); main.world.spawn_boss()
	main.world.get_boss().p = Vector2(main.world.bounds().x - 260, main.world.bounds().y * 0.5)
	main.set_phase("flight")
	main.save_game(true)

func preview() -> void:
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main); current_scene = main
	root.close_requested.connect(main.request_quit)
	await process_frame; await process_frame
	DisplayServer.window_set_title("Galaxy Miner 0.5 · Kampanya Denemesi / Ayrı Kayıt")
	if OS.get_cmdline_user_args().has("--capture-preview"):
		boss_scene(main, 0); main.world.invulnerable = 100
		await create_timer(0.3).timeout; await capture("godot-05-boss-comms")
		for i in 4:
			main.world.explosion(Vector2(660 + i * 115, 350 + (i % 2) * 130), 65 + i * 12, i > 1)
		main.audio.effect("explosion_large")
		await create_timer(0.1).timeout; await capture("godot-05-explosions")
		main.world.hit(main.world.get_boss(), 1000000)
		await create_timer(0.3).timeout; await capture("godot-05-boss-escape")
		main.finish_boss_exit(); await capture("godot-05-stage-clear")
		boss_scene(main, 9); main.world.hit(main.world.get_boss(), 1000000)
		main.finish_boss_exit(); await capture("godot-05-galaxy-reward")
		main.next_galaxy("reward"); main.world.invulnerable = 100
		main.run.weapon_id = "hybrid"; main.run.level = 3
		await create_timer(0.7).timeout; await capture("godot-05-prizma")
		main.run.route = 1; main.set_phase("hangar")
		for tab in ["weapons", "support", "maintenance", "refit"]:
			main.ui.select_hangar_tab(tab); await capture("godot-05-hangar-" + tab)
		main.set_phase("menu"); main.ui.show_fleet(main.profile.ships, main.profile.ships.size() - 1)
		await capture("godot-05-fleet"); main.ui.screens.fleet.hide()
	if OS.get_cmdline_user_args().has("--preview-final-boss"):
		boss_scene(main, 9)
	elif OS.get_cmdline_user_args().has("--preview-first-boss"):
		boss_scene(main, 0)
	if OS.get_cmdline_user_args().has("--capture-and-quit"): call_deferred("finish")

func finish() -> void:
	current_scene.request_quit()

func capture(name: String) -> void:
	await process_frame; await RenderingServer.frame_post_draw
	var folder = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
	DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder.path_join(name + ("-phone" if ViewportLayout.phone_mode() else "") + ".png"))
