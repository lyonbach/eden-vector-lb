extends SceneTree
var main
func _initialize():call_deferred("preview")
func capture(name: String):
 await process_frame;await process_frame;await RenderingServer.frame_post_draw
 var folder=ProjectSettings.globalize_path("res://../artifacts/expedition11")
 DirAccess.make_dir_recursive_absolute(folder)
 root.get_texture().get_image().save_png(folder.path_join(name+".png"))
func preview():
 SaveStore.directory_override="res://tests/.tmp/expedition-preview"
 for slot in ["profile","preferences","active"]:SaveStore.write(slot,{})
 main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
 await process_frame;await process_frame
 main.audio.enabled=false
 for locale in ["tr","en","ru"]:
  Loc.configure(locale);main.ui.rebuild();main.set_phase("menu")
  main._on_action("start","");await capture("new-game-"+locale)
  main.start_run();main.finish_story();main.run.route=2;main.run.stage=1;main.world.reset_field();main.set_phase("hangar")
  main.ui.show_exploration(main.run,0);await capture("exploration-"+locale)
  main.ui.screens.exploration.hide();main.set_phase("paused");main.show_saves();await capture("saves-"+locale)
 Loc.configure("tr");main.ui.rebuild()
 for stage in [1,4,7]:
  main.run=RunState.create();main.run.route=2;main.run.stage=stage;main.world.begin(main.run);main.set_phase("hangar");main.begin_expedition(false);main.finish_story()
  main.run.route_time=12;main.world.player=Vector2(480,440);main.world.tick(.01);main.world.set_physics_process(false)
  await capture("flight-"+main.run.exploration.activity.type)
 main.run.credits=0;main.run.hull=0;main.set_phase("game_over");await capture("gameover-tr")
 quit()
