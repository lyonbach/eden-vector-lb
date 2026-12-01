extends SceneTree
var passed=0
var failed=0
var main
func check(v: bool,label: String):
 if v:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func _initialize():call_deferred("tests")
func tests():
 SaveStore.directory_override="res://tests/.tmp/worlds12"
 for key in ["profile","preferences","active","testbench"]:SaveStore.write(key,{})
 main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
 await process_frame;await process_frame
 main.audio.enabled=false;main.world.set_physics_process(false);main.world.set_process(false)
 var site_ids={};var kinds={};var geometries={}
 for g in 100:
  var state=RunState.create();state.galaxy=g;state.route=2
  for stage in [1,4,7]:
   state.stage=stage;var event=ExpeditionLog.offer(state)
   check(not event.is_empty(),"Optional route exists G%d/S%d"%[g+1,stage+1])
   check(not site_ids.has(event.seed),"Each campaign site has a distinct seeded map")
   site_ids[event.seed]=true
   if event.type in ["surface","cave"]:
    check(event.duration>=116 and event.min_duration>=92 and event.target==5,"Survey has a longer route and explicit five-sample goal")
    var p=ExpeditionBiomes.profile(event,g);kinds[p.kind]=true
    geometries[p.id]=true
   for locale in ExpeditionText.LOCALES:
    Loc.configure(locale);var body=MissionBriefing.body(state,event)
    var expected: String
    if event.type=="rescue":
     expected=ExpeditionText.t("brief_rescue")%[MissionBriefing.captain(state),int(event.min_duration)]
     check(body.contains("+2 ") and body.contains("G%03d"%(MissionBriefing.destination(state)/10+1)),"Rescue names the actual colony and its follow-up reward: "+locale)
    else:
     expected=ExpeditionText.t("brief_survey")%[event.target,int(event.min_duration),int(event.duration)]
     check(body.contains(ExpeditionText.t("brief_terrain_"+event.type)),"Survey explains its actual collision hazards: "+locale)
    check(body.begins_with(MissionBriefing.opening_line(event)) and body.contains(expected) and body.contains(ExpeditionText.t("brief_reward")),"Brief embeds real objectives and Xenite use in the narrative: "+locale)
    check(not body.contains("%d") and not body.contains("%s") and not body.contains(ExpeditionText.t(ExpeditionBiomes.reward(event,g))),"Brief resolves placeholders and withholds the undiscovered module: "+locale)
  for cave in [false,true]:
   for biome in 6:
    var p=ExpeditionBiomes.profile({"type":"cave" if cave else "surface","biome":biome,"seed":Campaign.encounter_seed(g,biome,7)},g)
    var valid=true;var smooth=true
    for rect in [Rect2(0,155,1600,600),Rect2(0,120,1900,540)]:
     for i in 300:
      var x=i*47.0
      if cave:
       var gap=ExpeditionBiomes.gap_at(p,rect,x);var next=ExpeditionBiomes.gap_at(p,rect,x+12)
       valid=valid and gap.x>=rect.position.y and gap.y<=rect.end.y and gap.y-gap.x>=rect.size.y*.46
       smooth=smooth and absf(next.x-gap.x)<22 and absf(next.y-gap.y)<22
      else:
       var floor=ExpeditionBiomes.floor_at(p,rect,x)
       valid=valid and floor-rect.position.y>=rect.size.y*.6 and floor<=rect.end.y
       smooth=smooth and absf(ExpeditionBiomes.floor_at(p,rect,x+12)-floor)<22
    check(valid,"No sealed cave or unreachable surface lane: G%d/%s/%d"%[g+1,"cave" if cave else "surface",biome])
    check(smooth,"Terrain cannot jump into a ship between physics steps: G%d/%s/%d"%[g+1,"cave" if cave else "surface",biome])
 check(kinds.size()==12 and geometries.size()==200,"The campaign actually uses all twelve biome families and 200 survey maps")
 for locale in ExpeditionText.LOCALES:
  Loc.configure(locale)
  var state=RunState.create();state.galaxy=2;state.route=2;state.stage=1
  state.exploration.passenger={"name":"Ada Voss"}
  var rescue=MissionBriefing.body(state,ExpeditionLog.offer(state))
  check(rescue.contains(ExpeditionText.t("brief_rescue_occupied")) and not rescue.contains("+2 "),"Brief does not promise an escort bonus when the slot is occupied: "+locale)
  var probe={"type":"probe","duration":36.0}
  check(MissionBriefing.body(state,probe).contains(ExpeditionText.t("brief_probe")),"Earth cargo briefing explains the cost of losing the probe: "+locale)
  ExpeditionLog.unlock(state,"broadside")
  check(MissionBriefing.body(state,probe).contains(ExpeditionText.t("broadside_help")),"The briefing explains an already known reward: "+locale)
 Loc.configure("tr")
 for g in [0,10,20,49,99]:
  for kind in ["surface","cave"]:
   main.run=RunState.create();main.run.galaxy=g;main.run.stage=1;main.run.route=2
   var e={"key":"sample:%d:%s"%[g,kind],"name":"TEST","type":kind,"seed":Campaign.encounter_seed(g,1,7),"biome":g%6,"duration":124.0,"min_duration":100.0,"target":5}
   main.world.begin(main.run);var baseline=main.world.snapshot();main.excursion_return=baseline
   check(ExpeditionLog.start(main.run,e),"Survey can start")
   main.world.begin(main.run);main.set_phase("flight");main.world.invulnerable=999
   main.world.spawn_timer=999;main.world.drone_timer=999;main.world.fire_timer=999
   main.world.mission.taken=5;main.run.route_time=25;ExpeditionFlight.tick(main.world,.01)
   check(main.run.route_time<e.duration,"Early sample collection cannot skip the route")
   main.world.mission.taken=0;main.world.mission.nodes.clear();main.world.mission.emitted=0;main.world.mission.next_node=3;main.run.route_time=0
   var elapsed=0.0
   for frame in 2800:
    if main.phase!="flight":break
    if not main.world.mission.get("nodes",[]).is_empty():main.world.player=main.world.mission.nodes[0].p
    main.world.tick(.05);elapsed+=.05
   check(main.phase=="story" and main.story_kind=="expedition_result" and elapsed>=99.9 and elapsed<125,"Long survey completes via actual sample flight: "+str(g)+kind)
   var gear=ExpeditionBiomes.reward(e,g)
   check(main.run.exploration.blueprints.get(gear,false) and main.run.exploration.xenite==1,"Successful site awards the correct permanent campaign module")
   main.finish_story()
   check(main.phase=="hangar" and main.run.galaxy==g and main.run.route==2,"Survey returns to the exact main route")
   main.run=RunState.restore(main.run.serialize())
   check(main.run.exploration.blueprints.get(gear,false),"New permanent gear survives save migration")
 # Loading a real 1.1 in-flight activity cannot move a wall into the player.
 main.run=RunState.create();main.run.exploration.activity={"type":"cave","key":"legacy","name":"Vesper","duration":48.0,"seed":17813};main.run.route_time=12;main.world.begin(main.run)
 var rect=ViewportLayout.flight_rect(main.world.get_viewport());var distance=500+12*150;var seed=float(17813%97)
 var center=rect.get_center().y+sin(distance*.0025+seed)*rect.size.y*.13+sin(distance*.006)*12
 var half=maxf(90,rect.size.y*(.30+sin(distance*.0013+seed)*.035));var ledge=pow(maxf(0,sin(distance*.009+seed)),10)*34
 check(ExpeditionFlight.corridor(main.world,500).is_equal_approx(Vector2(center-half+ledge,center+half-ledge*.7)),"An active 1.1 cave save keeps its exact original collision geometry")
 check(is_equal_approx(ExpeditionFlight.surface_floor(main.world,500),rect.end.y-12-sin(distance*.003)*22),"An active 1.1 surface save keeps its exact original collision geometry")
 # A missed survey returns without hidden rewards.
 main.run=RunState.create();main.run.route=2;main.run.stage=4;main.world.begin(main.run);main.set_phase("hangar");main.begin_expedition(false);main.finish_story()
 main.world.entities.clear();main.world.enemy_shots.clear();main.world.spawn_timer=999;main.world.drone_timer=999
 main.world.mission.taken=4;main.run.route_time=main.run.route_spec().duration
 main.world.mission.nodes=[{"p":main.world.player,"dead":false}]
 ExpeditionFlight.tick(main.world,.01)
 check(main.world.mission.failed and main.world.mission.taken==4,"A sample cannot be collected after the deadline while the last wave clears")
 main.world.tick(.01)
 check(main.phase=="story" and main.run.exploration.xenite==0 and main.story_payload.text==ExpeditionText.t("failure_help"),"Timeout is a clear failed return without discovery reward")
 main.finish_story();main.run=RunState.create();main.world.begin(main.run)
 ExpeditionLog.unlock(main.run,"prism");main.run.exploration.active_gear="prism";main.world.support_timer=0;main.world.shots.clear();ExpeditionFlight.gear_tick(main.world,.01)
 check(main.world.shots.size()==2 and main.world.shots[0].v.y*main.world.shots[1].v.y<0,"Prism wings fire two real angled support beams")
 ExpeditionLog.unlock(main.run,"repulsor");main.run.exploration.active_gear="repulsor";main.world.support_timer=0
 main.world.enemy_shots=[{"p":main.world.player+Vector2(50,0),"dead":false},{"p":main.world.player+Vector2(60,0),"dead":false}]
 ExpeditionFlight.gear_tick(main.world,.01)
 check(main.world.enemy_shots.filter(func(e):return e.dead).size()==1 and main.world.support_timer>5,"Repulsor removes exactly one nearby shot and cools down")
 ExpeditionFlight.gear_tick(main.world,.01)
 check(main.world.enemy_shots.filter(func(e):return e.dead).size()==1,"Repulsor cannot erase a whole volley instantly")
 var saved=RunState.restore(main.run.serialize());check(saved.exploration.gears.has("prism") and saved.exploration.gears.has("repulsor"),"Both new gear IDs survive restoration")
 main.run.exploration.activity={"type":"surface","key":"salvage","duration":124,"seed":17813}
 main.world.reset_field();main.world.minerals.clear()
 for i in 10:
  main.world.spawn_drone("manta");main.world.destroy(main.world.entities[-1])
 check(main.world.mission.get("salvage_kills",0)>0 and main.world.mission.get("salvage_kills",0)<10,"Optional enemy drops are intermittent through the normal destroy entry point")
 var chance=ExpeditionFlight.salvage_chance(main.world)
 main.world.mission.salvage_kills=6
 main.run.route_time=110
 check(is_equal_approx(ExpeditionFlight.salvage_chance(main.world),chance),"Late sortie enemies retain the same drop probability after six payouts")
 var flight=main.world.snapshot()
 var rolls=[]
 for i in 24:rolls.append(ExpeditionFlight.salvage_allowed(main.world))
 main.world.restore(main.run,flight)
 var replay=[]
 for i in 24:replay.append(ExpeditionFlight.salvage_allowed(main.world))
 check(rolls==replay and rolls.has(true) and rolls.has(false),"Loading preserves the loot sequence and old six-payout saves can still drop minerals")
 main.run.exploration.activity.clear()
 main.world.reset_field();var rng_state=main.world.rng.state;var durations={}
 for id in ExplosionDesign.STYLES:
  main.world.explosion(Vector2(600,400),80,true,id);durations[id]=main.world.explosions[-1].duration
 check(main.world.rng.state==rng_state,"Visual explosion variation cannot alter gameplay loot RNG")
 check(durations.rock<durations.capital and durations.boss>durations.fighter and durations.ice!=durations.metal,"Explosion timing separates material and reactor scale")
 for i in 50:main.world.explosion(Vector2(600,400),150,true,"boss")
 check(main.world.explosions.size()<=14 and main.world.particles.size()<=450,"Explosion stress keeps fixed mobile effect budgets")
 main.world.tick_effects(3)
 check(main.world.explosions.is_empty() and main.world.particles.is_empty(),"All effect variants expire without accumulating")
 var bench=load("res://tests/fixtures/legacy_testbench.gd").new();bench.main=main;root.add_child(bench)
 bench.open_panel();bench.galaxy.value=77;bench.stage.value=6;bench.site_type.select(1);bench.site_biome.select(4);bench.execute("site_launch")
 check(main.phase=="story" and main.run.galaxy==76 and main.run.stage==5 and main.run.exploration.activity.type=="cave" and main.run.exploration.activity.biome==4,"Test atlas launches any chosen galaxy/stage/biome through a real briefing")
 main.finish_story();bench.open_panel()
 check(bench.site_type.selected==1 and bench.site_biome.selected==4,"Reopening the test panel preserves mission choices")
 bench.gear_choice.select(5);bench.gear_level.value=9;bench.execute("site_gear")
 check(main.run.exploration.active_gear=="repulsor" and ExpeditionLog.gear_tier(main.run)==9,"Temporary console equips the exact chosen permanent feature tier")
 bench.open_panel();bench.execute("flight")
 check(not ExpeditionLog.active(main.run) and main.excursion_return.is_empty(),"Jumping back to normal stages clears temporary expedition state")
 bench.queue_free();main.queue_free();await process_frame
 print("WORLDS 12 TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
