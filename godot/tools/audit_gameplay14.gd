extends SceneTree
# Runs production movement, collisions, weapons, pickups and phase transitions.
# This scripted pilot is not evidence of human difficulty or retention.
class AuditMain extends "res://scripts/main.gd":
 func save_game(_checkpoint:bool=false) -> bool:return true

var main
var frames=0
var simulated=0.0
var side_seen={}
var result={}
var began=0
var route_frames=0
var target=Vector2.ZERO
func _initialize():call_deferred("play_campaign")
func shop():
 var s=main.run
 s.repair();s.recharge()
 while s.upgrade_weapon():pass
 while s.upgrade_speed():pass
 if s.magnet_level<2:s.upgrade_magnet()
 while s.upgrade_reactor():pass
 while s.upgrade_missile():pass
 while s.upgrade_side():pass
 while s.upgrade_shield():pass
 while s.upgrade_engine():pass
 s.upgrade_refit()
 if s.total_progress()>3 and not s.mod_active():s.toggle_mod()
 if s.kits<2:s.buy_kit()

func choose_target() -> Vector2:
 var w=main.world;var rect=ViewportLayout.flight_rect(main.get_viewport());var s=main.run
 var aim=rect.get_center()
 var boss=w.get_boss()
 if not boss.is_empty():aim=Vector2(rect.position.x+rect.size.x*.22,boss.p.y)
 else:
  var closest=INF
  for e in w.entities:
   if not e.dead and e.p.x>w.player.x+80 and e.p.x<closest:closest=e.p.x;aim=Vector2(w.player.x,e.p.y)
 var objective=Vector2.INF
 if ExpeditionLog.active(s):
  if s.exploration.activity.type in ["surface","cave"] and not w.mission.nodes.is_empty():objective=Vector2(rect.position.x+rect.size.x*.25,w.mission.nodes[0].p.y)
  elif s.exploration.activity.type=="rescue" and not w.mission.done:objective=Vector2(rect.position.x+rect.size.x*.25,w.mission.p.y)
 elif not w.mission.is_empty() and not w.mission.get("done",false) and w.mission.type in ["rescue","relay"]:objective=Vector2(rect.position.x+rect.size.x*.25,w.mission.p.y)
 var candidates=[w.player,Vector2(rect.position.x+rect.size.x*.25,aim.y)]
 if objective!=Vector2.INF:candidates.append(objective)
 for x in [.12,.24,.36]:
  for y in [.10,.25,.40,.55,.70,.85]:candidates.append(rect.position+rect.size*Vector2(x,y))
 for ore in w.minerals:
  if not ore.dead and ore.p.x<rect.end.x-100:candidates.append(ore.p)
  if candidates.size()>=30:break
 var best=w.player;var score_best=-INF
 for candidate in candidates:
  candidate=candidate.clamp(rect.position+Vector2(18,18),Vector2(rect.position.x+rect.size.x*.48,rect.end.y-22))
  var future=w.player+(candidate-w.player).limit_length(s.maneuver_speed()*.75)
  var score=-w.player.distance_to(candidate)*.015-absf(candidate.y-aim.y)*.035
  if not boss.is_empty():score-=absf(candidate.x-(rect.position.x+rect.size.x*.25))*.04
  if objective!=Vector2.INF:score-=candidate.distance_to(objective)*.18
  var ore_gain=0.0
  for ore in w.minerals:
   if not ore.dead:ore_gain=maxf(ore_gain,(minf(650,w.player.distance_to(ore.p))-minf(650,candidate.distance_to(ore.p)))*.04)
  score+=ore_gain
  for shot in w.enemy_shots:
   if shot.dead or shot.get("delay",0)>.5:continue
   var a:Vector2=shot.p-w.player;var b:Vector2=shot.p+shot.v*.75-future
   var distance=Geometry2D.get_closest_point_to_segment(Vector2.ZERO,a,b).length()
   var clearance=distance-float(shot.r)-24
   score-=1000 if clearance<5 else 180 if clearance<25 else 35 if clearance<60 else 0
  for e in w.entities:
   if e.dead:continue
   var velocity:Vector2=e.get("v",Vector2(-110,0))
   var distance=Geometry2D.get_closest_point_to_segment(Vector2.ZERO,e.p-w.player,e.p+velocity*.75-future).length()
   var clearance=distance-float(e.r)-22
   score-=1500 if clearance<5 else 120 if clearance<32 else 0
  for hazard in w.hazards:
   if hazard.get("kind","")=="pulsar" and hazard.warning<.65 and absf(future.y-hazard.p.y)<float(hazard.r)+28:score-=2000
   elif hazard.get("kind","")=="gate" and absf(future.x-hazard.p.x)<75 and absf(future.y-hazard.p.y)>hazard.gap*.5-28:score-=2000
   elif hazard.get("kind","") not in ["pulsar","gate"]:
    var v:Vector2=hazard.get("v",Vector2.ZERO)
    if Geometry2D.get_closest_point_to_segment(Vector2.ZERO,hazard.p-w.player,hazard.p+v*.75-future).length()<hazard.r+30:score-=2000
  if ExpeditionLog.active(s):
   var type=str(s.exploration.activity.type)
   if type=="cave":
    var gap=ExpeditionFlight.corridor(w,future.x+ExpeditionBiomes.for_world(w).speed*.75)
    if future.y<gap.x+35 or future.y>gap.y-35:score-=2500
   elif type=="surface" and future.y>ExpeditionFlight.surface_floor(w,future.x+70)-35:score-=2500
  if score>score_best:score_best=score;best=candidate
 return best

