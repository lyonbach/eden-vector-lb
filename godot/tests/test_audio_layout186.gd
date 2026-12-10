extends SceneTree
var passed:=0
var failed:=0
func _initialize():call_deferred("tests")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error(label)
func tests():
 SaveStore.directory_override="res://tests/.tmp/audio-layout186"
 var world=FlightWorld.new();root.add_child(world);world.set_process(false);world.set_physics_process(false)
 var cues=[];world.sound.connect(func(cue):cues.append(cue))
 var ids=["kestrel","aegis","ravager"]
 for i in range(1,101):ids.append("relic_%03d"%i)
 for id in ids:
  for level in [1,120]:
   var state=RunState.create(id);state.level=level;state.speed_level=100 if level==120 else 1;world.begin(state);world.entities.clear();cues.clear();world.fire_weapon()
   check(cues.size()==1 and not world.shots.is_empty(),"Exactly one firing cue accompanies a real salvo "+id+str(level))
   var cue=str(cues[0]) if not cues.is_empty() else "";var base=SoundSystem.SIGNATURE_SOUNDS.get(cue,{}).get("source",cue)
   check(cue in SoundSystem.WEAPONS and ResourceLoader.exists("res://assets/audio/"+base+".wav"),"Every emitted main cue resolves to a weapon stream "+id)
   if state.ship().generation>0:check(not cue.begins_with("side_") and cue!="missile","Main signature never borrows the auxiliary mix "+id)
 for pair in [["relic_010","signature_crossfire"],["relic_020","signature_crossfire"],["relic_029","signature_hunter"]]:
  var state=RunState.create(pair[0]);world.begin(state);cues.clear();world.fire_weapon();check(cues==[pair[1]],"Reported hull uses its foreground cue "+state.ship().title)
 world.queue_free();await process_frame
 var main=load("res://scenes/main.tscn").instantiate();main.profiles_enabled=false;main.cinematic_enabled=false;main.animate_transitions=false;root.add_child(main);main.world.set_process(false);main.world.set_physics_process(false)
 for size in [Vector2i(844,390),Vector2i(1280,590),Vector2i(1920,1080)]:
  root.size=size;await process_frame
  for locale in Loc.LANGUAGES:
   Loc.configure(locale)
   for unlocked in [false,true]:
    main.profile=CampaignProfile.normalize({})
    if unlocked:main.profile.difficulty_records.hardest={"completed":true}
    main.ui.rebuild();main.set_phase("menu");main.ui.show_new_game("standard",main.profile.ships,"kestrel");main.ui.shift_difficulty_page(1);main.ui.localize_visible();await process_frame
    var info:Label=main.ui.widgets.difficulty_info;var info_rect=info.get_global_rect()
    check(not info_rect.intersects(main.ui.widgets.new_game_start.get_global_rect()),"Description stays above Start "+locale+str(size)+str(unlocked))
    check(info.get_visible_line_count()==info.get_line_count(),"Whole difficulty explanation fits "+locale+str(size)+str(unlocked))
    check(info.get_theme_font_size("font_size")>=14,"Explanation remains readable "+locale+str(size))
    for mode in Difficulty.POSTGAME:
     var choice:Button=main.ui.widgets["difficulty_"+mode]
     check(choice.size.y<=56.01 and choice.get_combined_minimum_size().y<=56.01,"Locked two-line button respects its allocated height "+locale+mode)
     check(not choice.get_global_rect().intersects(info_rect),"Choice frame never overlaps the explanation "+locale+mode)
     check(choice.tooltip_text.is_empty(),"No floating requirement obscures the choices "+locale+mode)
 main.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();await process_frame
 print("AUDIO LAYOUT186: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
