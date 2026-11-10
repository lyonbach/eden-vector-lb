extends SceneTree
var main
var issues=[]
var captures=0
func _initialize():call_deferred("preview")
func capture(name:String):
 main.ui.localize_visible();await process_frame;await process_frame;RenderingServer.force_draw()
 for n in main.ui.root.find_children("*","Label",true,false):
  if not n.is_visible_in_tree() or not n.has_meta("layout_size"):continue
  var target:Vector2=n.get_meta("layout_size")
  if n.autowrap_mode!=TextServer.AUTOWRAP_OFF and n.get_line_count()*n.get_line_height()>target.y+3:
   issues.append({"screen":name,"text":n.text,"height":target.y,"needed":n.get_line_count()*n.get_line_height()})
 var dir=ProjectSettings.globalize_path("res://../artifacts/revision15/screens"+("-phone" if ViewportLayout.phone_mode() else "-desktop"));DirAccess.make_dir_recursive_absolute(dir)
 root.get_texture().get_image().save_png(dir+"/"+name+".png");captures+=1
func preview():
 SaveStore.directory_override="res://tests/.tmp/preview15"
 for slot in ["active","profile","preferences"]:SaveStore.write(slot,{})
 main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
 main.audio.enabled=false;main.set_process(false);main.world.set_physics_process(false);main.world.set_process(false)
 main.profile.ships=Catalog.SHIPS.keys()+range(1,14).map(func(i):return "relic_%03d"%i)
 for locale in ["tr","en","de","ru","it","es"]:
  Loc.configure(locale);main.ui.rebuild();main.set_phase("menu");main._on_action("start","");main._on_action("new_ship_page","1");await capture("new-ships-"+locale)
  main.run=RunState.create("relic_099");main.run.galaxy=99;main.run.stage=9;main.run.route=2;main.run.cleared_stages=999;main.run.level=120;main.run.speed_level=100;main.world.begin(main.run);main.set_phase("hangar");await capture("hangar-"+locale)
  for tab in ["speed","maneuver","modules","support","maintenance","refit"]:
   main.ui.select_hangar_tab(tab);await capture(tab+"-"+locale)
  main.ui.screens.help.show();await capture("guide-"+locale);main.ui.screens.help.hide()
  main.set_phase("story");main.story_kind="transmission";main.show_story_page();await capture("story-"+locale)
 Loc.configure("tr");main.ui.rebuild()
 for kind in ["surface","cave"]:
  for g in [0,49,99]:
   main.run=RunState.create();main.run.galaxy=g;main.run.stage=4;main.run.route=2
   main.run.exploration.activity={"key":"preview","type":kind,"seed":Campaign.encounter_seed(g,4,7),"biome":g%6,"min_duration":100.0,"duration":124.0,"target":5,"challenge":1,"challenge_progress":g*10+4}
   main.world.begin(main.run);main.run.route_time=90;main.set_phase("flight");main.world.spawn_timer=999;main.world.drone_timer=0;ExpeditionFlight.spawn(main.world);main.ui.update_hud(main.run,main.world)
   await capture(kind+"-g"+str(g+1))
 main.run=RunState.create();main.run.galaxy=30;main.run.stage=8;main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight");main.ui.update_hud(main.run,main.world);await capture("dyson-g31")
 var path=ProjectSettings.globalize_path("res://../artifacts/revision15/ui-audit"+("-phone" if ViewportLayout.phone_mode() else "-desktop")+".json")
 var f=FileAccess.open(path,FileAccess.WRITE);f.store_string(JSON.stringify({"captures":captures,"wrapped_label_issues":issues},"  "));f.close()
 print("VISUAL 15: ",captures," captures; wrapped label issues=",issues.size())
 main.queue_free();await process_frame;quit(1 if not issues.is_empty() else 0)
