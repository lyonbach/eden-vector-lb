extends SceneTree
var world
var rows:Array=[]
func _initialize():call_deferred("audit")
func scenario(id:String,galaxy:int,level:int,waves:bool)->Dictionary:
 var state=RunState.create(id);state.galaxy=galaxy;state.stage=0;state.level=level;state.speed_level=maxi(1,level/2);state.cleared_stages=galaxy*10
 world.begin(state);world.entities.clear();world.spawn_timer=10000;world.drone_timer=10000;world.hazard_timer=10000;world.gate_timer=10000;world.invulnerable=10000;world.run.route_time=0
 world.mission.clear();var received=0.0;var peak=0;var killed=0
 if not waves:
  world.spawn_asteroid(700,{"y":world.player.y,"r":100.0,"split":true});world.entities[0].v=Vector2.ZERO;world.entities[0].hp=100000000.0
 for step in 1200:
  if waves and step%150==0:
   for n in 3:
    world.spawn_asteroid(920+n*50,{"y":world.bounds().y*(.32+n*.18),"r":32.0,"split":true});var e=world.entities.back();e.v=Vector2(-95,0);e.dead=false
  if waves:world.player.y=world.bounds().y*(.5+sin(step/60.0*.9)*.17)
  var before=0.0
  if not waves:before=world.entities[0].hp
  world.tick(1.0/60)
  if not waves:received+=before-world.entities[0].hp
  peak=maxi(peak,world.shots.size());world.particles.clear();world.explosions.clear();world.floaters.clear()
 var stats=state.weapon_stats()
 return {"id":id,"galaxy":galaxy+1,"power":level,"waves":waves,"dps":received/20.0,"kills":state.kills,"cargo":state.cargo.duplicate(),"peak_shots":peak,"nominal":stats.damage*stats.rays/stats.interval}
func audit():
 world=FlightWorld.new();root.add_child(world);world.set_process(false);world.set_physics_process(false)
 for settings in [[0,1],[4,10],[19,30],[49,65]]:
  for n in range(1,11):
   for waves in [false,true]:rows.append(scenario("relic_%03d"%n,settings[0],settings[1],waves))
 var path="res://../artifacts/revision184/homing-"+("after" if OS.get_cmdline_user_args().has("--after") else "before")+".json"
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
 var file=FileAccess.open(path,FileAccess.WRITE);file.store_string(JSON.stringify(rows));file.close();print("HOMING AUDIT: ",rows.size()," live20s cases -> ",path)
 world.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();quit()
