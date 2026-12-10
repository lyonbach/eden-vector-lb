extends SceneTree
# Economic stress audit: real drop samples and paid state APIs, not F6 awards.
# Attrition and aiming are explicit model inputs; separate physics trials test combat.
class QuietWorld extends FlightWorld:
 func rock_blast(_e:Dictionary,_scale:float=1.0)->void:pass
 func burst(_p:Vector2,_c:Color,_n:int=18,_speed:float=180.0)->void:pass
 func explosion(_p:Vector2,_r:float,_heavy:bool=false,_effect:String="")->void:pass
var w
var rocks=[]
const ORE_SAMPLE_GALAXIES = [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,19,23,27,32]
var enemy_bags={}
var snapshots=[]
const STYLES=[
 {"id":"casual","pickup":.40,"kill":.36,"aim":.55,"wear":.14,"boss_wear":.24,"explore":.35,"success":.48,"reserve":.10},
 {"id":"regular","pickup":.60,"kill":.56,"aim":.72,"wear":.065,"boss_wear":.13,"explore":.60,"success":.68,"reserve":.12},
 {"id":"adept","pickup":.78,"kill":.76,"aim":.90,"wear":.025,"boss_wear":.06,"explore":.85,"success":.88,"reserve":.14}]
const BUILDS=[["kestrel","pulse",false],["aegis","laser",false],["ravager","plasma",false],["ravager","magma",false],["kestrel","microwave",false],["kestrel","pulse",true]]
func _initialize():call_deferred("audit")
func clear():
 w.entities.clear();w.minerals.clear();w.shots.clear();w.missiles.clear();w.particles.clear();w.explosions.clear();w.mission.clear();w.defeated_boss.clear();w.escape_actor.clear();w.boss_spawned=false
func bag()->Array:
 var values=[0,0,0,0]
 for ore in w.minerals:values[["ferrite","crystal","iridium","cobalt"].find(ore.type)]+=int(ore.value)/w.run.mineral_yield()
 return values
func calibrate():
 for g in ORE_SAMPLE_GALAXIES:
  var s=RunState.create();s.galaxy=g;s.stage=4;w.begin(s);w.special_delay=100000;var pool=[]
  for i in 2048:
   clear();w.spawn_asteroid(900);var parent=w.entities.back();var radius=parent.r;w.destroy(parent,true)
   for e in w.entities.duplicate():
    if not e.dead:w.destroy(e,false)
   pool.append({"r":radius,"ore":bag()})
  rocks.append(pool)
 for kind in ["tutorial","normal","carrier"]:
  var s=RunState.create();s.stage=2 if kind=="tutorial" else 4;w.begin(s);var pool=[]
  for i in 1024:
   clear();w.spawn_drone("carrier" if kind=="carrier" else "drone");w.destroy(w.entities.back(),false);pool.append(bag())
  enemy_bags[kind]=pool
 print("CALIBRATED40960 real asteroid destructions+splits and3072 enemy payouts")
func can_spend(s,cost:Dictionary,style:Dictionary)->bool:
 if cost.is_empty():return false
 var reserve=ceili(s.max_hull()*float(style.reserve)*.6)
 return s.affordable(cost) and s.cargo.ferrite-cost.get("ferrite",0)>=reserve
func service(s,style:Dictionary)->Dictionary:
 var before=s.cargo.duplicate();var repairs=0;var upgrades=0;var missing=Catalog.inventory()
 if s.hull<s.max_hull() and not s.repair():repairs=1
 s.recharge()
 for cycle in 7:
  var purchased=0
  for action in ["weapon","speed","refit","shield","reactor","engine","missile","side","magnet","signature"]:
   var cost=s.call(action+"_cost") if action!="weapon" else s.weapon_cost()
   var lock = "" if action in ["reactor","refit"] else str(s.call({"weapon":"upgrade_lock"}.get(action,action+"_lock")))
   var open = not cost.is_empty() and lock.is_empty()
   if action=="reactor": open = open and s.reactor_level < s.reactor_limit()
   if action=="refit": open = open and s.hull_refit < s.refit_limit()
   if cycle==0 and open:
    for key in cost:
     if s.cargo[key] < cost[key]:missing[key]+=1
   if can_spend(s,cost,style) and s.call("upgrade_"+action):purchased+=1;upgrades+=1
  if not s.mod_active() and can_spend(s,Scenario.mod_cost(s.weapon_id),style):
   if s.toggle_mod():purchased+=1;upgrades+=1
  for gear in ExpeditionLog.GEARS:
   if can_spend(s,ExpeditionLog.gear_cost(s,gear),style) and ExpeditionLog.upgrade_gear(s,gear):purchased+=1;upgrades+=1
  if purchased==0:break
 return {"missing":missing,"upgrades":upgrades,"repair_shortfall":repairs,"spent":{ "ferrite":before.ferrite-s.cargo.ferrite,"crystal":before.crystal-s.cargo.crystal,"iridium":before.iridium-s.cargo.iridium,"cobalt":before.cobalt-s.cargo.cobalt}}
