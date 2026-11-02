extends SceneTree
var passed=0
var failed=0
func check(value: bool,label: String):
 if value:passed+=1
 else:failed+=1;push_error('FAIL '+label)
func _initialize():call_deferred('tests')
func touch(index: int,pressed: bool,at: Vector2,canceled: bool=false):
 var event=InputEventScreenTouch.new();event.index=index;event.pressed=pressed;event.position=at;event.canceled=canceled;root.push_input(event,true)
func drag(index: int,at: Vector2,relative: Vector2):
 var event=InputEventScreenDrag.new();event.index=index;event.position=at;event.relative=relative;root.push_input(event,true)
func point(control: Control) -> Vector2:
 return control.get_global_transform_with_canvas()*Vector2(control.size.x*.4,control.size.y*.7)
func swipe(control: Control,index: int=7):
 var at=point(control);touch(index,true,at)
 for i in 4:
  drag(index,at-Vector2(0,35*(i+1)),Vector2(0,-35));await process_frame
 touch(index,false,at-Vector2(0,140));await process_frame
func mouse_button(control: Control,button: MouseButton,pressed: bool):
 var event=InputEventMouseButton.new();event.position=point(control);event.button_index=button;event.pressed=pressed;event.factor=1;root.push_input(event,true)
func tests():
 SaveStore.directory_override='res://tests/.tmp/touch-scroll'
 SaveStore.write('preferences',{});SaveStore.write('profile',{})
 var main=load('res://scenes/main.tscn').instantiate();root.add_child(main)
 await process_frame;await process_frame
 for size in [Vector2i(1280,590),Vector2i(844,390)]:
  root.size=size;await process_frame;await process_frame
  for locale in Loc.LANGUAGES:
   main.set_phase('menu');main._on_action('language',locale);main.ui.screens.settings.hide()
   for panel in ['help','records']:
    if panel=='help':main._on_action('help','')
    else:main.ui.show_records(CampaignProfile.normalize({}))
    await process_frame;await process_frame
    var control=main.ui.screens[panel].find_children('*','ScrollContainer',true,false)[0]
    var bar=control.get_v_scroll_bar();bar.value=0
    check(bar.max_value>bar.page,'Long text has reachable overflow: %s/%s/%s'%[size,locale,panel])
    var selected=main.selected_ship
    await swipe(control)
    check(bar.value>10,'Native swipe over text scrolls: %s/%s/%s'%[size,locale,panel])
    check(main.selected_ship==selected and not main.world.dragging,'Modal swipes cannot select underlying ships or start flight: '+locale+'/'+panel)
    var at=point(control);touch(7,true,at);drag(7,at-Vector2(0,20000),Vector2(0,-20000));await process_frame
    check(is_equal_approx(bar.value,bar.max_value-bar.page),'A swipe can reach the last text: '+locale+'/'+panel)
    var bottom=bar.value;drag(7,at-Vector2(0,19940),Vector2(0,60));await process_frame
    check(bar.value<bottom,'Reversing at the bottom moves immediately: '+locale+'/'+panel)
    touch(7,false,at-Vector2(0,19940));bar.value=0
    mouse_button(control,MOUSE_BUTTON_WHEEL_DOWN,true);await process_frame
    check(bar.value>0,'Desktop wheel remains available: '+locale+'/'+panel)
    main.ui.screens[panel].hide()
 Loc.configure('tr');main.ui.rebuild();main.set_phase('menu');main._on_action('help','');await process_frame;await process_frame
 var control=main.ui.screens.help.find_children('*','ScrollContainer',true,false)[0];var bar=control.get_v_scroll_bar();bar.value=0
 var at=point(control);touch(4,true,at);touch(5,true,at)
 drag(5,at-Vector2(0,100),Vector2(0,-100));await process_frame
 check(bar.value==0,'Second finger cannot steal a text gesture')
 drag(4,at-Vector2(0,100),Vector2(0,-100));await process_frame
 check(bar.value>0,'Original finger keeps scrolling')
 touch(5,false,at);touch(4,true,at-Vector2(0,100),true);var before=bar.value
 drag(4,at-Vector2(0,200),Vector2(0,-100));await process_frame
 check(bar.value==before,'Cancelled touches never leave a scroll gesture stuck')
 touch(4,true,at);main.ui.screens.help.hide();main.ui.screens.help.show();await process_frame
 before=bar.value;drag(4,at-Vector2(0,100),Vector2(0,-100));await process_frame
 check(bar.value==before,'Closing a panel cancels its finger before reopening')
 touch(4,false,at);bar.value=0
 mouse_button(control,MOUSE_BUTTON_LEFT,true)
 var mouse=InputEventMouseMotion.new();mouse.position=at-Vector2(0,100);mouse.relative=Vector2(0,-100);mouse.button_mask=MOUSE_BUTTON_MASK_LEFT;root.push_input(mouse,true)
 mouse_button(control,MOUSE_BUTTON_LEFT,false);await process_frame
 check(bar.value>0,'Desktop left-button drag scrolls text too')
 bar.value=0;var pan=InputEventPanGesture.new();pan.position=at;pan.delta=Vector2(0,3);root.push_input(pan,true);await process_frame
 check(bar.value>0,'Trackpad pan remains native')
 # The same adapter also protects long story and module text.
 main.ui.screens.help.hide();main.start_run();await process_frame
 main.ui.widgets.story_body.text=Story.intro_page(2).text;main.ui.localize_visible();await process_frame;await process_frame
 var story=main.ui.widgets.story_body;story.get_v_scroll_bar().value=0;await swipe(story)
 check(story.get_v_scroll_bar().value>0,'Long story text accepts native finger scrolling')
 main.finish_story();main.set_phase('hangar');main.ui.select_hangar_tab('modules')
 var module=main.ui.widgets.mod_description;module.text=Story.intro_page(2).text;await process_frame;await process_frame
 module.get_v_scroll_bar().value=0;await swipe(module)
 check(module.get_v_scroll_bar().value>0,'Long hangar module text accepts native finger scrolling')
 check(not Input.emulate_mouse_from_touch,'Global mouse emulation stays disabled for multi-touch flight')
 main.queue_free();await process_frame;Loc.configure('tr');Catalog.ship_cache.clear();BossRoster.clear_cache()
 print('TOUCH SCROLL TESTS: %d passed, %d failed'%[passed,failed]);quit(1 if failed else 0)
