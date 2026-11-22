extends SceneTree
const Alien=preload("res://scripts/enemy_hull.gd")
const Hull=preload("res://scripts/player_hull.gd")
const Passage=preload("res://scripts/rock_passage.gd")
const Art=preload("res://scripts/encounter_visuals.gd")
var passed:=0
var failed:=0
func _initialize():call_deferred("tests")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func local(at:Vector2,size:Vector2)->Vector2:return (Vector2(-160,-100)+at/size*Vector2(330,200))*.43
func confident(image:Image,at:Vector2i,solid:bool)->bool:
 for delta in [Vector2i.ZERO,Vector2i(12,0),Vector2i(-12,0),Vector2i(0,12),Vector2i(0,-12),Vector2i(8,8),Vector2i(-8,-8),Vector2i(8,-8),Vector2i(-8,8)]:
  var a=image.get_pixelv(at+delta).a
  if a<.98 if solid else a>.01:return false
 return true
func quiet(w):
 w.set_process(false);w.set_physics_process(false);w.spawn_timer=10000;w.drone_timer=10000;w.hazard_timer=10000;w.gate_timer=10000;w.fire_timer=10000;w.side_timer=10000;w.missile_timer=10000;w.invulnerable=0;w.entities.clear();w.hazards.clear();w.enemy_shots.clear();w.mission.clear()