func power(s)->float:
 w.run=s;clear();w.fire_weapon();var damage=0.0
 for shot in w.shots:damage+=float(shot.damage)
 var value=damage/maxf(.01,s.weapon_stats().interval)
 w.shots.clear()
 if s.side_level>0:
  w.fire_side_weapons()
  for shot in w.shots:value+=float(shot.damage)/s.side_weapon().intervals[s.side_level-1]*.18
 if s.missile_level>0:value+=s.missile_stats().damage*s.missile_stats().count*s.damage_power()/s.missile_stats().interval*.85
 return maxf(1,value)
func award_bag(s,values:Array,pickup:float,random:RandomNumberGenerator,multiplier:int=1):
 for i in 4:
  var count=int(values[i])*s.mineral_yield()*multiplier
  for unit in count:
   if random.randf()<pickup:s.collect(["ferrite","crystal","iridium","cobalt"][i],1)
func roll_count(random:RandomNumberGenerator,n:int,p:float)->int:
 return clampi(roundi(random.randfn(n*p,sqrt(maxf(.01,n*p*(1-p))))),0,n)
func enemies(s,random:RandomNumberGenerator,count:int,kill:float,pickup:float):
 var pool=Scenario.enemy_pool(s.galaxy,s.stage)
 if CosmicRegions.dyson(s.galaxy):pool=CosmicRegions.wave(s)
 elif Scenario.region(s.galaxy)=="swarm":pool=["manta","leech"]
 elif Scenario.region(s.galaxy)=="cartel":pool=["scavenger","interceptor"]
 for i in roll_count(random,count,kill):
  var kind=pool[random.randi_range(0,pool.size()-1)]
  if s.route==1 and Scenario.mission(s.galaxy,s.stage)=="siege" and random.randf()<.65:kind="carrier"
  var category="tutorial" if s.galaxy==0 and s.stage<4 else "carrier" if kind=="carrier" else "normal"
  award_bag(s,enemy_bags[category][random.randi_range(0,1023)],pickup,random)
func wear(s,style:Dictionary,random:RandomNumberGenerator,boss:bool=false,optional:bool=false)->bool:
 var mean=float(style.boss_wear if boss else style.wear)*(1.6 if optional else 1.0)
 var amount=maxf(0,random.randfn(mean,mean*.35))*s.max_hull()
 var shield=s.shield;s.shield=0;var died=s.take_damage(amount);s.shield=shield*.70
 return died
