extends SceneTree
var main
var passed:=0
var failed:=0
var rows=[]
func _initialize():call_deferred("validate")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error(label)
func fire(id:String,weapon:String=""):
 main.run=RunState.create(id)
 if not weapon.is_empty():main.run.weapon_id=weapon
 main.world.begin(main.run);main.set_phase("flight");main.audio.music_enabled=false;main.audio.set_track("");main.world.set_process(false);main.world.set_physics_process(false);main.world.entities.clear()
 main.world.fire_weapon();main.painter.queue_redraw()
func capture(name:String):
 main.ui.localize_visible();main.painter.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../artifacts/revision186/"+name+".png"))
func validate():
 if DisplayServer.get_name()=="headless":push_error("Run this native audio verifier without --headless; use --audio-driver Dummy for silent capture.");quit(2);return
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/revision186"))
 SaveStore.directory_override="res://tests/.tmp/native186";main=load("res://scenes/main.tscn").instantiate();main.profiles_enabled=false;main.cinematic_enabled=false;main.animate_transitions=false;root.add_child(main);main.set_process(false);main.painter.set_process(false);main.world.set_process(false);main.world.set_physics_process(false)
 var phone=OS.get_cmdline_user_args().has("--phone-preview");DisplayServer.window_set_title("Galaxy Miner · Ses ve menü doğrulama");DisplayServer.window_set_size(Vector2i(844,390) if phone else Vector2i(1280,720));await process_frame
 if not OS.get_cmdline_user_args().has("--ui-only"):
  var ids=["kestrel","aegis","ravager"]
  for i in range(1,101):ids.append("relic_%03d"%i)
  for id in ids:
   var count=0
   for n in main.audio.counters.values():count+=int(n)
   fire(id)
   var after=0
   for n in main.audio.counters.values():after+=int(n)
   check(after==count+1,"Native audio accepts the real firing event for "+id)
   check(main.audio.voices.any(func(v):return v.playing and v.stream!=null),"A loaded stream plays for "+id)
   for voice in main.audio.voices:voice.stop()
  var bus=AudioServer.get_bus_index(main.audio.sfx_bus_name);var recorder=AudioEffectRecord.new();AudioServer.add_bus_effect(bus,recorder)
  var samples=[]
  for i in range(1,9):samples.append(["relic_%03d"%i,""])
  samples.append_array([["relic_029",""],["relic_010",""],["relic_020",""]])
  for weapon in ["pulse","laser","plasma","magma","microwave","hybrid"]:samples.append(["kestrel",weapon])
  for sample in samples:
   recorder.set_recording_active(true);await create_timer(.08).timeout;fire(sample[0],sample[1]);await create_timer(.85).timeout;recorder.set_recording_active(false)
   var clip=recorder.get_recording();var data=clip.data;var peak=0.0;var energy=0.0
   for at in range(0,data.size(),2):
    var value=data.decode_s16(at)/32768.0;peak=maxf(peak,absf(value));energy+=value*value
   var rms=sqrt(energy/maxi(1,data.size()/2));var name=sample[0]+("-"+sample[1] if not sample[1].is_empty() else "")
   check(rms>.005 and peak>.03,"Audible post-mixer energy for "+name)
   check(peak<.52,"One-shot remains inside the SFX limiter "+name)
   clip.save_to_wav(ProjectSettings.globalize_path("res://../artifacts/revision186/after-"+name+".wav"));rows.append({"sample":name,"rms":rms,"peak":peak,"rms_db":linear_to_db(rms)})
  var f=FileAccess.open("res://../artifacts/revision186/native-audio.json",FileAccess.WRITE);f.store_string(JSON.stringify({"passed":passed,"failed":failed,"clips":rows},"  "));f.close()
 for locale in Loc.LANGUAGES:
  Loc.configure(locale);main.profile=CampaignProfile.normalize({});main.ui.rebuild();main.set_phase("menu");main.audio.set_track("");main.ui.show_new_game("standard",main.profile.ships,"kestrel");main.ui.shift_difficulty_page(1)
  if not phone:
   var motion=InputEventMouseMotion.new();motion.position=main.ui.widgets.difficulty_extreme.get_global_transform_with_canvas()*(main.ui.widgets.difficulty_extreme.size*.5);root.push_input(motion,true);await create_timer(.75).timeout
  await capture(("phone" if phone else "desktop")+"-locked-"+locale)
  main.profile.difficulty_records.standard={"completed":true};main.ui.update_difficulty_profile(main.profile);main.ui.show_new_game("impossible",main.profile.ships,"kestrel");await capture(("phone" if phone else "desktop")+"-unlocked-"+locale)
 main.audio.stop_all();await create_timer(.15).timeout;main.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();await process_frame
 print("NATIVE186: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
