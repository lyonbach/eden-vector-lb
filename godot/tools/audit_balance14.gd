extends SceneTree
const Model=preload("res://tools/flow_economy.gd")
func _initialize():call_deferred("audit")
func upgrade(s,policy:String):
 s.repair();s.recharge()
 if policy=="guard":
  while s.upgrade_shield():pass
  while s.upgrade_engine():pass
 while s.upgrade_weapon():pass
 while s.upgrade_speed():pass
 while s.upgrade_missile():pass
 while s.upgrade_side():pass
 while s.upgrade_magnet():pass
 while s.upgrade_shield():pass
 while s.upgrade_engine():pass
 while s.upgrade_reactor():pass
 s.upgrade_refit()
func audit():
 var w=FlightWorld.new();root.add_child(w);w.set_physics_process(false);w.set_process(false)
 var model=Model.new();model.calibrate(self)
 if not OS.get_cmdline_user_args().is_empty():model.pickup_fraction=float(OS.get_cmdline_user_args()[0])
 var results=[]
 for mode in Difficulty.ORDER:
  for build in [["kestrel","pulse"],["aegis","laser"],["ravager","plasma"],["ravager","magma"],["kestrel","microwave"]]:
   var ship=build[0]
   for keep in [true,false]:
    for policy in ["balanced","guard"]:
     var s=RunState.create(ship,{},mode);s.weapon_id=build[1];var stop="complete";var shortfalls=0;var visits=0;var max_boss=0.0;var checkpoints=[]
     for progress in 1000:
      s.galaxy=progress/10;s.stage=progress%10;s.cleared_stages=progress
      if s.stage==0 and not keep and s.galaxy>0:s.equip_ship(Campaign.reward_id(s.galaxy-1));s.weapon_id="hybrid";s.load_weapon()
      for leg in 4:
       s.route=leg;s.route_time=0;w.begin(s)
       var estimate=model.estimate(w);max_boss=maxf(max_boss,estimate.boss_seconds)
       if estimate.blocked:stop="underpowered";break
       Model.award(s,estimate)
       if Model.apply_wear(s,estimate):stop="hull_lost";break
       if leg==1 and w.mission.get("type","") in ["rescue","relay","escort"] and Model.outcome(s,"mission"):w.complete_mission()
       if leg<3:
        if s.hull<s.max_hull() and not s.repair():shortfalls+=1
        upgrade(s,policy)
       if leg==1:
        s.route=2;var offer=ExpeditionLog.offer(s)
        if not offer.is_empty() and (s.stage in [4] or (s.galaxy%5==4 and s.stage in [3,6])):
         ExpeditionLog.start(s,offer);w.begin(s);var side=model.estimate(w);Model.award(s,side)
         if Model.apply_wear(s,side):stop="hull_lost";break
         ExpeditionLog.finish(s,side.success);visits+=1;upgrade(s,policy)
      if stop!="complete":break
      s.collect("ferrite",16*s.mineral_yield());s.collect("crystal",8*s.mineral_yield());s.collect("iridium",2*s.mineral_yield())
      if s.stage==9:s.collect("cobalt",3*s.mineral_yield())
      if s.stage==9 and s.galaxy<99:
       s.hull=maxf(0,s.hull-s.max_hull()*.04*Difficulty.rules(mode).damage)
       if not s.repair():shortfalls+=1
      if s.stage==9 and s.galaxy in [0,9,24,49,74,99]:checkpoints.append({"galaxy":s.galaxy+1,"reactor":s.reactor_level,"iridium":s.cargo.iridium,"cobalt":s.cargo.cobalt,"power":s.level,"speed":s.speed_level,"ferrite":s.cargo.ferrite,"crystal":s.cargo.crystal,"hull":snappedf(s.hull,1)})
     var row={"pickup_fraction":model.pickup_fraction,"difficulty":mode,"weapon":build[1],"ship":ship,"fleet":"original" if keep else "rewards","reactor":s.reactor_level,"refit":s.hull_refit,"shield":s.shield_level,"iridium":s.cargo.iridium,"policy":policy,"result":stop,"galaxy":s.galaxy+1,"stage":s.stage+1,"repair_shortfalls":shortfalls,"optional_visits":visits,"max_boss_model":snappedf(max_boss,.1),"checkpoints":checkpoints}
     results.append(row);print(JSON.stringify(row))
 var dir="res://../artifacts/revision14";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir));var f=FileAccess.open(dir+"/economy-%02d.json"%roundi(model.pickup_fraction*100),FileAccess.WRITE);f.store_string(JSON.stringify({"method":"average skipped ordinary loot, paid greedy upgrades/repair, modeled wear; no piloting or human retention simulation","samples":model.mean_drop,"scenarios":results}));f.close()
 print("FLOW ECONOMY AUDIT: %d scenarios"%results.size());w.queue_free();await process_frame;quit()
