extends SceneTree
var passed=0
var failed=0
var main
func check(value:bool,label:String):
 if value:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func _initialize():call_deferred("tests")
func tests():
 SaveStore.directory_override="res://tests/.tmp/revision14"
 for key in ["active","profile","preferences"]:SaveStore.write(key,{})
 main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
 main.set_process(false);main.world.set_physics_process(false);main.world.set_process(false);main.audio.enabled=false
 main.run=RunState.create();main.run.stage=1;main.run.route=2;main.world.begin(main.run);main.set_phase("hangar")
 var before=main.run.serialize()
 main._on_action("depart","")
 check(main.phase=="hangar" and main.ui.screens.discovery.visible,"Departure exposes the missed surface signal before leaving")
 check(main.run.serialize()==before,"Displaying a discovery neither spends nor grants resources")
 var panel=load("res://tools/flow_test_panel.gd").new();panel.main=main;root.add_child(panel);await process_frame
 var cargo=main.run.cargo.duplicate();panel.step()
 check(main.phase=="hangar" and main.run.cargo==cargo,"F6 cannot skip the discovery choice behind the modal")
 main._on_action("discovery_decline","")
 check(not ExpeditionLog.needs_choice(main.run) and not ExpeditionLog.offer(main.run).is_empty(),"Declining removes repeated prompts but retains the optional hangar offer")
 main.run=RunState.restore(main.run.serialize())
 check(not ExpeditionLog.needs_choice(main.run),"The player's discovery decision survives a save migration")
 main._on_action("depart","")
 check(main.phase=="flight","Declined route can depart normally")
 main.set_phase("hangar");main._on_action("discovery_accept","")
 check(main.phase=="story" and ExpeditionLog.active(main.run),"The discovery button launches the actual mission briefing")
 main.finish_story()
 check(main.phase=="flight" and main.run.exploration.activity.type=="surface","Briefing continues into the real surface flight")
 main.finish_expedition(false);main.finish_story()
 check(main.phase=="hangar" and main.run.route==2 and not ExpeditionLog.needs_choice(main.run),"A failed optional trip returns once to the same hangar")
 var legacy=ExpeditionLog.restore({"xenite":4,"blueprints":{"prism":true}})
 check(legacy.decisions.is_empty() and legacy.xenite==4,"Old discovery saves migrate without losing earned resources")
 var s=RunState.create()
 var saved_cargo=s.cargo.duplicate();var last_power=0;var last_speed=0;var last_reactor=0;var last_refit=0
 for progress in 1000:
  s.galaxy=progress/10;s.stage=progress%10;s.cleared_stages=progress
  var power=Armory.unlocked_tier(progress);var speed=Armory.unlocked_tier(progress,true)
  check(power>=last_power and speed>=last_speed and s.reactor_limit()>=last_reactor and s.refit_limit()>=last_refit,"Research never moves backwards at stage "+str(progress))
  last_power=power;last_speed=speed;last_reactor=s.reactor_limit();last_refit=s.refit_limit()
  var weights=Economy.ore_weights(s);var total=0.0
  for key in weights:total+=weights[key]
  check(is_equal_approx(total,1) and weights.iridium>=.0599 and weights.cobalt==.03,"Ore probabilities stay normalized and rare material remains available")
 check(last_power==120 and last_speed==100 and last_refit==102,"Final weapon research remains available through the final galaxy")
 check(s.cargo==saved_cargo,"Progression never confiscates the player's accumulated cargo")
 for speed in [false,true]:
  for tier in range(30,99):
   var stage=Armory.required_progress(tier,speed)%10
   check(stage==5 if speed else stage in [2,7],"Late research opens throughout the galaxy rather than all at its entrance")
 var random=RandomNumberGenerator.new();random.seed=17813
 s.galaxy=20;s.stage=5;main.run=s;main.world.begin(s);main.world.minerals.clear()
 var counts=Catalog.inventory()
 for i in 10000:counts[Economy.ore_type(s,random)]+=1
 check(counts.iridium>480 and counts.iridium<720 and counts.cobalt>220 and counts.cobalt<380,"Actual mineral sampler matches the late 6% Iridium / 3% Cobalt distribution")
 main.world.rng.seed=17813
 for i in 1000:Economy.enemy_loot(main.world,{"p":Vector2(600,400),"kind":"manta"})
 # The normal field caps loose pickups; count the recipe directly as well as exercising loot.
 check(Economy.enemy_recipe(s,"manta").ferrite==1 and Economy.enemy_recipe(s,"manta").iridium_chance==.18,"Swarms no longer guarantee rare Iridium per small enemy")
 check(Economy.enemy_recipe(s,"carrier").iridium_chance==1,"Capital ships still reliably reward rare salvage")
 for g in [0,29,30,34,35,60,64,65,90,94,99]:
  s.galaxy=g;s.stage=8;s.route=0;s.cleared_stages=g*10+8;main.world.begin(s);main.world.entities.clear();main.world.spawn_enemy_wave()
  var solar=main.world.entities.all(func(e):return e.get("technology","")=="solar")
  check(solar==CosmicRegions.dyson(g),"Advanced faction only appears in the announced Dyson regions")
  if CosmicRegions.dyson(g):
   main.world.enemy_shots.clear();main.world.entities[0].p=Vector2(1000,400);main.world.enemy_attack(main.world.entities[0])
   check(main.world.enemy_shots.size()==2 and main.world.enemy_shots[0].v!=main.world.enemy_shots[1].v,"Solar patrol uses its own paired attack lanes")
   main.world.entities.clear();main.world.spawn_boss();var boss=main.world.entities[0];boss.volley=0
   main.world.hazards.clear();BossArsenal.fire(main.world,boss)
   check(main.world.hazards.any(func(h):return h.get("kind","")=="pulsar" and h.warning>0),"Dyson boss telegraphs a collector beam before it damages the player")
 s.galaxy=0;s.in_belt=true;check(MusicCatalog.flight(s)=="hyperspace","Hyperspace accompanies the galaxy crossing")
 s.in_belt=false;s.exploration.activity={"type":"surface"};check(MusicCatalog.flight(s)=="digital_dojo","Digital Dojo accompanies surface exploration")
 s.exploration.activity.clear();s.galaxy=30;s.stage=0;check(MusicCatalog.flight(s)=="sector_7_glitch" and MusicCatalog.flight(s,true)=="sector_7_glitch","Sector 7 Glitch belongs to the advanced Dyson encounters")
 for id in MusicCatalog.IDS:check(ResourceLoader.exists(MusicCatalog.path(id)),"Prepared music is importable: "+id)
 for locale in ["tr","en","it","de","es","ru"]:
  Loc.configure(locale);main.ui.rebuild();main.run=RunState.create();main.run.stage=4;main.run.route=2;main.set_phase("hangar");main.ui.show_discovery(main.run)
  var modal=main.ui.screens.discovery
  check(modal.visible and not main.ui.widgets.discovery_title.text.is_empty(),"Discovery choice is localized and reachable: "+locale)
  check(modal.get_child(0).get_rect().end.y<=main.ui.area().y,"Discovery choices fit the safe UI height: "+locale)
 Loc.configure("tr");panel.queue_free();main.queue_free();await process_frame
 print("REVISION 14 TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
