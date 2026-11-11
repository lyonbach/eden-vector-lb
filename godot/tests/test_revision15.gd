extends SceneTree
var passed=0
var failed=0
func check(value:bool,label:String):
 if value:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func _initialize():call_deferred("tests")
func tests():
 SaveStore.directory_override="res://tests/.tmp/revision15"
 for slot in ["profile","preferences","active","manual","checkpoint"]:SaveStore.write(slot,{})
 var names={}
 for id in Catalog.SHIPS.keys()+range(1,101).map(func(i):return "relic_%03d"%i):
  var name=Catalog.ship_spec(str(id)).title;names[name]=true
  check(name.to_ascii_buffer().get_string_from_ascii()==name,"Every ship name is international ASCII")
  for locale in Loc.LANGUAGES:
   Loc.configure(locale);check(Loc.t(name)==name and Loc.t("DEVAM · "+name).ends_with(name),"Proper ship names survive standalone and composed localization")
 check(names.size()==103,"All starter and reward ships have distinct names")
 var heard={};var s=RunState.create()
 for g in 3:
  for stage in 10:
   s.galaxy=g;s.stage=stage;heard[MusicCatalog.flight(s)]=true
 check(["digital_dojo","sector_7_glitch","hyperspace"].all(func(id):return heard.has(id)),"All three new original recordings are heard in the first three galaxies without side missions")
 check(CosmicRegions.dyson(30) and not CosmicRegions.dyson(29),"The first Dyson region starts at displayed galaxy 31")
 var w=FlightWorld.new();root.add_child(w);w.set_physics_process(false);w.set_process(false)
 for mode in Difficulty.ORDER:
  for ship in Catalog.SHIPS:
   s=RunState.create(ship,{},mode);s.in_belt=true;s.stage=9
   for rect in [Rect2(95,145,1330,620),Rect2(185,205,1420,475),Rect2(95,145,800,210),Rect2(95,145,800,1600)]:
    var prior={}
    for g in 99:
     s.galaxy=g;var p=BeltCourse.profile(s,rect)
     check(p.gap>=60 and p.gap<rect.size.y and p.shift<=s.maneuver_speed()*p.interval*.301 and p.shift<=p.gap*.321,"Belt retains a reachable, ship-sized escape lane")
     if not prior.is_empty():check(p.speed_max>prior.speed_max and p.speed_min>prior.speed_min and p.interval<prior.interval and p.gap<=prior.gap,"Every successive belt increases speed/density without reopening its gap")
     prior=p
 # Exercise production waves, including the actual ship collision radius.
 for g in [0,15,49,74,98]:
  s=RunState.create();s.galaxy=g;s.stage=9;s.in_belt=true;w.begin(s);w.entities.clear()
  var rect=ViewportLayout.flight_rect(root);var p=BeltCourse.profile(s,rect)
  for wave in 12:
   w.entities.clear();w.spawn_belt_wall();var center=lerpf(rect.position.y,rect.end.y,w.belt_gap)
   check(w.entities.size()>=7 and w.entities.size()<=9,"Belt wave respects mobile entity budgets")
   for rock in w.entities:check(absf(rock.p.y-center)-rock.r*.84-17>=p.gap*.5 and rock.v.y==0,"Generated rocks never seal the advertised corridor")
 s=RunState.create();s.in_belt=true;s.shield=0;s.hull=1;w.begin(s);w.entities.clear();w.spawn_belt_wall();w.entities[0].p=w.player;w.entities[0].v=Vector2.ZERO;w.invulnerable=0;w.tick(.001)
 check(s.hull==0 and not w.active,"Belt collisions can genuinely destroy the ship")
 var layouts=0
 for g in range(0,100,5):
  for kind in ["surface","cave"]:
   for biome in 6:
    var event={"key":"test","type":kind,"seed":Campaign.encounter_seed(g,biome,7),"biome":biome,"min_duration":100.0,"duration":124.0,"target":5,"challenge":1,"challenge_progress":g*10}
    var p=ExpeditionBiomes.profile(event,g)
    for rect in [Rect2(95,145,1330,620),Rect2(185,205,1420,475),Rect2(95,145,800,210)]:
     var valid=true;var smooth=true
     for i in 120:
      var distance=i*137.0;var step=p.speed/60
      if kind=="cave":
       var gap=ExpeditionBiomes.gap_at(p,rect,distance);var next=ExpeditionBiomes.gap_at(p,rect,distance+step)
       valid=valid and gap.x>=rect.position.y and gap.y<=rect.end.y and gap.y-gap.x>=90
       smooth=smooth and absf(next.x-gap.x)<8 and absf(next.y-gap.y)<8
      else:
       var floor=ExpeditionBiomes.floor_at(p,rect,distance)
       valid=valid and floor>=rect.position.y+rect.size.y*.56 and floor<=rect.end.y
       smooth=smooth and absf(ExpeditionBiomes.floor_at(p,rect,distance+step)-floor)<8
     check(valid,"Harder terrain never seals the flight lane")
     check(smooth,"Terrain remains continuous at real physics steps")
    layouts+=1
 check(layouts==240,"All biome families are swept across early and late campaign regions")
 # Completion changes the route state, never the scrolling clock.
 for kind in ["surface","cave","rescue","probe"]:
  s=RunState.create();s.stage=1;s.route=2;s.exploration.activity={"key":"end","type":kind,"seed":17813,"biome":0,"min_duration":100.0,"duration":124.0,"target":5,"challenge":1,"challenge_progress":1}
  w.begin(s);w.spawn_timer=999;w.drone_timer=999;w.fire_timer=999;w.invulnerable=1000
  w.mission.taken=5;w.mission.progress=5;w.mission.done=true;s.route_time=99.99
  if kind=="probe":w.mission.failed=true
  # An outstanding threat keeps the route alive to expose any geometry jump.
  w.spawn_drone("manta");w.entities[-1].p=Vector2(1000,350);w.entities[-1].cooldown=999
  var before=ExpeditionFlight.corridor(w,w.player.x) if kind=="cave" else Vector2.ZERO
  w.tick(.02)
  check(absf(s.route_time-100.01)<.001,"Mission completion does not fast-forward the world clock: "+kind)
  if kind!="probe":check(w.clearing_field() and w.active,"Completed objective stops spawning but waits for real threats to leave")
  if kind=="cave":check((ExpeditionFlight.corridor(w,w.player.x)-before).length()<8,"The final cave frame cannot jump to another stretch of terrain")
 s=RunState.create();s.stage=1;s.route=2
 var event=ExpeditionLog.offer(s);s.exploration.activity=event
 check(event.challenge==1 and ExpeditionChallenge.profile(s).health>1 and ExpeditionChallenge.spawn_interval(s)<9,"New discoveries opt into tougher combat")
 var legacy=event.duplicate();legacy.erase("challenge");legacy.erase("challenge_progress");s.exploration.activity=legacy
 check(not ExpeditionChallenge.profile(s).active and ExpeditionChallenge.profile(s).health==1,"An already-active old save retains its original difficulty")
 # Real objective collection and cleanup across all newly tightened biomes.
 for g in [0,99]:
  for kind in ["surface","cave"]:
   for biome in 6:
    s=RunState.create();s.galaxy=g;s.stage=4;s.route=2;s.exploration.activity={"key":"flight","type":kind,"seed":Campaign.encounter_seed(g,biome,7),"biome":biome,"min_duration":100.0,"duration":124.0,"target":5,"challenge":1,"challenge_progress":g*10+4}
    w.begin(s);w.invulnerable=1000
    for frame in 3000:
     if not w.active:break
     if not w.mission.nodes.is_empty():w.player=w.mission.nodes[0].p
     w.tick(.05);w.tick_effects(.05)
    check(not w.active and w.mission.done and not w.mission.failed,"Every new early/late biome can complete through actual sample/cleanup logic")
 w.queue_free();await process_frame
 Loc.configure("tr")
 var main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
 main.audio.enabled=false;main.set_process(false);main.world.set_physics_process(false)
 main.profile.ships=Catalog.SHIPS.keys()+["relic_001","relic_002","relic_003","relic_004","relic_005"]
 main.set_phase("menu");main._on_action("start","")
 check(main.ui.new_game_ids.size()==8 and main.ui.ship_cards.size()==3,"New Game contains the whole unlocked hangar in compact pages")
 main._on_action("new_ship_page","1")
 check(main.selected_ship=="relic_001" and main.ui.ship_cards.has("relic_001"),"An unlocked reward ship can be selected directly without opening Fleet")
 main._on_action("new_ship_page","1")
 check(main.ui.ship_cards.size()==2 and main.ui.widgets.new_ship_next.disabled,"The final page shows only real owned ships")
 main._on_action("start_selected","")
 check(main.run.ship_id=="relic_004" and main.run.weapon_id=="hybrid","The directly selected reward hull starts with its own signature weapon")
 if ViewportLayout.phone_mode():
  for locale in Loc.LANGUAGES:
   Loc.configure(locale);main.ui.rebuild();main.set_phase("hangar");main.ui.localize_visible()
   var detail=main.ui.widgets.card_detail_0
   check(detail is RichTextLabel and detail.scroll_active,"Long upgrade descriptions have their own readable scrolling area")
   for b in main.ui.save_buttons:check(not b.text.contains("F5"),"Phone save buttons never contain a desktop shortcut")
   main.ui.screens.help.show();main.ui.localize_visible()
   for body in main.ui.screens.help.find_children("*","RichTextLabel",true,false):check(not body.text.contains("WASD") and not body.text.contains("W A S D"),"Touch guide contains touch controls only")
 main.queue_free();await process_frame
 print("REVISION 15 TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
