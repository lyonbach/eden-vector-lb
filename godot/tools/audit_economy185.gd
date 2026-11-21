extends SceneTree
const Model=preload("res://tools/flow_economy.gd")
var world
var model=Model.new()
func _initialize():call_deferred("audit")
func service(s):
 s.repair();s.recharge()
 while s.upgrade_weapon():pass
 while s.upgrade_speed():pass
 while s.upgrade_missile():pass
 while s.upgrade_side():pass
 while s.upgrade_reactor():pass
 while s.upgrade_shield():pass
 while s.upgrade_magnet():pass
func scenario(id:String,mode:String)->Dictionary:
 var s=RunState.create(id,{},mode);var shortfalls=0;var deaths=0;var high=0.0;var checkpoints=[]
 for progress in 1000:
  s.galaxy=progress/10;s.stage=progress%10;s.cleared_stages=progress;s.route=0
  for leg in 4:
   s.route=leg;s.route_time=0;world.begin(s);var estimate=model.estimate(world);high=maxf(high,float(estimate.boss_seconds));Model.award(s,estimate)
   if Model.apply_wear(s,estimate):
    deaths+=1;s.hull=s.max_hull();s.shield=s.max_shield()
   if leg<3:
    if s.hull<s.max_hull() and not s.affordable(s.repair_cost()):shortfalls+=1
    service(s)
  # Exactly the real stage rewards; optional missions/rare bonuses omitted.
  s.collect("ferrite",16*s.mineral_yield());s.collect("crystal",8*s.mineral_yield());s.collect("iridium",2*s.mineral_yield())
  if s.stage==9:s.collect("cobalt",3*s.mineral_yield())
  if progress in [9,49,99,499,999]:checkpoints.append({"stage":progress+1,"power":s.level,"rate":s.speed_level,"ore":s.cargo.duplicate(),"repair_shortfalls":shortfalls,"modeled_losses":deaths})
 return {"ship":id,"mode":mode,"stages_projected":1000,"max_boss_projection_seconds":high,"repair_shortfalls":shortfalls,"modeled_losses":deaths,"checkpoints":checkpoints}
func audit():
 world=FlightWorld.new();root.add_child(world);world.set_process(false);world.set_physics_process(false);model.calibrate(self)
 var rows=[]
 for mode in Difficulty.ORDER:
  for id in ["kestrel","relic_099"]:rows.append(scenario(id,mode))
 var dir=ProjectSettings.globalize_path("res://../artifacts/revision185");DirAccess.make_dir_recursive_absolute(dir);var f=FileAccess.open(dir.path_join("economy.json"),FileAccess.WRITE)
 f.store_string(JSON.stringify({"method":"16000-stage economic projection; shared4096 actual rock-drop samples; F6 destruction<=55%, pickup60%, fixed hull wear and repair-first purchases. Losses are recorded then reset to keep tracing later affordability; not a survivability claim or full gameplay test. No optional mission/rare rewards; no fleet switching.","rows":rows},"  "));f.close()
 print("ECONOMY185: 16 scenarios, 16000 projected stages; details in artifacts/revision185/economy.json")
 world.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();await process_frame;quit()
