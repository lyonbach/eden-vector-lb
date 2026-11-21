extends SceneTree
var world
var failures:Array=[]
func _initialize():call_deferred("audit")
func quiet():
 world.spawn_timer=10000;world.drone_timer=10000;world.hazard_timer=10000;world.gate_timer=10000;world.mission.clear();world.invulnerable=10000
func weapon_case(id:String,galaxy:int,power:int,rate:int,distance:float)->Dictionary:
 var state=RunState.create(id);state.galaxy=galaxy;state.level=power;state.speed_level=rate;state.cleared_stages=galaxy*10
 world.begin(state);world.entities.clear();quiet()
 world.spawn_asteroid(world.player.x+distance,{"y":world.player.y,"r":100.0,"split":true});var target=world.entities[0];target.v=Vector2.ZERO;target.hp=100000000.0
 var damage=0.0;var peak=0
 for frame in 480:
  var before=float(target.hp);world.tick(1.0/60)
  if frame>=120:damage+=before-float(target.hp)
  peak=maxi(peak,world.shots.size());world.particles.clear();world.explosions.clear();world.floaters.clear()
 var gun=state.weapon_stats()
 return {"id":id,"g":galaxy+1,"power":power,"rate":rate,"range":distance,"dps":damage/6.0,"nominal":gun.damage*gun.rays/gun.interval,"peak_shots":peak,"guided_factor":SignatureArsenal.homing_efficiency(state)}
func weapons()->Dictionary:
 var rows=[];var worst=1.0;var peak=0
 for setting in [[0,0,1],[49,65,50],[99,119,99]]:
  for n in range(1,101):
   var best=0.0
   for distance in [450.0,800.0]:
    var power=Catalog.ship_spec("relic_%03d"%n).starting_level if setting[1]==0 else setting[1]
    var row=weapon_case("relic_%03d"%n,setting[0],power,setting[2],distance);rows.append(row);best=maxf(best,row.dps/maxf(1,row.nominal));peak=maxi(peak,int(row.peak_shots))
    if n%10==9 and setting[1]>=60 and row.guided_factor!=1.0:failures.append("Late guided penalty "+str(row))
   worst=minf(worst,best)
   if best<.55:failures.append("Weak emitter coverage %d G%d %.3f"%[n,setting[0]+1,best])
 if peak>200:failures.append("Projectile cap exceeded")
 return {"method":"600 live 60 Hz firing cases: all100 cores, fresh/mid/final research, two ranges, 2s warmup and 6s measurement; no enemy return fire","cases":rows.size(),"worst_best_range_output":worst,"peak_shots":peak,"rows":rows}
func pressure()->Dictionary:
 var rows=[]
 for setting in [[0,0,1],[49,65,50],[99,119,99]]:
  for mode in Difficulty.ORDER:
   for seed in [17813,91441]:
    var state=RunState.create("relic_099",{},mode);state.galaxy=setting[0];state.level=state.ship().starting_level if setting[1]==0 else setting[1];state.speed_level=setting[2];state.cleared_stages=setting[0]*10;state.reactor_level=setting[0]*2
    world.begin(state);world.rng.seed=seed;world.mission.clear();world.gate_timer=10000;world.hazard_timer=10000
    var seconds=0.0;var peak_entities=0;var peak_shots=0
    for frame in 1440:
     if not world.active:break
     var rect=ViewportLayout.flight_rect(root);world.player=Vector2(rect.position.x+rect.size.x*.30,rect.get_center().y+sin(frame/60.0*.8)*rect.size.y*.22)
     world.tick(1.0/60);seconds+=1.0/60;peak_entities=maxi(peak_entities,world.entities.size());peak_shots=maxi(peak_shots,world.enemy_shots.size());world.particles.clear();world.explosions.clear();world.floaters.clear()
    rows.append({"mode":mode,"g":setting[0]+1,"power":state.level,"seed":seed,"seconds_alive":seconds,"kills":state.kills,"hits":state.stage_damage,"hull":state.hull,"ore":state.mined,"peak_entities":peak_entities,"peak_enemy_shots":peak_shots})
    if peak_entities>42 or peak_shots>160:failures.append("Encounter budget exceeded "+mode)
 return {"method":"48 live24s pressure samples, same scripted weave and two seeds; advanced guided hull fresh/mid/final, actual incoming damage and death; not human piloting","cases":rows.size(),"rows":rows}
func envelope()->Dictionary:
 var rows=[]
 for mode in Difficulty.ORDER:
  var low=INF;var high=0.0
  for progress in 1000:
   var r=RunState.create("kestrel" if progress<10 else "relic_%03d"%(progress/10),{},mode);r.galaxy=progress/10;r.stage=progress%10;r.cleared_stages=progress;r.weapon_id="pulse";r.level=Armory.unlocked_tier(progress);r.speed_level=Armory.unlocked_tier(progress,true);r.reactor_level=progress/5
   var gun=r.weapon_stats();var nominal=gun.damage*gun.rays/gun.interval
   var seconds=Campaign.boss_health(r.galaxy,r.stage)*Difficulty.boss_multiplier(r)/nominal;low=minf(low,seconds);high=maxf(high,seconds)
   if seconds>125 or not is_finite(seconds):failures.append("Boss sponge envelope "+mode+str(progress))
  rows.append({"mode":mode,"min_nominal_boss_seconds":low,"max_nominal_boss_seconds":high})
 return {"method":"8000 fixed research-cap loadout projections, no aim/dodging/economy/armor losses; theoretical lower-bound boss TTK, not a playthrough","rows":rows}
func audit():
 world=FlightWorld.new();root.add_child(world);world.set_process(false);world.set_physics_process(false)
 var args=OS.get_cmdline_user_args();var data={}
 if args.has("--weapons"):data=weapons()
 elif args.has("--pressure"):data=pressure()
 else:data=envelope()
 data.failures=failures
 var name="weapons" if args.has("--weapons") else "pressure" if args.has("--pressure") else "envelope"
 var dir=ProjectSettings.globalize_path("res://../artifacts/revision185");DirAccess.make_dir_recursive_absolute(dir);var f=FileAccess.open(dir.path_join(name+".json"),FileAccess.WRITE);f.store_string(JSON.stringify(data,"  "));f.close()
 data.erase("rows");print("ENDGAME185 ",name," ",JSON.stringify(data))
 world.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();await process_frame;quit(1 if not failures.is_empty() else 0)
