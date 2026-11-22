extends SceneTree
var main
var suffix="desktop"
class HullOverlay extends Node2D:
 var world
 const Hull=preload("res://scripts/player_hull.gd")
 func _draw():
  draw_set_transform(world.player,world.bank)
  for polygon in Hull.shape(world.run.ship_id).polygons:
   var line=PackedVector2Array(polygon);line.append(line[0]);draw_polyline(line,Color("7dffbd"),1.3,true)
  for polygon in Hull.shape(world.run.ship_id).get("holes",[]):
   var line=PackedVector2Array(polygon);line.append(line[0]);draw_polyline(line,Color("ffd186"),1.3,true)

func _initialize():call_deferred("preview")
func capture(name:String):
 assert(main.phase=="flight","Scene preview must show unobstructed flight")
 main.ui.update_hud(main.run,main.world);main.ui.localize_visible();main.painter.queue_redraw()
 await process_frame;await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/revision193/"+suffix+"-"+name+".png"))
func quiet():
 var w=main.world;w.set_process(false);w.set_physics_process(false);w.entities.clear();w.shots.clear();w.missiles.clear();w.hazards.clear();w.enemy_shots.clear();w.minerals.clear();w.player_mines.clear();w.status_effects.clear();w.mission.clear();w.invulnerable=10000
func preview():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/revision193"))
 SaveStore.directory_override="res://tests/.tmp/preview193"
 main=load("res://scenes/main.tscn").instantiate();main.profiles_enabled=false;main.cinematic_enabled=false;main.animate_transitions=false;root.add_child(main);main.transition_busy=true;await process_frame
 if OS.get_cmdline_user_args().has("--phone-preview"):suffix="phone";DisplayServer.window_set_size(Vector2i(844,390))
 else:DisplayServer.window_set_size(Vector2i(1280,720))
 main.set_process(false);main.painter.set_process(false);main.audio.stop_all();Loc.configure("en");main.ui.rebuild();main.run=RunState.create("kestrel");main.world.begin(main.run);main.set_phase("flight");quiet();await process_frame
 var w=main.world;var size=w.bounds();var rect=ViewportLayout.flight_rect(root)
 w.player=Vector2(size.x*.29,rect.get_center().y);main.run.side_level=3
 for kind in ["drone","interceptor","carrier","scavenger","bulwark","sniper"]:
  w.spawn_drone(kind);var e=w.entities.back();var i=w.entities.size()-1;e.p=Vector2(size.x*(.57+.16*(i%2)),rect.position.y+rect.size.y*(.20+.29*(i/2)));e.v=Vector2.ZERO
 await capture("enemy-cast");main.run.time=1.2;await capture("travel-12")
 for id in ["kestrel","aegis","ravager","relic_010","relic_050","relic_100"]:
  main.run.ship_id=id;main.run.side_level=3;await capture("side-"+id)
 w.hazards=[{"kind":"gate","rock_profile":2,"rock_seed":17813,"p":Vector2(size.x*.72,rect.get_center().y),"gap":210.0,"age":1.0,"warning":0.0,"life":16.0}];w.entities.clear();await capture("rock-passage")
 var overlay=HullOverlay.new();overlay.world=w;main.painter.add_child(overlay)
 for id in ["kestrel","aegis","ravager","relic_005","relic_045","relic_100"]:
  main.run.ship_id=id;w.bank=.11;overlay.queue_redraw();await capture("hull-"+id)
 overlay.queue_free();w.bank=0
 w.hazards.clear()
 for i in 3:w.hazards.append({"p":Vector2(size.x*.55+i*55,rect.position.y+rect.size.y*(.24+i*.26)),"v":Vector2(-750-i*30,0),"age":.2+i*.3,"life":3.0,"r":18.0,"warning":0.0})
 await capture("wreck-fragments");w.hazards.clear()
 for biome in 6:
  main.run=RunState.create();main.run.galaxy=biome;main.run.exploration.activity={"key":"preview","type":"surface","challenge":1,"name":"Aeva Prime","seed":17813+biome*73,"biome":biome,"duration":124.0,"min_duration":90.0};w.begin(main.run);main.set_phase("flight");quiet();ExpeditionFlight.setup(w);ExpeditionArt.prepare(ExpeditionBiomes.for_world(w));w.player=Vector2(size.x*.26,rect.position.y+rect.size.y*.38)
  for t in [12.0,38.0,69.0]:
   main.run.route_time=t
   await capture("surface-%d-%d"%[biome,int(t)])
 # Live native frame timings after art/shaders are warm; no external profiler needed.
 main.run=RunState.create("relic_030");main.run.side_level=3;main.run.missile_level=3;main.run.galaxy=30;w.begin(main.run);main.set_phase("flight");quiet();w.invulnerable=10000;w.spawn_timer=10000;w.drone_timer=10000;w.hazard_timer=10000;w.gate_timer=10000
 w.hazards=[{"kind":"gate","rock_profile":2,"rock_seed":17813,"p":Vector2(size.x*.85,size.y*.5),"gap":210.0,"age":0.0,"warning":0.0,"life":30.0,"v":Vector2(-145,0),"r":30.0}]
 for i in 20:w.spawn_asteroid(size.x*.4+(i%5)*size.x*.12,{"y":120.0+(i/5)*110,"r":36.0,"split":true})
 for i in 10:w.spawn_drone(["drone","interceptor","carrier","bulwark","sniper"][i%5]);w.entities.back().p=Vector2(size.x*.62+(i%2)*80,120+(i/2)*95)
 var frames=[];var cpu=[];var last=Time.get_ticks_usec()
 for i in 300:
  var start=Time.get_ticks_usec();w.tick(1.0/60);w.tick_effects(1.0/60);main.painter._process(1.0/60);var elapsed=(Time.get_ticks_usec()-start)/1000.0;await process_frame
  var now=Time.get_ticks_usec()
  if i>59:frames.append((now-last)/1000.0);cpu.append(elapsed)
  last=now
 assert(main.run.time>4.9,"Performance run must advance real gameplay")
 frames.sort();cpu.sort();var report={"simulated_seconds":main.run.time,"mode":suffix,"frames":frames.size(),"frame_median_ms":frames[frames.size()/2],"frame_p95_ms":frames[int(frames.size()*.95)],"process_p95_ms":cpu[int(cpu.size()*.95)],"enemy_cache":EncounterVisuals.enemies.size(),"surface_cache":ExpeditionArt.surface_scenes.size()}
 var f=FileAccess.open("res://../artifacts/revision193/performance-"+suffix+".json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close();print(report)
 main.audio.stop_all();main.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();await process_frame;print("PREVIEW193 COMPLETE ",suffix);quit()
