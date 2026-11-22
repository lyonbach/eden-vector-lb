extends SceneTree
var main
var suffix="desktop"
func _initialize():call_deferred("verify")
func capture(name:String):
 main.ui.update_hud(main.run,main.world);main.ui.localize_visible();main.painter.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/revision194/"+suffix+"-"+name+".png"))
func quiet():
 var w=main.world;w.set_process(false);w.set_physics_process(false);w.entities.clear();w.hazards.clear();w.minerals.clear();w.shots.clear();w.enemy_shots.clear();w.missiles.clear();w.spawn_timer=999;w.drone_timer=999;w.gate_timer=999;w.hazard_timer=999;w.invulnerable=999;w.fire_timer=999
func verify():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/revision194"));SaveStore.directory_override="res://tests/.tmp/preview194"
 main=load("res://scenes/main.tscn").instantiate()
 main.profiles_enabled=false;main.cinematic_enabled=false;main.animate_transitions=false;root.add_child(main);main.transition_busy=true;await process_frame
 if OS.get_cmdline_user_args().has("--phone-preview"):suffix="phone";DisplayServer.window_set_size(Vector2i(844,390))
 else:DisplayServer.window_set_size(Vector2i(1280,720))
 main.set_process(false);main.painter.set_process(false);main.audio.enabled=false;Loc.configure("en");main.ui.rebuild();main.run=RunState.create();main.world.begin(main.run);main.set_phase("flight");quiet();await process_frame
 var w=main.world;var size=w.bounds();var rect=ViewportLayout.flight_rect(root);w.player=Vector2(size.x*.23,rect.get_center().y)
 for i in 4:w.loot(Vector2(size.x*(.40+i*.09),rect.position.y+rect.size.y*.75),["ferrite","crystal","iridium","cobalt"][i],3,false)
 w.spawn_asteroid(size.x*.65,{"special":2});w.entities.back().p=Vector2(size.x*.65,rect.position.y+rect.size.y*.24)
 w.hazards=[{"p":Vector2(size.x*.85,rect.get_center().y),"v":Vector2(-750,0),"age":0.0,"life":4.0,"r":18.0,"warning":1.0}]
 w.floaters=[{"p":Vector2(size.x*.34,rect.position.y+rect.size.y*.55),"text":"+3 FE","color":Color("dcb184"),"life":.8}];w.obstacles.refresh(w)
 for language in Loc.LANGUAGES:Loc.configure(language);await capture("labels-"+language)
 Loc.configure("en");quiet();w.run.galaxy=5
 w.hazards=[{"kind":"gate","rock_profile":2,"rock_seed":17813,"p":Vector2(size.x*.65,rect.get_center().y),"gap":210.0,"v":Vector2(-145,0),"warning":0.0,"life":40.0,"age":1.0}]
 for kind in ["drone","carrier","interceptor"]:w.spawn_drone(kind);w.entities.back().p=Vector2(size.x*.65,30);w.entities.back().base_y=30;w.entities.back().cooldown=999
 for i in 12:w.loot(Vector2(size.x*.65+i*18,45),["ferrite","crystal","iridium","cobalt"][i%4],1,false)
 for frame in 40:w.tick(1.0/60);w.tick_effects(1.0/60)
 await capture("giant-corridor")
 # Stress rendering and simulation with a full mineral field and live weapons.
 main.run.level=80;main.run.speed_level=65;main.run.side_level=3;main.run.missile_level=3;w.fire_timer=0;w.missile_timer=0;w.side_timer=0
 if OS.get_cmdline_user_args().has("--dense"):suffix+="-dense"
 for i in (160 if OS.get_cmdline_user_args().has("--dense") else 32):w.loot(Vector2(size.x*.45+(i%16)*25,rect.position.y+rect.size.y*.3+(i/16)*22),["ferrite","crystal","iridium","cobalt"][i%4],1,false)
 DisplayServer.window_move_to_foreground()
 for i in 15:await process_frame
 var frames=[];var cpu=[];var last=Time.get_ticks_usec()
 for i in 240:
  var start=Time.get_ticks_usec();w.tick(1.0/60);w.tick_effects(1.0/60);main.painter._process(1.0/60);var spent=(Time.get_ticks_usec()-start)/1000.0;await process_frame;var now=Time.get_ticks_usec()
  if i>=60:frames.append((now-last)/1000.0);cpu.append(spent)
  last=now
 frames.sort();cpu.sort();var report={"mode":suffix,"frames":frames.size(),"frame_p95_ms":frames[int(frames.size()*.95)],"process_p95_ms":cpu[int(cpu.size()*.95)]}
 var file=FileAccess.open("res://../artifacts/revision194/performance-"+suffix+".json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"  "));file.close();print(report)
 main.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();print("OBSTACLE PREVIEW194 COMPLETE ",suffix);quit()
