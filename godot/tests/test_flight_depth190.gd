extends SceneTree
var passed:=0
var failed:=0
const Passage=preload("res://scripts/rock_passage.gd")
const Drive=preload("res://scripts/touch_steering.gd")
const Fits=preload("res://scripts/ship_fittings.gd")
const Visuals=preload("res://scripts/encounter_visuals.gd")
func _initialize():call_deferred("tests")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func quiet(w):
 w.set_process(false);w.set_physics_process(false);w.entities.clear();w.hazards.clear();w.enemy_shots.clear();w.mission.clear()
 w.spawn_timer=10000;w.drone_timer=10000;w.hazard_timer=10000;w.gate_timer=10000;w.fire_timer=10000;w.side_timer=10000;w.missile_timer=10000;w.invulnerable=10000
func step(w,seconds:float):
 for i in ceili(seconds*60):w.tick(1.0/60)
func steer(w,at:Vector2):
 var e=InputEventScreenDrag.new();e.index=0;e.position=at;e.relative=at-w.drag_current;w._unhandled_input(e)
func tests():
 SaveStore.directory_override="res://tests/.tmp/flight-depth190"
 var w=FlightWorld.new();root.add_child(w)
 for size in [Vector2i(844,390),Vector2i(1280,590),Vector2i(1920,1080)]:
  root.size=size;await process_frame
  var area=ViewportLayout.flight_rect(root)
  for side in [-1,1]:
   w.begin(RunState.create());quiet(w);w.player=area.get_center();var reach=Drive.radius(root)
   w.start_drag(0,Vector2(size.x*(.80 if side>0 else .2),size.y*.65));steer(w,w.drag_current+Vector2(side*reach,0))
   var start=w.player.x;step(w,.25);var first=w.player.x;step(w,.25)
   check((first-start)*side>10 and (w.player.x-first)*side>10,"Held short thumb stroke keeps moving "+str(size)+str(side))
   step(w,4);check(absf(w.player.x-(area.end.x if side>0 else area.position.x))<.1,"Movement reaches the edge without another stroke")
   steer(w,w.drag_current-Vector2(side*reach*.5,0));var edge=w.player.x;step(w,.20)
   check((w.player.x-edge)*side < -5,"Edge reversal has no overscroll dead zone")
   w.cancel_drag();step(w,.5);check(w.velocity.length()<.1,"Lifting the finger brakes to a stop")
  w.begin(RunState.create());quiet(w);w.player=area.get_center();w.start_drag(0,Vector2(100,200));var reach=Drive.radius(root)
  steer(w,w.drag_current+Vector2.ONE*reach*5)
  check(w.drag_start.distance_to(w.drag_current)<=reach+.1,"Floating origin limits long drags")
  check(Drive.direction(w.drag_start,w.drag_current,reach).length()<=1.001,"Diagonal input cannot exceed maneuver speed")
  w.begin(RunState.create());quiet(w);w.player=area.get_center();w.start_drag(-1,Vector2(300,200));w.drag_current+=Vector2(35,0)
  var target=w.player+Vector2(35*1.35,0);step(w,1.5)
  check(w.player.distance_to(target)<2,"Desktop mouse retains precise target-follow control")
 var r=RunState.create();r.side_level=1;r.missile_level=1;r.route=3;w.begin(r);quiet(w);w.spawn_boss();var boss=w.get_boss();
 w.entities.clear();w.defeated_boss=boss.duplicate(true);w.defeated_boss.dead=true;w.shots.clear();w.missiles.clear();var cues=[];w.sound.connect(func(key):cues.append(key))
 w.fire_weapon();w.fire_side_weapons();w.fire_missiles()
 check(w.shots.is_empty() and w.missiles.is_empty() and cues.is_empty(),"Boss defeat suppresses every automatic firing source")
 w.spawn_asteroid(900,{"y":200.0,"r":40.0,"split":true});w.fire_weapon()
 check(not w.shots.is_empty(),"Last remaining cleanup targets can still be cleared")
 var ids=["kestrel","aegis","ravager"]
 for i in range(1,101):ids.append("relic_%03d"%i)
 for id in ids:
  var image=load("res://assets/ships/"+id+"_v2.webp").get_image()
  for side in [-1,1]:
   var local=Fits.mount(id,side);var pixel=(local-Vector2(-160,-100))/Vector2(330,200)*Vector2(image.get_size())
   check(image.get_pixelv(Vector2i(pixel)).a>.7,"Pod hardpoint sits on solid hull "+id)
  for bank in [-.12,.0,.12]:
   r=RunState.create(id);r.side_level=1;w.begin(r);quiet(w);w.bank=bank;w.fire_side_weapons()
   for i in 2:
    var side=-1 if i==0 else 1;var spec=r.side_weapon();var expected=Fits.at(id,w.player,bank,side)+Vector2.from_angle(side*spec.angle)*Fits.MUZZLE
    check(w.shots[i].p.distance_to(expected)<.01,"Side shots originate at their visible barrel "+id)
 for kind in ["drone","interceptor","carrier","scavenger","bulwark","sniper"]:
  for solar in [false,true]:check(Visuals.enemy(kind,solar)!=null,"Every normal and Dyson enemy resolves to detailed art")
 check(Visuals.enemies.size()<=Visuals.ENEMY_LIMIT,"Enemy texture cache has a fixed memory bound")
 for biome in 6:
  var p=ExpeditionBiomes.profile({"type":"surface","biome":biome,"seed":17813+biome})
  ExpeditionArt.prepare(p);var slot=ExpeditionArt.art_slot(false,biome);var region=Rect2(0,slot.y/3.0,1,1.0/3)
  var sources=[]
  for section in 3:sources.append(ExpeditionArt.surface_scene(p,section,region).texture.resource_path)
  check(sources[0]!=sources[1] and sources[1]!=sources[2] and sources[0]!=sources[2],"Each planet has three distinct connected views")
  check(ExpeditionArt.surface_scenes.size()==2,"Only the active biome's extra panoramas are resident")
 # Crossfade strips must cover the screen for every seam, with at most two layers.
 for time in range(0,5000,17):
  var strips=ExpeditionArt.scroll_strips(1280,time,1540,106)
  for x in [0.0,1.0,323.0,640.0,1000.0,1279.9]:
   var total=0.0
   for strip in strips:
    if x>=strip.span.x and x<=strip.span.y:
     var alpha=smoothstep(-strip.blend,strip.blend,x-strip.start) if strip.blend>0 else 1.0
     total=alpha+total*(1-alpha)
   check(total>.999,"Panorama seam leaves no uncovered frame")
 # New rock outlines and collision use exactly the same polygon, including swept contacts.
 var gate={"kind":"gate","rock_profile":1,"p":Vector2(600,360),"gap":210.0}
 for side in [-1,1]:
  var face=Passage.face(gate,Vector2(1280,720),side)
  check(absf(face[0].x-face[1].x)>200,"Rock formations have a broad natural base")
  var inside=Vector2(600,90 if side<0 else 630)
  check(Passage.collision(gate,Vector2(1280,720),inside,inside),"Visible rock body is solid")
  check(Passage.collision(gate,Vector2(1280,720),Vector2(400,inside.y),Vector2(800,inside.y)),"Fast movement cannot tunnel through a rock face")
 check(not Passage.collision(gate,Vector2(1280,720),Vector2(400,360),Vector2(800,360)),"The visibly open corridor is safe")
 for i in 18:
  var field=ParallaxField.new();var a=field.travel_mote_position(i,Vector2(1280,720),.05);var b=field.travel_mote_position(i,Vector2(1280,720),.10)
  check((a.x-b.x>7.0 and a.x-b.x<14.0) or b.x-a.x>1300,"Near dust travels left at a stable, readable speed")
 var rng_state=w.rng.state;var cosmetic=ParallaxField.new();cosmetic.follow(Vector2(600,300),Vector2(1280,720),.016)
 for i in 18:cosmetic.position_at(Vector2(.4,.6),2,Vector2(1280,720),float(i),.016)
 check(w.rng.state==rng_state,"Cosmetic depth does not consume gameplay randomness")
 w.queue_free();await process_frame
 var main=load("res://scenes/main.tscn").instantiate();main.profiles_enabled=false;main.cinematic_enabled=false;root.add_child(main);await process_frame
 main.run=RunState.create();main.world.begin(main.run);main.audio.effect("pulse");main.world.fire_weapon();main.world.player_mines.append({"p":Vector2.ZERO});main.world.status_effects.append({"p":Vector2.ZERO})
 main.set_phase("boss_exit")
 check(main.world.shots.is_empty() and main.world.missiles.is_empty() and main.world.player_mines.is_empty() and main.world.status_effects.is_empty(),"Boss dialogue clears friendly ordnance, including restored saves")
 check(main.audio.pools.weapon.all(func(v):return not v.playing),"Only weapon voices stop at the boss conversation")
 main.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache()
 print("FLIGHT DEPTH190: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
