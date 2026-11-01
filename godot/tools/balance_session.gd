extends SceneTree
# An independent real-economy session: no test panel, resources, unlocks or invulnerability cheats.
func _initialize() -> void:
	SaveStore.directory_override = "user://galaxy_miner_balance08"
	call_deferred("launch")
func launch() -> void:
	var main=load("res://scenes/main.tscn").instantiate(); root.add_child(main); current_scene=main
	await process_frame
	root.close_requested.connect(main.request_quit)
	DisplayServer.window_set_title("Galaxy Miner 0.8.1 · DENGE DENEMESİ / HİLESİZ AYRI KAYIT")
	if not main.load_game(): main.start_run()
