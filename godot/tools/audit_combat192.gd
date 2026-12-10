extends SceneTree
# Actual FlightWorld ticks and paid-campaign snapshots. Automated controller, not humans.
class QuietWorld extends FlightWorld:
 func rock_blast(_e:Dictionary,_scale:float=1.0)->void:pass
 func burst(_p:Vector2,_c:Color,_n:int=18,_speed:float=180.0)->void:pass
 func explosion(_p:Vector2,_r:float,_heavy:bool=false,_effect:String="")->void:pass
var w
var rows=[]
const DT=.05
const BOSS_TRIAL_LIMIT=300.0
func _initialize():call_deferred("audit")
func reset(s):
 w.begin(s);w.setup_mission();w.set_process(false);w.set_physics_process(false);w.set_process_input(false);w.set_process_unhandled_input(false)
 w.player=Vector2(w.bounds().x*.23,ViewportLayout.flight_rect(root).get_center().y)
func control(direction:Vector2):
 if not w.dragging:w.start_drag(0,Vector2(120,400))
 w.drag_current=w.drag_start+direction.limit_length(1)*TouchSteering.radius(root)
func brain(elapsed:float):
 var rect=ViewportLayout.flight_rect(root);var best=Vector2.ZERO;var score=INF;var radius=PlayerHull.shape(w.run.ship_id).radius
 for direction in [Vector2.ZERO,Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2(-1,-1).normalized(),Vector2(-1,1).normalized(),Vector2(1,-1).normalized(),Vector2(1,1).normalized()]:
  var target=(w.player+direction*w.run.maneuver_speed()*.34).clamp(rect.position,rect.end)
  var cost=absf(target.x-w.bounds().x*.24)*.012+direction.length()*.08
  for e in w.entities:
   if e.dead:continue
   var velocity:Vector2=e.get("v",Vector2(-120,0));var predicted:Vector2=e.p+velocity*.34
   var safe=float(e.r)*.95+radius+28
   var distance=target.distance_to(predicted)
   if distance<safe*1.7:cost+=pow(maxf(0,1.7-distance/safe),2)*38
  for shot in w.enemy_shots:
   if shot.dead or shot.get("delay",0)>0:continue
   var predicted:Vector2=shot.p+shot.v*.24
   var near=Geometry2D.get_closest_point_to_segment(target,shot.p,predicted).distance_to(target)
   cost+=maxf(0,1-near/(radius+25))*28
  for hazard in w.hazards:
   if hazard.get("kind")=="gate" and absf(hazard.p.x-target.x)<750:
    cost+=maxf(0,absf(target.y-hazard.p.y)-(hazard.gap*.5-radius-12))*.8
   elif hazard.get("kind")=="pulsar":cost+=maxf(0,1-absf(target.y-hazard.p.y)/(hazard.r+radius+35))*50
   elif absf(hazard.p.y-target.y)<radius+40 and hazard.p.x>target.x and hazard.p.x<target.x+500:cost+=35
  for ore in w.minerals:
   if ore.dead:continue
   var distance=target.distance_to(ore.p)
   if distance<320:cost-=maxf(0,1-distance/320)*.38
  if cost<score:score=cost;best=direction
 control(best)
 if w.run.hull<w.run.max_hull()*.35:w.run.use_kit()
func clear_fx():w.particles.clear();w.explosions.clear();w.floaters.clear()
func field(snapshot:Dictionary)->Dictionary:
 var s=RunState.restore(snapshot.run);s.route=1;s.route_time=0;s.stage_resolved=false;s.exploration.activity.clear();reset(s)
 var before=s.cargo.duplicate();var hp=s.hull+s.shield;var mined=s.mined;var kills=s.kills;var duration=s.route_spec().duration;var elapsed=0.0;var decision=0.0
 while w.active and elapsed<duration+45:
  if elapsed>=decision:brain(elapsed);decision+=.15
  w.tick(DT);w.tick_effects(DT);clear_fx();elapsed+=DT
 var ore={}
 for key in s.cargo:ore[key]=s.cargo[key]-before[key]
 return {"type":"actual_field","galaxy":snapshot.galaxy+1,"build":snapshot.build,"ship":s.ship_id,"seconds":elapsed,"alive":s.hull>0,"hull_fraction":s.hull/s.max_hull(),"damage_received":hp-s.hull-s.shield,"minerals_collected":s.mined-mined,"ore_delta":ore,"kills":s.kills-kills,"note":"Rule-based .15s dodge/collection controller; no invulnerability or free repairs; normal damage and real pickups."}
func boss(snapshot:Dictionary)->Dictionary:
 var s=RunState.restore(snapshot.run);s.route=3;s.route_time=0;s.stage_resolved=false;s.exploration.activity.clear();reset(s);w.entities.clear();w.hazards.clear();w.mission.clear();w.spawn_timer=10000;w.hazard_timer=10000;w.gate_timer=10000;w.spawn_boss();var target=w.get_boss();target.p=Vector2(w.bounds().x*.78,w.bounds().y*.5);var hp=float(target.hp);var elapsed=0.0;w.invulnerable=10000
 while w.active and elapsed<BOSS_TRIAL_LIMIT and not w.get_boss().is_empty():
  target=w.get_boss();control(Vector2(0,clampf((target.p.y-w.player.y)/65.0,-1,1)))
  w.tick(DT);w.tick_effects(DT);clear_fx();elapsed+=DT
 var remaining=0.0 if w.get_boss().is_empty() else float(w.get_boss().hp)
 return {"type":"actual_boss_offense","galaxy":snapshot.galaxy+1,"build":snapshot.build,"ship":s.ship_id,"power":s.level,"speed":s.speed_level,"seconds":elapsed,"defeated":remaining<=0,"hp":hp,"damage":hp-remaining,"damage_per_second":(hp-remaining)/maxf(DT,elapsed),"remaining_fraction":remaining/hp,"note":"Actual boss motion, attacks, helpers and projectiles; player invulnerable ONLY to isolate offensive throughput. Not a survival test."}
func audit():
 var args := OS.get_cmdline_user_args()
 var input_path := args[0] if not args.is_empty() else "res://../artifacts/revision192/combat-snapshots.json"
 var report_path := args[1] if args.size() > 1 else "res://../artifacts/revision192/combat-balance.json"
 var snapshots = JSON.parse_string(FileAccess.get_file_as_string(input_path))
 if not snapshots is Array or snapshots.is_empty():
  push_error("No campaign snapshots. Run audit_campaign192.gd first.")
  quit(1);return
 w=QuietWorld.new();root.add_child(w);w.set_process(false);w.set_physics_process(false)
 for snapshot in snapshots:
  if snapshot.style != "adept" or not int(snapshot.galaxy) in [0, 49, 99]: continue
  var flight:=field(snapshot);var duel:=boss(snapshot)
  for result in [flight,duel]:
   result.mode=snapshot.mode
   rows.append(result)
  print("COMBAT G",snapshot.galaxy+1," ",snapshot.mode," FIELD ",flight.alive," BOSS ",duel.seconds," remaining ",duel.remaining_fraction)
 var out=FileAccess.open(report_path,FileAccess.WRITE)
 out.store_string(JSON.stringify({"dt":DT,"rows":rows},"  "));out.close()
 w.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache()
 print("COMBAT COMPLETE ",rows.size()," encounters");quit()
