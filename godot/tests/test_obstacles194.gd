extends SceneTree
var passed=0
var failed=0
var w
func _initialize():call_deferred("tests")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func reset():
 w.begin(RunState.create());w.set_process(false);w.set_physics_process(false);w.entities.clear();w.hazards.clear();w.minerals.clear();w.shots.clear();w.enemy_shots.clear();w.missiles.clear()
 w.spawn_timer=999;w.drone_timer=999;w.hazard_timer=999;w.gate_timer=999;w.fire_timer=999;w.invulnerable=100
 w.player=Vector2(200,ViewportLayout.flight_rect(root).position.y+40)
func gate():
 w.hazards=[{"kind":"gate","rock_profile":0,"p":Vector2(650,w.bounds().y*.62),"gap":210.0,"v":Vector2.ZERO,"life":50.0,"age":0.0,"warning":0.0}]
 w.obstacles.refresh(w)
func projectile(at:Vector2,v:Vector2,kind:String="pulse")->Dictionary:
 return {"p":at,"previous":at,"v":v,"kind":kind,"width":4.0,"length":90.0,"life":2.0,"travel":0.0,"previous_travel":0.0,"damage":10.0,"remaining":10,"hits":[],"dead":false}
func test_second_passage():
 reset()
 w.run.stage=2
 w.gate_timer=FlightWorld.FIRST_GATE_DELAY
 for frame in 14*60:
  w.tick(1.0/60.0)
 check(w.gates_spawned==1 and w.entities.is_empty(),"The first early-campaign passage keeps its original encounter")
 for frame in 14*60:
  w.tick(1.0/60.0)
 var saved:Dictionary=w.snapshot()
 saved.erase("gates_spawned")
 w.restore(w.run,saved)
 w.active=true
 w.gate_timer=0.0
 w.tick(1.0/60.0)
 check(w.gates_spawned==2 and w.entities.size()==2,"A legacy save still gets the second passage's escort and small asteroid")
 if w.entities.size()!=2: return
 var escort:Dictionary=w.entities[0]
 var rock:Dictionary=w.entities[1]
 check(escort.kind=="drone" and rock.kind=="asteroid" and escort.p.x>w.bounds().x and rock.p.x>w.bounds().x,
  "Both threats approach from outside the screen")
 saved=w.snapshot()
 w.restore(w.run,saved)
 w.active=true
 escort=w.entities[0];rock=w.entities[1]
 var passage:Dictionary=w.hazards.back()
 w.run.route_time=w.run.route_spec().duration
 w.gate_timer=0.0;w.spawn_timer=0.0;w.drone_timer=0.0
 var next_id:int=w.next_id
 var escort_moves_smoothly:=true
 var frame:=0
 while passage.p.x>w.bounds().x-100 and frame<900:
  var before:Vector2=escort.p
  w.tick(1.0/60.0)
  escort_moves_smoothly=escort_moves_smoothly and before.distance_to(escort.p)<6.0
  frame+=1
 check(escort_moves_smoothly and escort.p.x<w.bounds().x and rock.p.x<w.bounds().x,
  "The escort and rock come into view with the second passage, and the escort follows its lane smoothly")
 check(w.gates_spawned==2 and w.next_id==next_id,"The saved escort arrives without spawning a new wave during cleanup")

