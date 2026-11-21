extends SceneTree
var passed:=0
var failed:=0
func _initialize():call_deferred("tests")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error(label)
func tests():
 SaveStore.directory_override="res://tests/.tmp/postgame185-%d"%Time.get_ticks_usec()
 SaveStore.write("preferences",{"difficulty":"extreme","difficulty_version":2})
 var first=PlayerProfiles.create("Migration probe")
 check(Difficulty.preference(SaveStore.read("preferences",first.id))=="extreme","First profile migration retains a modern postgame preference version")
 SaveStore.write("preferences",{})
 var profile=CampaignProfile.normalize({})
 check(Difficulty.ORDER.size()==8 and Difficulty.POSTGAME.size()==4,"Four base and four post-campaign tiers")
 for mode in Difficulty.ORDER:check(Difficulty.available(mode,profile)==(mode not in Difficulty.POSTGAME),"Fresh pilot availability "+mode)
 var practice=RunState.create();practice.practice=true;practice.galaxy=99;practice.stage=9;practice.cleared_stages=1000;practice.stage_resolved=true;practice.campaign_complete=true
 CampaignProfile.claim(profile,practice);PilotLog.observe(profile,practice,true)
 check(not Difficulty.completed(profile),"Practice wins, hull unlocks and 1000 stages cannot grant postgame access")
 var other=CampaignProfile.normalize({});var real=RunState.create();real.galaxy=99;real.stage=9;real.cleared_stages=1000;real.stage_resolved=true;real.campaign_complete=true
 PilotLog.observe(profile,real,true)
 for mode in Difficulty.POSTGAME:check(Difficulty.available(mode,profile) and not Difficulty.available(mode,other),"One real completion unlocks optional tiers only for its pilot "+mode)
 var legacy=CampaignProfile.normalize({"schema":3,"total_score":4321,"best_score":1980,"difficulty_records":{"extreme":{"best":1980,"stages":1000,"completed":true,"bank":{"ferrite":17}}},"achievements":{"win_extreme":{"difficulty":"extreme","galaxy":100}}})
 check(legacy.total_score==4321 and legacy.difficulty_records.hardest.best==1980 and legacy.difficulty_records.hardest.bank.ferrite==17 and not legacy.difficulty_records.has("extreme"),"Old Extreme records retain their exact score, minerals and completion as Hardest")
 check(legacy.achievements.has("win_hardest") and not legacy.achievements.has("win_extreme") and legacy.achievements.win_hardest.difficulty=="hardest","Old Extreme badge migrates without granting the new Extreme badge")
 check(CampaignProfile.normalize(legacy)==legacy and Difficulty.completed(legacy),"Profile migration is idempotent and respects historical real completion")
 var modern=CampaignProfile.normalize({"schema":4,"difficulty_records":{"extreme":{"best":2222,"completed":true}}})
 check(modern.difficulty_records.has("extreme") and not modern.difficulty_records.has("hardest"),"A new Extreme completion is never reinterpreted as the legacy tier")
 check(Difficulty.preference({"difficulty":"extreme"})=="hardest" and Difficulty.preference({"difficulty":"extreme","difficulty_version":2})=="extreme","Preferences disambiguate old and new Extreme")
 var old=RunState.create("relic_099",{},"hardest").serialize();old.schema=8;old.difficulty_id="extreme";old.level=65;old.speed_level=50;old.cargo.ferrite=321
 var restored=RunState.restore(old)
 check(restored.difficulty_id=="hardest" and restored.level==65 and restored.cargo.ferrite==321 and Difficulty.rules(restored.difficulty_id).damage==1.68,"Historical voyage keeps its difficulty and equipment")
 for mode in Difficulty.ORDER:
  var r=RunState.create("relic_099",{},mode);var copy=RunState.restore(r.serialize())
  check(copy.difficulty_id==mode and copy.fleet_risk==(Difficulty.ORDER.find(mode)>=2),"New mode saves retain their identity and fleet rule "+mode)
  for level in [1,10,30,59,60,120]:
   r.level=level;check(SignatureArsenal.homing_efficiency(r)>=.70 and SignatureArsenal.homing_efficiency(r)<=1,"Guided output bounded across progression "+mode)
  check(SignatureArsenal.homing_efficiency(r)==1,"Late guided core has no damage penalty "+mode)
 var world=FlightWorld.new();root.add_child(world);world.set_process(false);world.set_physics_process(false)
 for galaxy in [0,9,49,99]:
  var previous={}
  for mode in Difficulty.ORDER:
   var r=RunState.create("relic_099",{},mode);r.galaxy=galaxy;r.stage=9
   world.begin(r);world.entities.clear();world.spawn_asteroid(900,{"r":45,"split":true});var rock=world.entities.back().hp
   world.entities.clear();world.spawn_boss();var boss=world.get_boss().hp
   world.entities.clear();world.spawn_enemy_wave();var ships=world.entities.size()
   check(ships==EncounterRates.wave_size(r),"Live wave count matches the economic model "+mode+str(galaxy))
   var current={"rock":rock,"boss":boss,"asteroid_interval":EncounterRates.asteroids(r),"drone_interval":EncounterRates.drones(r)}
   if not previous.is_empty():
    check(current.rock>previous.rock and current.boss>previous.boss and current.asteroid_interval<=previous.asteroid_interval and current.drone_interval<=previous.drone_interval,"Actual pressure increases monotonically "+mode+str(galaxy))
   previous=current
   check(world.entities.size()<=32 and world.shots.size()<=200 and world.enemy_shots.size()<=160,"Existing entity budgets remain bounded")
 world.queue_free();await process_frame
 var receipt_state=RunState.create();receipt_state.story_state.aid={"0":true};Loc.configure("tr");var canonical=CampaignStory.aid_report(receipt_state,0)
 for locale in Loc.LANGUAGES:
  Loc.configure(locale)
  check(CampaignStory.aid_report(receipt_state,0)==canonical,"Stored chapter receipt remains canonical after locale changes "+locale)
  check(Loc.t(canonical).contains(Loc.t("Kurtarılan kapsül: %d · Korunan konvoy: %d · Etkin röle: %d.")%[0,0,0]),"Dynamic chapter counters translate together "+locale)
 Loc.configure("tr")
 var main=load("res://scenes/main.tscn").instantiate();main.profiles_enabled=false;main.cinematic_enabled=false;main.animate_transitions=false;root.add_child(main)
 main.world.set_process(false);main.world.set_physics_process(false);main._on_action("start","")
 main._on_action("difficulty_page","1");main._on_action("difficulty","impossible")
 check(main.selected_difficulty=="standard" and main.run==null and main.ui.widgets.difficulty_info.text==Loc.t(Difficulty.LOCK_HELP),"A locked mode explains its requirement and cannot be selected")
 main.selected_difficulty="extreme";main.start_run();check(main.run==null and SaveStore.read("active").is_empty(),"Direct start cannot bypass the completion gate or replace a save")
 main.profile=profile;main.set_phase("menu");main._on_action("start","");main._on_action("difficulty","impossible");main._on_action("start_selected","")
 check(main.run!=null and main.run.difficulty_id=="impossible" and main.run.total_progress()==0 and main.run.cargo.ferrite==12,"Unlocked new voyage starts fresh, without a hidden research or mineral bank")
 main.finish_story();main.set_phase("menu")
 for size in [Vector2i(1280,590),Vector2i(844,390)]:
  root.size=size;await process_frame
  for locale in Loc.LANGUAGES:
   Loc.configure(locale);main.ui.rebuild();main.ui.update_difficulty_profile(profile);main.ui.show_new_game("hardest",profile.ships,"kestrel");await process_frame
   for mode in Difficulty.ORDER:
    main.ui.update_difficulty(mode);main.ui.localize_visible()
    var button:Button=main.ui.widgets["difficulty_"+mode]
    check(button.visible and button.disabled and button.text==Loc.t(Difficulty.rules(mode).title),"Selected mode is visible and translated "+locale+mode)
    check(main.ui.widgets.difficulty_info.text==Loc.t(Difficulty.rules(mode).description) and main.ui.widgets.difficulty_info.get_theme_font_size("font_size")>=14,"Readable translated fleet/difficulty explanation "+locale+mode)
    var visible=0
    for id in Difficulty.ORDER:
     if main.ui.widgets["difficulty_"+id].visible:visible+=1
    check(visible==4 and button.get_rect().end.x<main.ui.widgets.difficulty_next.position.x,"Four touch-sized choices fit between navigation controls")
 main.profile=other;main.postgame_preview=true;main.ui.update_difficulty_profile(other,true);main.set_phase("menu");main._on_action("start","");main._on_action("difficulty","hell");main.start_run()
 check(main.run.difficulty_id=="hell" and main.run.practice,"Explicit F6 preview is playable but starts as practice")
 PilotLog.observe(other,main.run,true);check(not Difficulty.completed(other),"Preview cannot turn into a legitimate completion")
 main.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();await process_frame
 print("POSTGAME185: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
