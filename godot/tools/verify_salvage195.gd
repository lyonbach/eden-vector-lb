extends SceneTree
var main
var suffix="desktop"
func _initialize():call_deferred("verify")
func capture(name:String):
 main.ui.update_hud(main.run,main.world);main.ui.localize_visible();main.painter.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/revision195/"+suffix+"-"+name+".png"))
func quiet():
 var w=main.world;w.set_process(false);w.set_physics_process(false);w.entities.clear();w.minerals.clear();w.hazards.clear();w.shots.clear();w.missiles.clear();w.enemy_shots.clear();w.fire_timer=999;w.spawn_timer=999;w.drone_timer=999;w.gate_timer=999;w.hazard_timer=999;w.invulnerable=999
func verify():
 SaveStore.directory_override="res://tests/.tmp/preview195";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/revision195"))
 main=load("res://scenes/main.tscn").instantiate();main.profiles_enabled=false;main.cinematic_enabled=false;main.animate_transitions=false;root.add_child(main);main.transition_busy=true;await process_frame
 if OS.get_cmdline_user_args().has("--phone-preview"):suffix="phone";DisplayServer.window_set_size(Vector2i(844,390))
 else:DisplayServer.window_set_size(Vector2i(1280,720))
 await process_frame;main.set_process(false);main.painter.set_process(false);main.audio.enabled=false;Loc.configure("en");main.ui.rebuild();main.run=RunState.create();main.run.galaxy=2;main.world.begin(main.run);main.set_phase("flight");quiet()
 var w=main.world;var size=w.bounds();var rect=ViewportLayout.flight_rect(root)
 for i in 6:
  w.spawn_drone("manta" if i%2==0 else "leech");var e=w.entities.back();e.p=Vector2(size.x*(.40+.16*(i%3)),rect.position.y+rect.size.y*(.24+.48*(i/3)));e.base_y=e.p.y;e.age=i*.43;e.cooldown=999
 await capture("void-aliens")
 main.painter.clock+=.6
 for e in w.entities:e.age+=.6
 await capture("void-aliens-motion")
 quiet();main.run.route_time=main.run.route_spec().duration
 for i in 4:w.loot(Vector2(size.x*(.45+i*.10),rect.get_center().y),["ferrite","crystal","iridium","cobalt"][i],2,false)
 w.finish_transition_if_clear();assert(w.salvage_left>0)
 for lang in Loc.LANGUAGES:
  Loc.configure(lang);await capture("salvage-"+lang)
 var before=main.run.cargo.duplicate();main.transition_busy=false;main._on_action("finish_salvage","");main.transition_busy=true
 assert(main.phase=="hangar" and main.run.cargo==before,"Continue must not grant uncollected minerals")
 main.ui.toast_left=0;main.ui.widgets.toast.hide();main.ui.select_hangar_tab("speed")
 for lang in Loc.LANGUAGES:
  Loc.configure(lang);main.ui.update_hangar(main.run);main.ui.localize_visible();assert(not main.ui.widgets.has("calibrate_weapon"));await capture("weapon-guide-"+lang)
 main.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();VoidCreatures.textures.clear();print("SALVAGE PREVIEW195 COMPLETE ",suffix);quit()