func simulate(build:Array,mode:String,style:Dictionary,seed:int)->Dictionary:
 var s=RunState.create(build[0],{},mode);var random=RandomNumberGenerator.new();random.seed=seed
 var missing=Catalog.inventory();var income=Catalog.inventory();var total_spent=Catalog.inventory();var shortfalls=0;var shops=0;var capped=0;var purchases=0;var last_purchase=0;var dry=0;var max_boss=0.0;var blocked=0;var result="complete";var records=[];var visits=0
 for progress in 1000:
  s.galaxy=progress/10;s.stage=progress%10;s.cleared_stages=progress;ExpeditionLog.arrive(s)
  if s.stage==0 and build[2] and s.galaxy>0:s.equip_ship(Campaign.reward_id(s.galaxy-1))
  var stage_before=s.cargo.duplicate()
  for leg in 4:
   s.route=leg;s.route_time=0;w.run=s
   var dps=power(s);var duration=float(s.route_spec().duration);var boss_seconds=0.0;var pickup=minf(.94,style.pickup+s.magnet_level*.012)
   var interval=EncounterRates.asteroids(s)
   var kill=minf(style.kill,dps*style.aim/maxf(1,EncounterRates.asteroid_health(s,45)/interval))
   if leg==3:
    boss_seconds=Campaign.boss_health(s.galaxy,s.stage)*Difficulty.boss_multiplier(s)/maxf(1,dps*style.aim)
    max_boss=maxf(max_boss,boss_seconds)
    if boss_seconds>180:blocked+=1
   var spawns=5;var t=1.0
   while t<duration:spawns+=1;t+=interval
   var giant_scheduled=EncounterRates.motherlode_time(s)>=0
   if giant_scheduled:spawns=maxi(0,spawns-1)
   var ore_sample = s.galaxy if s.galaxy < 16 else mini(19,16+(s.galaxy-16)/4)
   var pool=rocks[ore_sample];var multiplier=2 if leg==1 and Scenario.mission(s.galaxy,s.stage)=="ore" else 1
   for i in roll_count(random,spawns,kill):award_bag(s,pool[random.randi_range(0,pool.size()-1)].ore,pickup,random,multiplier)
   var drone_interval=EncounterRates.drones(s);var waves=0;t=3.0 if Difficulty.rank(s)>0 else 22.0 if progress==0 and leg==0 else 7.0
   while t<duration:waves+=1;t+=drone_interval
   enemies(s,random,waves*EncounterRates.wave_size(s),kill,pickup)
   if leg==3 and (s.galaxy>0 or s.stage>=4 or Difficulty.rank(s)>0):enemies(s,random,mini(30,floori(boss_seconds/(10.0/float(Difficulty.rules(mode).get("drones",1.0))))),kill*.35,pickup)
   if giant_scheduled and random.randf()<minf(kill,dps*4.0/maxf(1,EncounterRates.asteroid_health(s,112)*3.4)):
    var values=[0,0,0,0];values[["ferrite","crystal","iridium","cobalt"].find(Economy.ore_type(s,random))]=10;award_bag(s,values,pickup,random,multiplier)
   if leg==1 and Scenario.mission(s.galaxy,s.stage) in ["rescue","relay","escort"] and random.randf()<style.success:
    s.collect("ferrite",12*s.mineral_yield());s.collect("crystal",8*s.mineral_yield())
   if wear(s,style,random,leg==3):result="hull_lost";break
   if leg<3:
    if progress==0 and leg==0:
     while s.weapon_id!=build[1]:s.switch_weapon()
    Economy.award_maintenance_resupply(s)
    shops+=1
    var done=service(s,style);purchases+=done.upgrades;shortfalls+=done.repair_shortfall
    for key in total_spent:total_spent[key]+=done.spent[key];missing[key]+=done.missing[key]
    if done.upgrades>0:last_purchase=shops
    dry=maxi(dry,shops-last_purchase)
    if s.level>=Armory.unlocked_tier(s.total_progress()) and s.speed_level>=Armory.unlocked_tier(s.total_progress(),true):capped+=1
   if leg==1:
    s.route=2
    var offer=ExpeditionLog.offer(s)
    if not offer.is_empty() and random.randf()<style.explore:
     ExpeditionLog.start(s,offer)
     for i in roll_count(random,6,kill):award_bag(s,enemy_bags.normal[random.randi_range(0,1023)],pickup,random)
     var success=random.randf()<style.success;ExpeditionLog.finish(s,success);visits+=1
     if wear(s,style,random,false,true):result="hull_lost";break
     shops+=1;var optional_service=service(s,style);purchases+=optional_service.upgrades;shortfalls+=optional_service.repair_shortfall
     if optional_service.upgrades>0:last_purchase=shops
     dry=maxi(dry,shops-last_purchase)
     if s.level>=Armory.unlocked_tier(s.total_progress()) and s.speed_level>=Armory.unlocked_tier(s.total_progress(),true):capped+=1
     for key in total_spent:total_spent[key]+=optional_service.spent[key];missing[key]+=optional_service.missing[key]
    if s.stage in [0,4,8] and random.randf()<style.explore*.5 and can_spend(s,s.aid_cost(),style):
     var key=ExpeditionLog.contract_key(s)
     if ExpeditionLog.reserve_contract(s):ExpeditionLog.finish_contract(s,key,random.randf()<style.success)
  if result!="complete":break
  s.cleared_stages=progress+1
  Economy.award_stage_salvage(s)
  if s.stage==9:s.award_credit()
  for key in income:income[key]+=s.cargo[key]-stage_before[key]
  if s.stage==9:
   var record={"galaxy":s.galaxy+1,"power":s.level,"speed":s.speed_level,"reactor":s.reactor_level,"refit":s.hull_refit,"shield":s.shield_level,"engine":s.engine_level,"ore":s.cargo.duplicate(),"boss_seconds_model":snappedf(max_boss,.1),"purchases":purchases,"cap_station_fraction":float(capped)/maxi(1,shops)}
   if s.galaxy in [0,4,9,24,49,74,99]:records.append(record)
   if style.id in ["regular","adept"] and build[0]=="kestrel" and build[1]=="pulse" and not build[2] and s.galaxy in [0,9,49,99]:
    snapshots.append({"galaxy":s.galaxy,"stage":s.stage,"run":s.serialize(),"build":build,"mode":mode,"style":style.id})
  if s.stage==9 and s.galaxy<99:
   if wear(s,style,random):result="hull_lost";break
   shops+=1;var arrival_service=service(s,style);purchases+=arrival_service.upgrades;shortfalls+=arrival_service.repair_shortfall
   for key in total_spent:total_spent[key]+=arrival_service.spent[key];missing[key]+=arrival_service.missing[key]
   if arrival_service.upgrades>0:last_purchase=shops
   dry=maxi(dry,shops-last_purchase)
   if s.level>=Armory.unlocked_tier(s.total_progress()) and s.speed_level>=Armory.unlocked_tier(s.total_progress(),true):capped+=1
 return {"missing":missing,"shops":shops,"difficulty":mode,"style":style.id,"start_ship":build[0],"weapon":build[1],"rotate":build[2],"result":result,"stages":s.cleared_stages,"purchases":purchases,"repair_shortfalls":shortfalls,"maximum_boss_seconds_model":max_boss,"boss_projections_above180":blocked,"cap_station_fraction":float(capped)/maxi(1,shops),"longest_no_upgrade_stations":dry,"optional_visits":visits,"ending_cargo":s.cargo,"ending_power":s.level,"ending_rate":s.speed_level,"checkpoints":records}
