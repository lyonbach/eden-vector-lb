extends SceneTree

func _initialize() -> void:
	# This launcher owns its own profile, active save and checkpoints.
	SaveStore.directory_override = "res://tests/.tmp/cheat-preview" if OS.get_cmdline_user_args().has("--capture-cheats") else "user://galaxy_miner_test"
	call_deferred("launch")

func launch() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	if not main.load_game(): main.start_run()
	var bench = load("res://tools/testbench.gd").new()
	bench.main = main; root.add_child(bench)
	root.close_requested.connect(func(): bench.close_panel(); main.request_quit())
	DisplayServer.window_set_title("Galaxy Miner 0.8.1 · GEÇİCİ TEST MODU / F2")
	bench.open_panel()
	if OS.get_cmdline_user_args().has("--capture-cheats"):
		for tab in ["jump", "loadout", "story", "save"]:
			bench.select_tab(tab); await capture("panel-" + tab)
		bench.galaxy.value = 2; bench.stage.value = 10; bench.execute("galaxy_end")
		await capture("galaxy-reward")
		bench.open_panel(); bench.execute("belt")
		await create_timer(1.2).timeout; await capture("belt")
		bench.open_panel(); bench.execute("advance")
		await capture("transmission")
		bench.open_panel(); bench.execute("ending")
		await capture("ending")
		bench.open_panel(); bench.execute("intro")
		await capture("intro")
		main.request_quit()

func capture(name: String) -> void:
	await process_frame; await RenderingServer.frame_post_draw
	var folder = ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
	DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder.path_join("cheat-" + name + ("-phone" if ViewportLayout.phone_mode() else "") + ".png"))