func tests():
 w=FlightWorld.new();root.add_child(w);reset();gate()
 var y=w.player.y
 var block=w.obstacles.trace(Vector2(300,y),Vector2(1000,y),4)
 check(not block.is_empty() and block.t>.3 and block.t<.5,"Fast ray hits the near wall surface, not only its endpoint")
 check(w.obstacles.trace(Vector2(300,w.hazards[0].p.y),Vector2(1000,w.hazards[0].p.y),20).is_empty(),"The visible opening remains navigable")
 check(not w.obstacles.trace(Vector2(650,y),Vector2(651,y),2).is_empty(),"A projectile spawned inside stone cannot escape")
 for kind in ["pulse","laser","plasma","magma","microwave"]:
  reset();gate();var front;var behind
  w.spawn_drone("drone");front=w.entities.back();front.p=Vector2(450,y);front.base_y=y;front.phase=0;front.cooldown=999;front.hp=1000;front.max_hp=1000
  w.spawn_drone("drone");behind=w.entities.back();behind.p=Vector2(950,y);behind.base_y=y;behind.phase=0;behind.cooldown=999;behind.hp=1000;behind.max_hp=1000
  w.shots.append(projectile(Vector2(300,y),Vector2(4000,0),kind));w.tick(.2)
  check(front.hp<1000,"A target before the obstacle still takes "+kind+" damage")
  check(behind.hp==1000,"Piercing "+kind+" cannot damage a target beyond stone")
  check(w.shots.is_empty(),kind+" terminates at the solid wall")
 reset();gate();var original=w.run.hull+w.run.shield
 w.enemy_shots.append({"p":Vector2(950,y),"v":Vector2(-4000,0),"r":5.0,"damage":20.0,"life":5.0,"dead":false});w.invulnerable=0;w.tick(.2)
 check(w.enemy_shots.is_empty() and is_equal_approx(w.run.hull+w.run.shield,original),"The same wall shields the player from enemy bullets")
 reset();gate();w.spawn_drone("drone");var target=w.entities.back();target.p=Vector2(950,y);target.base_y=y;target.phase=0;target.hp=1000;target.max_hp=1000;target.cooldown=999
 w.run.missile_level=1;w.missile_timer=999;w.missiles.append({"p":Vector2(600,y),"angle":0.0,"target":target.id,"life":6.0,"dead":false,"trail":[]});w.tick(.2)
 check(w.missiles.is_empty() and target.hp==1000,"Guided missile detonates on the near wall without hitting behind it")
 for biome in 6:
  for cave in [false,true]:
   reset();w.run.exploration.activity={"type":"cave" if cave else "surface","seed":17813+biome*73,"biome":biome,"duration":124.0,"min_duration":90.0};w.setup_mission();w.obstacles.refresh(w)
   for x in [250.0,500.0,850.0,1100.0]:
    var gap=w.obstacles.channel(x,5);var start=Vector2(x,gap.y-80)
    check(not w.obstacles.trace(start,Vector2(x,gap.y+150),4).is_empty(),"Swept shot stops at biome floor "+str(biome)+str(cave))
    if cave:check(not w.obstacles.trace(Vector2(x,gap.x+80),Vector2(x,gap.x-150),4).is_empty(),"Swept shot stops at cave ceiling")
   w.shots.append(projectile(Vector2(600,w.obstacles.channel(600,5).y-45),Vector2(0,5000)));w.tick(.05)
   check(w.shots.is_empty(),"Real projectile tick respects expedition floor "+str(biome)+str(cave))
 reset();gate();w.loot(Vector2(500,y),"ferrite",2,false);w.minerals[0].p=Vector2(500,y);w.minerals[0].v=Vector2(8000,0);w.tick(.05)
 check(not w.minerals.is_empty() and w.minerals[0].p.x<690,"Fast mineral drift cannot tunnel through a thin wall")
 var snapshot=w.snapshot();w.hazards.clear();w.obstacles.refresh(w);w.restore(w.run,snapshot)
 check(not w.obstacles.trace(Vector2(300,y),Vector2(1000,y),4).is_empty(),"Restoring an existing save rebuilds obstacle geometry before first drawing")
 for seed in range(1,13):
  reset();w.hazards=[{"kind":"gate","rock_profile":2,"rock_seed":seed,"p":Vector2(650,w.bounds().y*.5),"gap":190.0,"v":Vector2(-145,0),"life":50.0,"age":seed*.3,"warning":0.0}];w.obstacles.refresh(w)
  for x in [250.0,500.0,650.0,850.0,1100.0]:
   for radius in [16.0,42.0,65.0]:
    var safe=w.obstacles.fit(Vector2(x,90),radius)
    check(w.obstacles.trace(safe,safe,radius-.5).is_empty(),"Loose body stays outside actual giant asteroid contour")
 reset();gate();w.loot(Vector2(650,40),"ferrite",3,false);var cargo=w.run.cargo.duplicate();w.spawn_drone("drone");var enemy=w.entities.back();enemy.p=Vector2(720,40);enemy.base_y=40;enemy.cooldown=999
 for frame in 90:
  w.tick(1.0/60.0)
  for ore in w.minerals:check(w.obstacles.trace(ore.p,ore.p,18).is_empty(),"Minerals never disappear inside stone during motion")
  if not enemy.dead:check(w.obstacles.trace(enemy.p,enemy.p,enemy.r).is_empty(),"Enemy motion stays outside the rocks")
 check(w.run.cargo==cargo,"Obstacle avoidance neither awards nor confiscates minerals")
 test_second_passage()
 w.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();print("OBSTACLES194: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
