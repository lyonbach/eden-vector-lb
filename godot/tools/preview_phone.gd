extends SceneTree

# Isolated playable preview; never reads or changes the player's real save.
func _initialize() -> void:
	SaveStore.directory_override = "res://tests/.tmp/phone-preview"
	call_deferred("preview")

func preview() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	root.close_requested.connect(func(): main.save_game(); quit())
	await process_frame; await process_frame
	DisplayServer.window_set_title("Galaxy Miner 0.4 · Telefon Önizlemesi")
	if OS.get_cmdline_user_args().has("--capture-preview"):
		await capture("godot-04-phone-menu")
		main.start_run()
		main.run.route = 1; main.run.cleared_routes = 1
		main.run.cargo = {"ferrite": 120, "crystal": 70, "iridium": 14}
		main.run.side_level = 1; main.run.missile_level = 1; main.run.hull -= 20
		main.set_phase("hangar")
		for tab in ["weapons", "maintenance", "support"]:
			main.ui.select_hangar_tab(tab)
			await capture("godot-04-phone-" + tab)
		main.ui.select_hangar_tab("weapons")
		main.set_phase("flight"); main.ui.banner_left = 0
		main.world.invulnerable = 100
		await create_timer(0.7).timeout
		await capture("godot-04-phone-flight")
		main.set_phase("menu")
	if OS.get_cmdline_user_args().has("--preview-hangar"):
		main.start_run(); main.run.route = 1; main.run.cleared_routes = 1
		main.run.cargo = {"ferrite": 120, "crystal": 70, "iridium": 14}; main.run.hull -= 20
		main.set_phase("hangar")

func capture(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var folder = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
	DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder.path_join(name + ".png"))
