extends SceneTree
const Model=preload("res://tools/flow_economy.gd")
func _initialize():call_deferred("audit")
func buy(s):
 s.repair();s.recharge()
 while s.upgrade_weapon():pass
 while s.upgrade_speed():pass
 while s.upgrade_missile():pass
 while s.upgrade_side():pass
 while s.upgrade_reactor():pass
 while s.upgrade_shield():pass
 while s.upgrade_magnet():pass
func audit():
 var w=FlightWorld.new();root.add_child(w);w.set_physics_process(false);w.set_process(false)
 var model=Model.new();model.calibrate(self)
 for difficulty in Difficulty.ORDER:
  var s=RunState.create("ravager",{},difficulty)
  for progress in 100:
   s.galaxy=progress/10;s.stage=progress%10;s.cleared_stages=progress
   if s.stage==0 and s.galaxy>0:
    s.equip_ship(Campaign.reward_id(s.galaxy-1));s.weapon_id="hybrid";s.load_weapon()
   if progress in [0,40,90,99]:
    for kind in ["rock","drone","carrier"]:
     s.route=0;s.route_time=0;w.begin(s);w.entities.clear()
     w.spawn_timer=999;w.drone_timer=999;w.hazard_timer=999;w.player=Vector2(w.bounds().x*.60,w.bounds().y*.50)
     if kind=="rock":w.spawn_asteroid(w.bounds().x+100,{"r":47.0,"split":true,"y":w.player.y,"vy":0.0})
     else:
      w.spawn_drone(kind)
      w.entities[-1].base_y=w.player.y;w.entities[-1].p.y=w.player.y;w.entities[-1].cooldown=999;w.entities[-1].phase=0.0
     var e:Dictionary=w.entities[0];var hp=e.hp;var time_visible=0.0;var initial=0.0
     for frame in 270:
      if e.p.x<=w.bounds().x:time_visible+=1.0/60
      w.tick(1.0/60)
      if not is_equal_approx(e.hp,hp) and initial==0.0:initial=e.p.x-w.bounds().x
      if e.dead:break
     print(JSON.stringify({"g":s.galaxy+1,"s":s.stage+1,"difficulty":difficulty,"kind":kind,"power":s.level,"rate":s.speed_level,"hp":roundi(hp),"first_hit_x_from_edge":snappedf(initial,.1),"visible_until_end":snappedf(time_visible,.01),"dead":e.dead,"cargo":s.cargo}))
   for leg in 4:
    s.route=leg;s.route_time=0;w.begin(s);var e=model.estimate(w);Model.award(s,e);Model.apply_wear(s,e)
    if leg<3:buy(s)
   s.collect("ferrite",16*s.mineral_yield());s.collect("crystal",8*s.mineral_yield());s.collect("iridium",2*s.mineral_yield())
   if s.stage==9:s.collect("cobalt",3*s.mineral_yield())
 w.queue_free();await process_frame;quit()
