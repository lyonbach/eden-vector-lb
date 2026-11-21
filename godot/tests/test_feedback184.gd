extends SceneTree
var passed:=0
var failed:=0
func _initialize():call_deferred("test")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error(label)
func quiet(w):
 w.set_physics_process(false);w.set_process(false);w.spawn_timer=10000;w.drone_timer=10000;w.hazard_timer=10000;w.gate_timer=10000;w.fire_timer=10000;w.missile_timer=10000;w.side_timer=10000;w.invulnerable=10000;w.mission.clear()
func step(w,seconds:float):
 for i in ceili(seconds*60):w.tick(1.0/60);w.tick_effects(1.0/60)
func test():
 SaveStore.directory_override="res://tests/.tmp/feedback184"
 var w=FlightWorld.new();root.add_child(w);var r=RunState.create();r.stage=9;r.route=3;w.begin(r);quiet(w);w.entities.clear();w.spawn_boss();var boss=w.entities.back();boss.p=Vector2(950,400)
 w.spawn_asteroid(1050,{"y":150.0,"r":40.0,"split":true});w.entities.back().v=Vector2.ZERO
 var victories=[0];w.victory.connect(func():victories[0]+=1)
 var sounds=[];w.sound.connect(func(key):sounds.append(key))
 w.destroy(boss);check(BossCollapse.active(w) and victories[0]==0 and BossCollapse.opacity(w.defeated_boss)==1,"Final boss remains visible while its reactor begins to fail")
 step(w,1.8);check(BossCollapse.active(w) and victories[0]==0 and w.explosions.size()>0,"Secondary bursts unfold before final victory")
 SaveStore.write("collapse",{"run":r.serialize(),"world":w.snapshot()});var saved=SaveStore.read("collapse")
 var copy=FlightWorld.new();root.add_child(copy);var restored=RunState.restore(saved.run);copy.restore(restored,saved.world);quiet(copy);copy.active=true
 var second=[0];copy.victory.connect(func():second[0]+=1)
 step(copy,1.1);check(not BossCollapse.active(copy) and copy.defeated_boss.get("collapse_done",false) and second[0]==0,"A restored collapse completes but still waits for surviving rocks")
 for e in copy.entities.duplicate():
  if not e.dead:copy.destroy(e,false)
 copy.enemy_shots.clear();copy.hazards.clear();copy.finish_transition_if_clear()
 check(second[0]==1 and not copy.active,"Final destruction and field cleanup produce one victory")
 copy.finish_transition_if_clear();check(second[0]==1,"A repeated cleanup cannot duplicate the victory")
 check(sounds.has("explosion_boss_rupture"),"The rupture sequence uses its own cue")
 copy.queue_free();w.queue_free();await process_frame
 w=FlightWorld.new();root.add_child(w);r=RunState.create();r.missile_level=1;w.begin(r);quiet(w);w.entities.clear();w.spawn_asteroid(w.player.x+130,{"y":w.player.y,"r":35.0,"split":true});var target=w.entities.back();target.v=Vector2.ZERO;target.hp=100000
 var impacts=[];w.sound.connect(func(key):impacts.append(key));w.fire_missiles();step(w,.65)
 check(impacts.has("explosion_missile") and w.explosions.any(func(e):return e.style=="missile"),"A nonlethal missile strike has a visible blast and its own impact sound")
 check(w.explosions.size()<=14 and w.particles.size()<=450,"Missile feedback respects effect limits")
 w.queue_free();await process_frame
 for locale in ExpeditionText.LOCALES:
  Loc.configure(locale)
  for kind in ["surface","cave","rescue","probe"]:
   r=RunState.create();r.stage=1
   var event={"key":"184:"+kind,"type":kind,"biome":0,"seed":17813,"duration":100.0,"contract":"184probe"}
   if kind=="probe":r.exploration.contracts["184probe"]="pending"
   r.exploration.activity=event.duplicate();var before=MissionAftermath.capture(r);ExpeditionLog.finish(r,true)
   var body=MissionAftermath.result(r,event,true,before)
   check(body.contains(MissionAftermath.t("rewards")) and body.contains("+1 "+MissionAftermath.t("xenite")),locale+" reports the real reward for "+kind)
   check((r.cargo==before.cargo) if kind=="probe" else r.cargo.ferrite-before.cargo.ferrite==12,locale+" probe delivery does not invent a mineral reward")
   var balance=r.serialize();ExpeditionLog.finish(r,true);check(r.serialize()==balance,"Finishing the same mission twice does not award again")
   if kind=="rescue":
    check(body.contains("%03d"%(int(r.exploration.passenger.destination)/10+1)),locale+" rescue result includes the onward escort destination")
    var arrival_before=MissionAftermath.capture(r);var dest=int(r.exploration.passenger.destination);r.galaxy=dest/10;r.stage=dest%10;var captain=ExpeditionLog.arrive(r)
    check(not captain.is_empty() and MissionAftermath.arrival(r,captain,arrival_before).contains("+2 "+MissionAftermath.t("xenite")),locale+" captain thanks the player at the actual arrival reward")
 Loc.configure("tr")
 r=RunState.create("relic_009");r.level=1;var first=SignatureArsenal.homing_efficiency(r);r.level=60;check(first==.70 and is_equal_approx(SignatureArsenal.homing_efficiency(r),.92),"Research progressively restores guided-core output")
 var main=load("res://scenes/main.tscn").instantiate();main.cinematic_enabled=false;main.animate_transitions=false;root.add_child(main)
 main.run=RunState.create();main.run.exploration.activity={"key":"lang-result","type":"rescue","seed":1,"biome":0,"duration":90.0};var before=MissionAftermath.capture(main.run);var ev=ExpeditionLog.finish(main.run,true)
 main.custom_story("expedition_result","","",4,"hangar",{"after_event":ev,"after_success":true,"after_before":before})
 for locale in ["en","ru","de","tr"]:
  Loc.configure(locale);main.show_story_page();check(main.story_payload.has("after_event") and main.ui.widgets.story_body.text.contains(MissionAftermath.t("rewards")),"Visible result follows the current language while preserving semantic data")
 main.save_game();check(main.load_game() and main.story_payload.has("after_event"),"Mission receipt semantics survive a save and load")
 main.queue_free();await process_frame
 print("FEEDBACK 184: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