func play_campaign():
 began=Time.get_ticks_msec()
 SaveStore.directory_override="res://tests/.tmp/gameplay14"
 for key in ["profile","preferences","active"]:SaveStore.write(key,{})
 main=AuditMain.new();root.add_child(main);await process_frame
 main.audio.enabled=false;main.set_process(false);main.world.set_physics_process(false);main.world.set_process(false)
 main.selected_ship="kestrel";main.start_run();main.finish_story()
 var last_progress=-1
 var max_frames=12000000
 var stop_at=int(OS.get_cmdline_user_args()[0]) if not OS.get_cmdline_user_args().is_empty() else 1000
 while frames<max_frames:
  var s=main.run;var w=main.world
  var progress=s.galaxy*10+s.stage
  if progress!=last_progress:
   if progress%10==0:print(JSON.stringify({"galaxy":s.galaxy+1,"stage":s.stage+1,"hull":s.hull,"power":s.level,"speed":s.speed_level,"cargo":s.cargo,"deaths":s.deaths,"seconds":snappedf(simulated,.1),"wall_seconds":(Time.get_ticks_msec()-began)/1000.0}))
   last_progress=progress
  if progress>=stop_at:result.reason="checkpoint";break
  match main.phase:
   "flight":
    if frames%5==0:target=choose_target()
    w.dragging=true;w.drag_origin=target;w.drag_start=Vector2.ZERO;w.drag_current=Vector2.ZERO
    if s.hull<s.max_hull()*.35:w.repair_kit()
    w.tick(1.0/30);w.tick_effects(1.0/30);frames+=1;simulated+=1.0/30;route_frames+=1
    if route_frames>16000:result.reason="combat_timeout";break
   "hangar":
    route_frames=0;shop()
    var offer=ExpeditionLog.offer(s)
    if not offer.is_empty() and not side_seen.has(offer.type):
     side_seen[offer.type]=true;main.begin_expedition(false)
    else:
     if ExpeditionLog.needs_choice(s):ExpeditionLog.decide(s,"declined")
     main._on_action("depart","")
   "story":main._on_action("story_next","")
   "boss_exit":main.finish_boss_exit()
   "stage_clear":main.next_stage()
   "galaxy_clear":main.next_galaxy("current")
   "defeat":
    if not main.buy_replacement():result.reason="no_replacement";break
   "game_over":result.reason="game_over";break
   "victory":result.reason="complete";break
   _:result.reason="unexpected_phase:"+main.phase;break
  if frames%1200==0:await process_frame
 result.merge({"galaxy":main.run.galaxy+1,"stage":main.run.stage+1,"phase":main.phase,"frames":frames,"simulated_seconds":simulated,"wall_seconds":(Time.get_ticks_msec()-began)/1000.0,"hull":main.run.hull,"deaths":main.run.deaths,"cargo":main.run.cargo,"side_types":side_seen.keys()},true)
 var path="res://../artifacts/revision14/gameplay-pilot.json";var f=FileAccess.open(path,FileAccess.WRITE);f.store_string(JSON.stringify(result));f.close();print("GAMEPLAY AUDIT "+JSON.stringify(result))
 main.queue_free();await process_frame;quit()
