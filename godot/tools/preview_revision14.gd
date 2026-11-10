extends SceneTree
var main
func _initialize():call_deferred("preview")
func capture(name:String):
 await process_frame;await process_frame;await RenderingServer.frame_post_draw
 var dir=ProjectSettings.globalize_path("res://../artifacts/revision14/screens"+("-phone" if ViewportLayout.phone_mode() else ""));DirAccess.make_dir_recursive_absolute(dir)
 root.get_texture().get_image().save_png(dir+"/"+name+".png")
func preview():
 SaveStore.directory_override="res://tests/.tmp/preview14"
 for key in ["active","profile","preferences"]:SaveStore.write(key,{})
 main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
 main.audio.enabled=false;main.set_process(false);main.world.set_physics_process(false);main.world.set_process(false)
 for g in [0,2,4,7,19,30,60,90]:
  main.run=RunState.create();main.run.galaxy=g;main.run.stage=8;main.run.route=2;main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight")
  main.world.spawn_enemy_wave();main.world.entities[0].p=Vector2(900,450);main.ui.update_hud(main.run,main.world);await capture("galaxy-"+str(g+1))
 main.run.route=3;main.world.begin(main.run);main.world.spawn_boss();main.world.get_boss().p=Vector2(1200,450);main.ui.update_hud(main.run,main.world);await capture("dyson-boss")
 for locale in ["tr","de","ru"]:
  Loc.configure(locale);main.ui.rebuild();main.run=RunState.create();main.run.stage=1;main.run.route=2;main.world.begin(main.run);main.set_phase("hangar");main._on_action("depart","");await capture("discovery-"+locale)
 main.queue_free();await process_frame;quit()
