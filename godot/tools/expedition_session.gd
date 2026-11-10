extends SceneTree
func _initialize():
 SaveStore.directory_override="user://galaxy_miner_worlds12_preview"
 call_deferred("launch")
func launch():
 var main=load("res://scenes/main.tscn").instantiate();root.add_child(main);current_scene=main
 await process_frame;await process_frame
 if not SaveStore.read("testbench").has("god_mode"):SaveStore.write("testbench",{"god_mode":false})
 if not main.load_game():main.run=RunState.create();main.world.begin(main.run);main.set_phase("menu")
 var bench=load("res://tools/testbench.gd").new();bench.main=main;root.add_child(bench)
 root.close_requested.connect(func():bench.close_panel();main.request_quit())
 DisplayServer.window_set_title("Galaxy Miner 1.2 — Dünyalar / Ayrı Test Kaydı")
 bench.open_panel();bench.select_tab("worlds")
