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
func layout(ui: GameUI,key: String,label: String):
 var bounds=Rect2(ui.root.position-Vector2.ONE,ui.root.size*ui.root.scale+Vector2.ONE*2)
 var nodes=ui.screens[key].find_children('*','Button',true,false)
 var visible=[]
 for b in nodes:
  if not b.is_visible_in_tree():continue
  var inside_scroll=false
  var parent=b.get_parent()
  while parent!=ui.root and parent!=null:
   if parent is ScrollContainer:inside_scroll=true;break
   parent=parent.get_parent()
  if not inside_scroll:check(bounds.encloses(b.get_global_rect()),label+" button within safe area: "+b.text)
  if not inside_scroll:visible.append(b)
 for i in visible.size():
  for j in range(i+1,visible.size()):
   var overlap=visible[i].get_global_rect().intersection(visible[j].get_global_rect())
   check(overlap.size.x<1 or overlap.size.y<1,label+" buttons do not overlap: "+visible[i].text+"/"+visible[j].text)
func tests():
 SaveStore.directory_override='res://tests/.tmp/expedition-ui'
 for slot in ['preferences','profile','active','manual','checkpoint','manual_1','manual_2','manual_3','manual_4']:SaveStore.write(slot,{})
 var main=load('res://scenes/main.tscn').instantiate();root.add_child(main);await process_frame;await process_frame
 for size in [Vector2i(1280,590),Vector2i(844,390)]:
  root.size=size;await process_frame;await process_frame
  for locale in ExpeditionText.LOCALES:
   Loc.configure(locale);main.ui.rebuild();main.set_phase('menu');main._on_action('start','')
   layout(main.ui,'new_game',str(size)+'/'+locale+'/new')
   main._on_action('fleet','');tap(main.ui.widgets.fleet_next)
   var esc=InputEventKey.new();esc.physical_keycode=KEY_ESCAPE;esc.pressed=true;root.push_input(esc,true)
   check(not main.ui.screens.fleet.visible and main.ui.screens.new_game.visible,'Escape closes the top fleet panel before the underlying new campaign')
   main.start_run();main.finish_story();main.run.stage=4;main.run.route=2;main.run.cleared_stages=900;main.run.cargo={'ferrite':100000,'crystal':100000,'iridium':100000,'cobalt':100000};main.set_phase('hangar')
   layout(main.ui,'hangar',str(size)+'/'+locale+'/hangar')
   main.ui.show_exploration(main.run,1);layout(main.ui,'exploration',str(size)+'/'+locale+'/exploration');main.ui.screens.exploration.hide()
   main.pause_game();main.set_phase('paused');main.show_saves();await process_frame;await process_frame
   layout(main.ui,'saves',str(size)+'/'+locale+'/saves')
   var scroll=main.ui.screens.saves.find_children('*','ScrollContainer',true,false)[0]
   scroll.scroll_vertical=int(scroll.get_v_scroll_bar().max_value);await process_frame;await process_frame
   main.ui.widgets.save_names[3].text='Atlas '+locale
   tap(main.ui.widgets.save_write[3])
   check(SaveStore.read('manual_4').slot_name=='Atlas '+locale,'The fourth named slot is reachable and saves via native touch: '+locale)
   scroll.scroll_vertical=0;await process_frame;await process_frame
   main.ui.widgets.save_names[0].text='draft '+locale;main.ui.rebuild();main.show_saves();await process_frame
   check(main.ui.widgets.save_names[0].text=='draft '+locale,'A resize preserves an unfinished save name: '+locale)
   main._on_action('load_named','3')
   check(main.phase=='paused' and SaveStore.read('active').run.run_id==main.run.run_id,'Loading a named slot also updates Continue: '+locale)
   main.run.credits=0;main.run.shield=0;main.run.hull=1;main.set_phase('flight');main.world.invulnerable=0
   main.world.hurt(100)
   if main.cinematic_enabled:
    check(main.ui.opening.movie_id=='game_over','The final loss starts the narrated ending: '+locale)
    tap(main.ui.opening_skip)
   check(main.phase=='game_over' and main.ui.screens.gameover_story.visible,'Losing the ship with no credits triggers the ending: '+locale)
   layout(main.ui,'gameover_story',str(size)+'/'+locale+'/ending')
   check(main.ui.widgets.gameover_reason.text==ExpeditionText.t('ending_no_credits') and main.audio.track.is_empty(),'The credits ending gives the correct reason without menu music: '+locale)
   tap(main.ui.widgets.gameover_load)
   check(main.ui.screens.saves.visible,'The ending can open saved campaigns directly: '+locale)
   main.ui.screens.saves.hide()
   main.ui.rebuild()
   check(main.ui.screens.gameover_story.visible,'Resizing preserves the ending: '+locale)
   main._on_action('gameover_close','')
   check(not main.ui.screens.gameover_story.visible and main.ui.screens.loss.visible,'End scene returns to reachable load/new-game actions: '+locale)
 main.queue_free();await process_frame
 print('EXPEDITION UI TESTS: %d passed, %d failed'%[passed,failed]);quit(1 if failed else 0)
