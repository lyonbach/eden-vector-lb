extends SceneTree
func _initialize():call_deferred("audit")
func audit():
 var world=FlightWorld.new();root.add_child(world);world.set_physics_process(false);world.set_process(false)
 var results=[]
 for ship in ["kestrel","aegis","ravager","relic_099"]:
  for weapon in (["hybrid"] if ship.begins_with("relic") else ["pulse","laser","magma","plasma","microwave"]):
   var s=RunState.create(ship);s.galaxy=99;s.stage=9;s.route=3;s.cleared_stages=999;s.weapon_id=weapon;s.level=120;s.speed_level=100;s.reactor_level=s.reactor_limit();s.side_level=3;s.side_id="plasma";s.missile_level=3;s.weapon_mods[s.weapon_key()]=true
   if ship.begins_with("relic"):s.signature_bank[ship]=3
   world.begin(s);world.entities.clear();world.spawn_boss();world.get_boss().p=Vector2(world.bounds().x-270,world.bounds().y*.5);world.get_boss().age=4
   world.invulnerable=10000;world.spawn_timer=10000;world.drone_timer=10000;world.gate_timer=10000;world.hazard_timer=10000
   var time=0.0
   while not world.get_boss().is_empty() and time<150:
    world.player.y=world.get_boss().p.y;world.velocity=Vector2.ZERO;world.tick(1.0/60);world.tick_effects(1.0/60);time+=1.0/60
   var row={"ship":ship,"weapon":weapon,"seconds":snappedf(time,.1),"health":Campaign.boss_health(99,9)};results.append(row);print(JSON.stringify(row))
 var dir="res://../artifacts/boss-1.3";DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir));var f=FileAccess.open(dir+"/results.json",FileAccess.WRITE);f.store_string(JSON.stringify(results));f.close()
 world.queue_free();await process_frame;quit()
