extends SceneTree
var passed=0
var failed=0
var w
var routes=0
var victories=0
func _initialize():call_deferred("tests")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func reset():
 w.begin(RunState.create());w.set_process(false);w.set_physics_process(false);w.entities.clear();w.shots.clear();w.enemy_shots.clear();w.hazards.clear();w.minerals.clear();w.missiles.clear()
 w.spawn_timer=999;w.drone_timer=999;w.gate_timer=999;w.hazard_timer=999;w.fire_timer=999;w.invulnerable=999;routes=0;victories=0
 w.run.route_time=w.run.route_spec().duration
func ore():
 w.loot(Vector2(w.bounds().x*.75,w.bounds().y*.5),"ferrite",3,false);w.minerals[-1].v=Vector2.ZERO
func tests():
 SaveStore.directory_override="res://tests/.tmp/salvage195"
 w=FlightWorld.new();root.add_child(w);w.route_finished.connect(func():routes+=1);w.victory.connect(func():victories+=1)
 reset();ore();var before=w.run.cargo.duplicate();w.finish_transition_if_clear()
 check(w.active and routes==0 and w.salvage_left>=4 and w.salvage_left<=10,"Visible loot receives a bounded collection window before transition")
 check(not w.weapons_can_fire(),"The quiet collection window stops autofire")
 var time=w.run.route_time;var age=w.minerals[0].age;var left=w.salvage_left;w.tick(.2)
 check(w.run.route_time==time and w.minerals[0].age==age,"The route and loot expiry pause while collecting")
 check(w.salvage_left<left and w.active,"The countdown advances while the ship remains controllable")
 var ship_x=w.player.x;w.start_drag(0,Vector2(100,300));w.drag_current=Vector2(180,300);w.tick(.1)
 check(w.player.x>ship_x and w.active,"Touch steering really moves the ship during collection")
 var bombs=w.run.novas;w.nova();check(w.run.novas==bombs,"Collection cannot accidentally consume a Nova with no enemies")
 var snapshot=w.snapshot();w.restore(w.run,snapshot);w.active=true
 check(is_equal_approx(w.salvage_left,float(snapshot.salvage_left)),"Save/reload preserves the remaining collection time")
 w.tick(w.salvage_left+.01)
 check(routes==1 and not w.active and w.run.cargo==before,"Uncollected loot cannot hold the campaign forever or become a free award")
 w.finish_transition_if_clear();check(routes==1,"Repeated completion cannot duplicate rewards")
 reset();ore();w.finish_transition_if_clear();w.player=w.minerals[0].p;w.tick(.01)
 check(routes==1 and w.run.cargo.ferrite==15,"Collecting the final mineral immediately releases the next route")
 reset();ore();w.finish_transition_if_clear();w.finish_salvage();check(routes==1 and not w.active,"The continue button may end collection early")
 reset();w.finish_transition_if_clear();check(routes==1 and w.salvage_left<0,"An empty field does not add an artificial wait")
 reset();w.run.route=3;w.run.route_time=w.run.route_spec().duration;ore();w.finish_transition_if_clear()
 check(not w.boss_spawned and w.salvage_left>0,"Boss approach also permits collecting the final wave's loot")
 w.finish_salvage();check(w.boss_spawned and w.weapons_can_fire() and w.salvage_left<0,"Boss entry restores firing after salvage")
 reset();w.spawn_boss();ore();w.destroy(w.get_boss());w.finish_transition_if_clear()
 check(victories==0 and w.active and w.salvage_left>0,"Boss victory waits for its remaining minerals")
 w.finish_salvage();check(victories==1 and not w.active,"Collected/skipped boss loot completes the victory once")
 for galaxy in range(100):
  reset();w.run.galaxy=galaxy;w.run.stage=4;w.run.route_time=0;w.gate_timer=0;w.tick_gates(.01)
  check(w.hazards.any(func(h):return h.get("kind")=="gate")== (galaxy%6==0),"Giant passages recur throughout the full campaign G"+str(galaxy+1))
 var ids=["kestrel","aegis","ravager"]
 for i in range(1,101):ids.append("relic_%03d"%i)
 for id in ids:
  var shape=PlayerHull.shape(id);var rim=false;var deep=false
  for p in shape.support:
   var at=Vector2(p)*.986
   if PlayerHull.profile_collides(shape,at,at,0) and not PlayerHull.collides(id,at,at,0):rim=true
   var inner=Vector2(p)*.80
   if PlayerHull.profile_collides(shape,inner,inner,0) and PlayerHull.collides(id,inner,inner,0):deep=true
  check(rim and deep,"A tiny rim is forgiving while real body hits remain for "+id)
  var only_reduces=true
  for x in range(-75,76,15):
   for y in range(-60,61,15):
    var at=Vector2(x,y)
    if PlayerHull.collides(id,at,at+Vector2(10,2),2) and not PlayerHull.profile_collides(shape,at,at+Vector2(10,2),2):only_reduces=false
  check(only_reduces,"Grace never turns previously safe space into a hit "+id)
 var legacy=RunState.create("aegis");legacy.cleared_stages=999
 for key in legacy.cargo:legacy.cargo[key]=1000000
 var individual=RunState.restore(legacy.serialize())
 while individual.upgrade_weapon():pass
 while individual.upgrade_speed():pass
 check(legacy.calibrate_weapon() and legacy.level==individual.level and legacy.speed_level==individual.speed_level and legacy.cargo==individual.cargo,"Legacy helper matches individual prices and research limits")
 for kind in ["manta","leech"]:
  var texture=VoidCreatures.art(kind);check(texture!=null and texture.get_size()==Vector2(768,512) and texture.get_image().get_pixel(0,0).a<.01,"Detailed alien art keeps its transparent background "+kind)
 var main=load("res://scenes/main.tscn").instantiate();main.profiles_enabled=false;main.cinematic_enabled=false;root.add_child(main);await process_frame
 check(not main.ui.widgets.has("calibrate_weapon"),"The ambiguous bulk-calibration purchase is absent")
 for locale in Loc.LANGUAGES:
  Loc.configure(locale)
  check(locale=="tr" or Loc.t("GANİMET TOPLA · %d sn")!="GANİMET TOPLA · %d sn","The collection timer is translated "+locale)
 main.queue_free();w.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();VoidCreatures.textures.clear();print("SALVAGE195: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
