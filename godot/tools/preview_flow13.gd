extends SceneTree
var main
var panel
func _initialize():call_deferred("preview")
func capture(name:String):
 await process_frame;await process_frame;await RenderingServer.frame_post_draw
 var dir=ProjectSettings.globalize_path("res://../artifacts/flow13/screens"+("-phone" if ViewportLayout.phone_mode() else ""));DirAccess.make_dir_recursive_absolute(dir)
 root.get_texture().get_image().save_png(dir+"/"+name+".png")
func preview():
 SaveStore.directory_override="res://tests/.tmp/flow13-preview"
 for key in ["active","profile","preferences"]:SaveStore.write(key,{})
 main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
 main.audio.enabled=false;main.world.set_physics_process(false)
 panel=load("res://tools/flow_test_panel.gd").new();panel.main=main;root.add_child(panel);panel.toggle();await capture("simple-test-help")
 panel.toggle();main.start_run();main.finish_story();main.world.set_physics_process(false);panel.step();await capture("first-paid-hangar")
 main._on_action("depart","");main.world.set_physics_process(false);main.run.route_time=18;main.ui.update_hud(main.run,main.world);await capture("mixed-play")
 panel.toggle();await capture("progress-counter");panel.toggle()
 for g in [0,4,19,49,99]:
  main.run=RunState.create();main.run.galaxy=g;main.run.stage=9;main.run.route=2;main.run.route_time=25;main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight");main.world.set_physics_process(false);await capture("landmarks-g"+str(g+1))
 panel.queue_free();main.queue_free();await process_frame;quit()
