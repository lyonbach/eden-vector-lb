extends SceneTree
const Model=preload("res://tools/flow_economy.gd")
var passed=0
var failed=0
var main
var panel
func check(v:bool,label:String):
 if v:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func _initialize():call_deferred("tests")
func setup(g:int=0,s:int=0,r:int=0):
 main.run=RunState.create();main.run.galaxy=g;main.run.stage=s;main.run.route=r;main.run.cleared_stages=g*10+s;main.excursion_return.clear();main.world.begin(main.run);main.set_phase("flight");main.world.set_physics_process(false)
func tests():
 SaveStore.directory_override="res://tests/.tmp/flow13"
 for key in ["profile","preferences","active","manual","checkpoint"]:SaveStore.write(key,{})
 main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
 main.audio.enabled=false;main.world.set_physics_process(false);main.world.set_process(false)
 panel=load("res://tools/flow_test_panel.gd").new();panel.main=main;root.add_child(panel);await process_frame
 check(Model.count_events(10,1,3)==3 and Model.count_events(1,1,3)==0,"Spawn count excludes events exactly at the route deadline")
 var mean=panel.model.mean_drop;var sum=0.0
 for key in mean:sum+=mean[key]
 check(panel.model.samples==4096 and sum>1.8 and sum<2.3,"Fast estimator samples actual parent/fragment loot")
 setup();var before=main.run.cargo.duplicate();var hull=main.run.hull;var expected=panel.model.estimate(main.world)
 var resupply=Economy.maintenance_resupply(main.run)
 var f6=InputEventKey.new();f6.physical_keycode=KEY_F6;f6.pressed=true;root.push_input(f6,true)
 check(main.phase=="hangar" and main.run.route==1,"One native F6 press reaches the actual first hangar")
 for key in before:check(main.run.cargo[key]==before[key]+floori(expected.ore[key])+resupply.get(key,0),"Skip grants the sampled flight average plus ordinary maintenance resupply: "+key)
 check(main.run.hull<hull and main.run.level==1 and main.run.credits==3 and main.run.discoveries.is_empty(),"Skip keeps real build and credits; modeled wear replaces free invulnerability")
 var after=main.run.cargo.duplicate();check(Model.award(main.run,expected).is_empty() and main.run.cargo==after,"Repeated callback cannot credit the same flight twice")
 main.save_game(true);check(main.load_game(),"Fast test campaign restores")
 check(Model.award(main.run,expected).is_empty(),"Claim and fractional ledger survive save/load")
 var balance=main.run.cargo.duplicate();check(main.run.repair() and main.run.cargo.ferrite<balance.ferrite,"Modeled hull loss still requires paid normal repair")
 setup();main.world.entities.clear();main.world.minerals.clear();var full=panel.model.estimate(main.world)
 main.run.route_time=main.run.route_spec().duration*.5;main.run.collect("ferrite",13);var partial=panel.model.estimate(main.world)
 check(partial.ore.ferrite<full.ore.ferrite*.65 and partial.ore.ferrite>0,"A half-played flight only models the unplayed half")
 var preserved=main.run.cargo.ferrite;panel.step();check(main.run.cargo.ferrite>=preserved,"Manual earnings remain when mixing actual play with skipping")
 main.ui.show_exploration(main.run,0);balance=main.run.cargo.duplicate();panel.step();check(main.run.cargo==balance,"Visible modal blocks accidental skip shortcuts")
 main.ui.screens.exploration.hide();panel.toggle();balance=main.run.cargo.duplicate();panel.step();check(main.run.cargo==balance,"Open help panel cannot skip behind itself");panel.toggle()
 setup();main.pause_game();panel.toggle();panel.toggle();check(main.phase=="paused","Closing test help preserves a pre-existing manual pause")
 setup();main.run.hull=.1;panel.step();check(main.phase=="defeat" and main.run.hull==0 and main.run.credits==3,"Modelled damage can lose a hull and never buys a replacement automatically")
 var attempt=Model.key(main.run);main.run.deaths+=1;check(Model.key(main.run)!=attempt,"A new paid replacement attempt gets its own ledger key")
 setup(0,9,3);main.run.level=11;main.run.speed_level=7;main.run.reactor_level=2;panel.step()
 check(main.phase=="boss_exit" and main.run.stage_resolved,"Boss skip uses actual victory/reward controller")
 panel.step();check(main.phase=="galaxy_clear","Boss exit reaches real galaxy selection")
 balance=main.run.serialize();panel.step();check(main.phase=="galaxy_clear" and main.run.serialize()==balance,"Fast mode never chooses a galaxy reward hull for the player")
 main.next_galaxy("current");main.finish_story();check(main.run.in_belt,"Galaxy continuation enters the real belt")
 before=main.run.cargo.duplicate();panel.step();check(main.phase=="story" and main.run.galaxy==1 and not main.run.in_belt and main.run.cargo==before,"Belt skips preserve story/progression without inventing mineral income")
 setup(99,9,3);balance=main.run.cargo.duplicate();panel.step();check(main.phase=="paused" and main.run.cargo==balance and main.run.story_state.get("flow_test",{}).is_empty(),"An unviable late-game build cannot purchase a free modeled boss win")
 main.run.level=120;main.run.speed_level=100;main.run.reactor_level=main.run.reactor_limit();panel.step();panel.step()
 check(main.phase=="story" and main.story_kind=="ending" and main.run.campaign_complete,"Final boss completion still enters the complete ending")
 for i in 3:panel.step()
 check(main.phase=="victory" and main.run.galaxy==99,"Fast progression never creates a 101st galaxy")
 setup(0,9,3);main.world.spawn_boss();main.world.destroy(main.world.get_boss(),false)
 var next_id=main.world.next_id;var credits=main.run.credits;panel.step()
 check(main.phase=="boss_exit" and main.world.next_id==next_id,"F6 during an existing breakup resolves it without spawning another boss")
 check(main.run.credits==credits+1,"Skipping a breakup awards exactly one galaxy credit")
 setup(4,3,2);main.set_phase("hangar");check(main.begin_expedition(false),"Extra discovery route can launch from its actual hangar")
 main.finish_story();var event=main.run.exploration.activity.duplicate();var success=Model.outcome(main.run,"excursion");panel.step()
 check(main.phase=="story" and main.story_kind=="expedition_result" and main.run.exploration.completed.get(event.key)==("complete" if success else "failed"),"Optional task skip uses its deterministic modeled outcome and normal result scene")
 main.finish_story();check(not main.begin_expedition(false),"Skipping an optional task cannot make its reward repeatable")
 var counts={"surface":0,"cave":0,"rescue":0};var sites={}
 for g in 100:
  var state=RunState.create();state.galaxy=g;state.route=2
  for stage in 10:
   state.stage=stage;var offer=ExpeditionLog.offer(state)
   if not offer.is_empty():
    counts[offer.type]+=1;sites[offer.key]=true
  for stage in 10:
   state.stage=stage
   var hp=Campaign.boss_health(g,stage)
   var old=1400.0*(1+(g*10+stage)*.045)*Campaign.research_pressure(g*10+stage)
   var previous_hp=old*(1.0+clampf((g*10+stage-20.0)/979.0,0,1)*.06)*(1.10 if g==99 and stage==9 else 1.0)
   check(hp>=previous_hp and hp<=previous_hp*1.101,"Boss resilience is raised by at most ten percent over 1.7")
   if g*10+stage<20:check(is_equal_approx(hp,old),"Early learning fights retain their health")
   for r in 4:
    state.route=r;main.world.begin(state);var estimate=panel.model.estimate(main.world)
    check(estimate.ore.values().all(func(n):return n>=0 and is_finite(n)) and is_finite(estimate.wear),"All 4,000 flight estimates are finite and nonnegative")
  for i in 21:
   var course=SceneryCourse.sample(g,int(i/2.2),i%4,.5)
   check((course.image==0)==(course.landmark=="wreck") and (course.landmark=="dyson")==CosmicRegions.dyson(g),"Baked wreck and Dyson compositions never receive an unrelated planet")
 check(counts=={"surface":120,"cave":120,"rescue":100} and sites.size()==340,"Whole campaign contains 240 survey and 100 rescue opportunities, including 40 extra sites")
 setup();var sample={"key":"fraction1","ore":{"ferrite":.6,"crystal":.6,"iridium":.6,"cobalt":.6}}
 before=main.run.cargo.duplicate();Model.award(main.run,sample);main.run=RunState.restore(main.run.serialize());sample.key="fraction2";Model.award(main.run,sample)
 check(main.run.cargo.ferrite==before.ferrite+1 and main.run.story_state.flow_test.fractions.ferrite<1,"Fractional averages do not vanish or duplicate across saves")
 setup(0,1,2)
 main.run.exploration.activity={"type":"surface","duration":124.0,"challenge":1,"challenge_progress":1,"seed":17813,"biome":0}
 main.world.begin(main.run)
 var fresh=panel.model.estimate(main.world)
 main.world.mission.salvage_kills=6
 var continued=panel.model.estimate(main.world)
 check(fresh.ore==continued.ore and continued.ore.ferrite>0,"F6 uses the same ongoing salvage probability after six earlier payouts")
 panel.queue_free();main.queue_free();await process_frame
 print("FLOW 13 TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
