extends SceneTree
var passed=0
var failed=0
func check(v: bool,label: String):
 if v:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func _initialize():call_deferred("tests")
func tap(c: Control):
 var at=c.get_global_transform_with_canvas()*(c.size*.5)
 for down in [true,false]:
  var e=InputEventScreenTouch.new();e.index=0;e.pressed=down;e.position=at;root.push_input(e,true)
func swipe(c:Control):
 var start=c.get_global_transform_with_canvas()*(c.size*Vector2(.5,.85))
 var touch=InputEventScreenTouch.new();touch.index=0;touch.position=start;touch.pressed=true;root.push_input(touch,true)
 for i in 10:
  var drag=InputEventScreenDrag.new();drag.index=0;drag.position=start+Vector2(0,-14*(i+1));drag.relative=Vector2(0,-14);root.push_input(drag,true);await process_frame
 touch=InputEventScreenTouch.new();touch.index=0;touch.position=start-Vector2(0,140);root.push_input(touch,true);await process_frame
func tests():
 SaveStore.directory_override="res://tests/.tmp/worlds-ui12"
 for key in ["profile","preferences","active","testbench"]:SaveStore.write(key,{})
 var main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
 main.audio.enabled=false
 for size in [Vector2i(1280,590),Vector2i(844,390),Vector2i(667,375)]:
  root.size=size;await process_frame;await process_frame
  for locale in ExpeditionText.LOCALES:
   Loc.configure(locale);main.ui.rebuild();main.run=RunState.create();main.run.stage=1;main.run.route=2;main.world.begin(main.run);main.set_phase("hangar")
   tap(main.ui.widgets.explore_button)
   check(main.ui.screens.exploration.visible,"Colored panel trim cannot intercept native Explore touch")
   await process_frame;await process_frame
   var body=main.ui.widgets.expedition_help
   check(body.size.y>=100,"Mission instructions have a usable reading area")
   if body.get_content_height()>body.size.y:
    await swipe(body)
    check(body.get_v_scroll_bar().value>0,"Mission instructions scroll with a real finger gesture: "+locale)
   body.get_v_scroll_bar().value=body.get_v_scroll_bar().max_value;await process_frame
   check(body.text.contains(ExpeditionText.t("brief_reward")),"Reward and permanent module explanation remain reachable")
   tap(main.ui.widgets.expedition_launch)
   check(main.phase=="story" and main.ui.widgets.story_map.visible and main.ui.widgets.story_art.clip_contents,"Mission briefing shows the matching site illustration")
   var text=main.ui.widgets.story_body
   var activity: Dictionary=main.run.exploration.activity
   check(text.text.contains(ExpeditionText.t("brief_survey")%[5,int(activity.min_duration),int(activity.duration)]),"Briefing explains the exact five-sample objective and timing")
   if size==Vector2i(844,390) and locale=="en":
    main.story_payload.text="Old briefing"
    main.save_game()
    Loc.configure("ru")
    check(main.load_game() and text.text.begins_with(MissionBriefing.opening_line(activity))
     and main.ui.widgets.story_page.text==Loc.t("SEFER GÜNLÜĞÜ"),"Loading regenerates a briefing and its heading in the current language")
    Loc.configure(locale);main.show_story_page();main.ui.localize_visible()
   main.finish_story();main.world.set_physics_process(false);main.ui.update_hud(main.run,main.world)
   check(main.ui.widgets.route.text.contains(ExpeditionText.t("biome_"+ExpeditionBiomes.for_world(main.world).kind)),"Flight HUD identifies its actual biome")
   check(main.ui.widgets.objective.text.contains("0/5"),"Flight HUD shows the real objective count")
   main.pause_game();main.finish_expedition(false);main.finish_story()
 var bench=load("res://tests/fixtures/legacy_testbench.gd").new();bench.main=main;root.add_child(bench);bench.open_panel();bench.select_tab("worlds")
 for b in bench.pages.worlds.find_children("*","Button",true,false):
  check(bench.root.get_global_rect().encloses(b.get_global_rect()),"Atlas action stays in its test safe area")
 bench.close_panel();bench.queue_free();main.queue_free();await process_frame
 print("WORLDS UI 12 TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