func audit():
 var args := OS.get_cmdline_user_args()
 var output_dir := args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://../artifacts/revision192")
 var seed := int(args[1]) if args.size() > 1 else 19200
 var builds := [BUILDS[0], BUILDS[1], BUILDS[5]] if "--short" in args else BUILDS
 DirAccess.make_dir_recursive_absolute(output_dir)
 var started=Time.get_ticks_msec();w=QuietWorld.new();root.add_child(w);w.set_process(false);w.set_physics_process(false);w.set_process_input(false);w.set_process_unhandled_input(false);calibrate();var rows=[];var i=0
 for mode in Difficulty.ORDER:
  for style in STYLES:
   for build in builds:
    var row=simulate(build,mode,style,seed+i*97);rows.append(row);i+=1
   print("CAMPAIGN AUDIT ",mode,"/",style.id," scenarios ",rows.size())
   var out=FileAccess.open(output_dir+"/economy-balance.json",FileAccess.WRITE);out.store_string(JSON.stringify({"method":"Seeded 100-galaxy economy trajectories with 40,960 asteroid and 3,072 enemy loot samples. Actual shop and repair APIs. Modeled aiming, collection and hull wear. Each run stops at its first hull loss.","seconds":(Time.get_ticks_msec()-started)/1000.0,"rows":rows},"  "));out.close()
 var out=FileAccess.open(output_dir+"/combat-snapshots.json",FileAccess.WRITE);out.store_string(JSON.stringify(snapshots));out.close()
 w.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();print("CAMPAIGN192 COMPLETE ",rows.size()," scenarios");quit()