func tests():
 SaveStore.directory_override="res://tests/.tmp/hulls191"
 var ids=["kestrel","aegis","ravager"]
 for i in range(1,101):ids.append("relic_%03d"%i)
 var total_inner=0;var missed_inner=0;var empty_points=0;var phantom_hits=0;var wing_probes={};var max_vertices=0
 for id in ids:
  var path="res://assets/ships/"+id+"_v2.webp";var image=load(path).get_image();var shape=Hull.shape(id)
  check(shape.sha256==FileAccess.get_sha256(path),"Collision profile matches the current ship image "+id)
  check(not shape.polygons.is_empty() and shape.radius>20 and shape.radius<90,"Plausible precomputed hull geometry "+id)
  var inner=0;var misses=0;var empty=0;var phantom=0;var vertices=0;var best=Vector2.ZERO
  for p in shape.polygons:vertices+=p.size()
  max_vertices=maxi(max_vertices,vertices)
  for y in range(20,image.get_height()-20,26):
   for x in range(20,image.get_width()-20,26):
    var at=Vector2i(x,y);var p=local(Vector2(at),Vector2(image.get_size()))
    if confident(image,at,true):
     inner+=1
     if not Hull.profile_collides(shape,p,p,0):misses+=1
     elif absf(p.y)>absf(best.y):best=p
    elif confident(image,at,false):
     empty+=1
     if Hull.profile_collides(shape,p,p,0):phantom+=1
  total_inner+=inner;missed_inner+=misses;empty_points+=empty;phantom_hits+=phantom
  check(inner>20 and float(misses)/maxi(1,inner)<.025,"Raster oracle: solid interior remains hittable "+id)
  check(float(phantom)/maxi(1,empty)<.008,"Raster oracle: empty space remains safe "+id)
  wing_probes[id]=best
  for bank in [-.11,0.0,.11]:
   var point=best.rotated(bank)
   check(Hull.collides(id,point,point,2,bank),"Banked wing is covered "+id)
   check(Hull.collides(id,point+Vector2(-160,0),point+Vector2(160,0),2,bank),"Fast projectile sweep catches the wing "+id)
 check(float(missed_inner)/maxi(1,total_inner)<.012,"Aggregate confident interior coverage exceeds 98.8 percent")
 check(float(phantom_hits)/maxi(1,empty_points)<.003,"Aggregate confident empty-space false positives stay below .3 percent")
 check(max_vertices<=160,"All precomputed hulls have a bounded contour size")
 var alien_empty=0;var alien_false=0
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://assets/revision191/art_briefs_v1.json")).assets:
  if row.kind!="enemy":continue
  var image=load("res://assets/revision191/"+row.file).get_image()
  var key=str(row.id);var solar=key.begins_with("solar_")
  var kind=("carrier" if key=="solar_heavy" else "sniper" if key=="solar_sniper" else "drone") if solar else key
  var entity={"kind":kind,"p":Vector2(500,300),"technology":"solar" if solar else "","age":0.0}
  var scale_factor=Art.draw_scale(entity);var wrong=0;var solid=0;var phantom=0;var empty=0
  for y in range(20,image.get_height()-20,32):
   for x in range(20,image.get_width()-20,32):
    var at=Vector2i(x,y);var point=(Vector2(-180,-130)+Vector2(at)/Vector2(image.get_size())*Vector2(360,260))*scale_factor+entity.p
    if confident(image,at,true):
     solid+=1
     if not Alien.collides(entity,point,point,0):wrong+=1
    elif confident(image,at,false):
     empty+=1
     if Alien.collides(entity,point,point,0):phantom+=1
  alien_empty+=empty;alien_false+=phantom
  check(float(wrong)/maxi(1,solid)<.025,"Alien gunfire collision follows the solid carapace "+key)
  check(float(phantom)/maxi(1,empty)<.008,"Alien crescent voids do not create phantom hits "+key)
 check(alien_false==0,"Sampled empty spaces in all nine alien hulls stay clear")
 var w=FlightWorld.new();root.add_child(w)
 for id in ["kestrel","aegis","ravager","relic_010","relic_050","relic_100"]:
  var state=RunState.create(id);w.begin(state);quiet(w);var probe=Vector2(wing_probes[id]);var before=state.hull+state.shield
  w.enemy_shots.append({"p":w.player+probe-Vector2(50,0),"v":Vector2(6000,0),"r":2.0,"damage":8.0,"life":2.0,"dead":false})
  w.tick(1.0/60)
  check(state.hull+state.shield<before,"Real enemy bullet damages the sampled wing "+id)
  state=RunState.create(id);w.begin(state);quiet(w);before=state.hull+state.shield
  w.spawn_asteroid(w.player.x+probe.x,{"y":w.player.y+probe.y,"r":6.0,"split":true});w.entities.back().v=Vector2.ZERO;w.tick(1.0/60)
  check(state.hull+state.shield<before,"Real asteroid damages the sampled wing "+id)
 var state=RunState.create();w.begin(state);quiet(w);w.spawn_drone("interceptor");var radius=w.entities.back().r
 check(is_equal_approx(radius,28.0*1.20),"Enemy collision size grows with its new 20 percent visual increase")
 var saved=w.snapshot();var copy=FlightWorld.new();root.add_child(copy);copy.restore(RunState.restore(state.serialize()),saved)
 check(is_equal_approx(copy.entities.back().r,radius),"Repeated saves do not multiply enemy size again")
 saved.entities[0].erase("hull_scale191");saved.entities[0].r=28.0;copy.restore(RunState.restore(state.serialize()),saved)
 check(is_equal_approx(copy.entities.back().r,radius),"Older enemy snapshots acquire the new size once")
 w.entities.clear();w.spawn_boss();check(w.get_boss().r==108.0,"Boss hit radius and visual size are unchanged")
 var gate={"kind":"gate","rock_profile":2,"rock_seed":17813,"p":Vector2(600,360),"gap":210.0,"age":3.0,"v":Vector2(-145,0),"life":30.0,"warning":0.0}
 for side in [-1,1]:
  var body=Passage.pose(gate,Vector2(1280,720),side);var face=Passage.face(gate,Vector2(1280,720),side)
  check(face.size()>20 and body.radii.x>500,"Passage consists of two complete giant asteroid bodies")
  check(Geometry2D.is_point_in_polygon(body.center,face),"Visible asteroid centre is solid")
  var extreme=INF if side>0 else -INF
  for p in face:extreme=minf(extreme,p.y) if side>0 else maxf(extreme,p.y)
  check(absf(extreme-(gate.p.y+side*gate.gap*.5))<.05,"Rendered asteroid outlines meet the intended gap")
 for id in ids:
  check(not Passage.collision(gate,Vector2(1280,720),Vector2(200,360),Vector2(1000,360),18,id,.11),"Every ship can pass through the visibly open giant-asteroid corridor "+id)
  var body=Passage.pose(gate,Vector2(1280,720),-1)
  check(Passage.collision(gate,Vector2(1280,720),body.center,body.center,18,id,0),"Every ship collides with the actual asteroid body "+id)
 gate.p.x=-150;check(not Passage.fully_left(gate,Vector2(1280,720)),"A partial giant asteroid remains until its last visible edge leaves")
 w.begin(RunState.create());quiet(w);w.hazards=[gate.duplicate(true)];w.tick_hazards(.01)
 check(w.hazards.size()==1,"General hazard pruning cannot remove a still-visible giant asteroid")
 gate.p.x=-1000;check(Passage.fully_left(gate,Vector2(1280,720)),"Giant-asteroid cleanup ends after both bodies leave")
 for biome in 6:
  for id in ["kestrel","aegis","relic_100"]:
   state=RunState.create(id);state.galaxy=biome;state.exploration.activity={"type":"surface","key":"shape","seed":17813,"biome":biome,"duration":124.0,"min_duration":90.0};w.begin(state);quiet(w);ExpeditionFlight.setup(w);w.player.y=w.bounds().y-50;ExpeditionFlight.after_move(w)
   var clear=true
   for p in Hull.shape(id).support:
    var point=w.player+(Vector2(p)*Hull.DODGE_SCALE).rotated(w.bank)
    if point.y>ExpeditionFlight.surface_floor(w,point.x)+.05:clear=false
   check(clear,"Terrain response keeps every collision hull point above the floor "+id+str(biome))
 for kind in ["drone","interceptor","carrier","scavenger","bulwark","sniper"]:
  for solar in [false,true]:check(Art.enemy(kind,solar).resource_path.ends_with("_v4.webp"),"Updated alien art is used by actual encounters")
 for variant in [1,2]:
  var audio=load("res://assets/audio/missile_departure191_%d.wav"%variant)
  check(audio is AudioStreamWAV and audio.format==AudioStreamWAV.FORMAT_QOA,"Short launch variants use low-latency QOA compression")
 var start=Time.get_ticks_usec();var hits=0
 for i in 5000:
  var a=Vector2((i%81)-40,(i%61)-30)
  if Hull.collides("relic_100",a,a+Vector2(25,4),3,.08):hits+=1
 var micro=float(Time.get_ticks_usec()-start)/5000.0
 var report={"interior_samples":total_inner,"missed_interior":missed_inner,"empty_samples":empty_points,"false_positive":phantom_hits,"max_vertices":max_vertices,"near_query_mean_us":micro,"benchmark_hits":hits}
 var out=FileAccess.open("res://../artifacts/revision191/hull-verification.json",FileAccess.WRITE);out.store_string(JSON.stringify(report,"  "));out.close();print(report)
 w.queue_free();copy.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();await process_frame
 print("HULLS191: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
