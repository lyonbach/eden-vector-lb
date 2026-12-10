extends SceneTree
func _initialize():call_deferred("audit")
func audit():
 var w=FlightWorld.new();root.add_child(w);w.set_process(false);w.set_physics_process(false)
 var failures=0;var peak=0;var warned=0
 for mode in Difficulty.ORDER:
  for g in 100:
   var s=RunState.create("kestrel",{},mode);s.galaxy=g;s.stage=9;s.route=3;w.begin(s);w.entities.clear();w.spawn_boss()
   var boss=w.get_boss();boss.p=Vector2(w.bounds().x-270,w.bounds().y*.5);boss.age=6;boss.hp=boss.max_hp*.2
   BossArsenal.phase_tick(w,boss,.01)
   if g>=2:
    if w.hazards.is_empty() or w.hazards[-1].warning<1:failures+=1
    else:warned+=1
   for i in 6:w.enemy_attack(boss)
   peak=maxi(peak,w.enemy_shots.size())
   if w.enemy_shots.size()>160 or not w.enemy_shots.all(func(p):return p.delay>=0 and is_finite(p.v.x) and is_finite(p.v.y)):failures+=1
   if g>=2:
    var fans=w.enemy_shots.filter(func(p):return p.get("look","")=="orb" and is_equal_approx(float(p.get("delay",0)),.95))
    if fans.size()<4:failures+=1
 print("BOSS PRESSURE 13: %d final-phase loadouts; failures=%d; peak=%d/160; warned phase beams=%d"%[Difficulty.ORDER.size()*Campaign.GALAXIES,failures,peak,warned])
 w.queue_free();await process_frame;quit(1 if failures else 0)
