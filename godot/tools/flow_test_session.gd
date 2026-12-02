extends SceneTree
func _initialize():
 SaveStore.directory_override="user://galaxy_miner_flow13_test"
 call_deferred("launch")
func launch():
 var main=load("res://scenes/main.tscn").instantiate()
 root.add_child(main);current_scene=main
 await process_frame;await process_frame
 if not main.load_game():main.set_phase("menu")
 var panel=load("res://tools/flow_test_panel.gd").new();panel.main=main;root.add_child(panel)
 root.close_requested.connect(main.request_quit)
 DisplayServer.window_set_title("%s %s — Akış Testi / F6" % [ProjectSettings.get_setting("application/config/name"), ProjectSettings.get_setting("application/config/version")])
 panel.toggle()
