extends SceneTree
const Model=preload("res://tools/flow_economy.gd")
func _initialize():call_deferred("audit")
func audit():
 var w=FlightWorld.new();root.add_child(w);w.set_physics_process(false);w.set_process(false)
 var model=Model.new();model.calibrate(self)
 var rows=[]
 for g in [0,2,3,4,49,99]:
  for leg in [0,1,2]:
   var measured=Catalog.inventory();var estimate={};var destruction=.55
   for trial in 32:
    var s=RunState.create();s.galaxy=g;s.stage=4;s.route=leg;s.cleared_stages=g*10+4;s.level=20 if g<5 else 90
    w.begin(s);w.rng.seed+=trial*7919;w.special_delay=10000;w.invulnerable=10000;w.fire_timer=10000;w.side_timer=10000;w.missile_timer=10000;w.gate_timer=10000;w.hazard_timer=10000
    if not w.mission.is_empty():w.mission.done=true
    estimate=model.estimate(w)
    destruction=minf(.55,Model.potential(s)*.9/(EncounterRates.asteroid_health(s,45)/EncounterRates.asteroids(s)))
    var random=RandomNumberGenerator.new();random.seed=Campaign.encounter_seed(g,4,leg)+trial*101
    for frame in 1100:
     if not w.active:break
     for e in w.entities:
      e.cooldown=10000
      if not e.dead and not e.get("sampled",false) and e.p.x<=w.bounds().x+float(e.r):
       e.sampled=true
       if random.randf()<destruction:w.destroy(e,true)
     for ore in w.minerals:
      if not ore.dead:
       if random.randf()<.6:measured[ore.type]+=ore.value
       ore.dead=true
     w.tick(.1);w.particles.clear();w.explosions.clear();w.enemy_shots.clear()
   var actual={};var ratios={}
   for key in measured:
    actual[key]=float(measured[key])/32
    ratios[key]=actual[key]/maxf(.01,float(estimate.ore[key]))
   rows.append({"galaxy":g+1,"route":leg,"estimate":estimate.ore,"reference":actual,"ratio":ratios})
   print(JSON.stringify(rows[-1]))
 var f=FileAccess.open("res://../artifacts/flow13/loot-reference.json",FileAccess.WRITE);f.store_string(JSON.stringify(rows));f.close()
 w.queue_free();await process_frame;print("FLOW REFERENCE: 18 routes / 576 spawned-field simulations");quit()
