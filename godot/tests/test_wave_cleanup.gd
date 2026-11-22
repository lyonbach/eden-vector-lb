extends SceneTree
var passed=0
var failed=0
func check(ok: bool, title: String) -> void:
	if ok: passed+=1; print("PASS ",title)
	else: failed+=1; push_error("FAIL "+title)
func _initialize() -> void: call_deferred("tests")
func quiet(w) -> void:
	# This suite isolates hostile cleanup; bounded salvage is tested in test_salvage195.
	w.salvage_left=0
	w.entities.clear(); w.enemy_shots.clear(); w.hazards.clear(); w.shots.clear(); w.missiles.clear(); w.minerals.clear()
	w.fire_timer=1000; w.spawn_timer=1000; w.drone_timer=1000; w.hazard_timer=1000; w.gate_timer=1000; w.invulnerable=1000
func rock(w, at: Vector2, radius: float=30) -> Dictionary:
	w.spawn_asteroid(at.x,{"y":at.y,"r":radius,"split":true}); var e=w.entities[-1]; e.v=Vector2.ZERO; return e
func tests() -> void:
	SaveStore.directory_override="res://tests/.tmp/cleanup081"; SaveStore.write("profile",{})
	var main=load("res://scenes/main.tscn").instantiate(); root.add_child(main); await process_frame
	main.start_run(); main.finish_story(); var w=main.world; w.set_physics_process(false)
	quiet(w); var target=rock(w,Vector2(800,300)); main.run.route_time=main.run.route_spec().duration
	w.spawn_timer=0; w.drone_timer=0; w.hazard_timer=0; w.gate_timer=0; var next_id=w.next_id
	w.tick(.02)
	check(main.phase=="flight" and w.active and w.clearing_field(),"A route deadline keeps the flight active while the final rock remains")
	check(w.next_id==next_id and w.entities.size()==1 and w.hazards.is_empty(),"No new asteroid, enemy or hazard wave is created during cleanup")
	main.ui.update_hud(main.run,w)
	check(main.ui.widgets.progress_label.text=="SON DALGA TEMİZLENİYOR","HUD explains why a full route progress bar is waiting")
	w.hit(target,1000000); w.tick(.001)
	check(main.phase=="hangar" and main.run.route==1,"Destroying the final threat releases the actual hangar transition")
	main._on_action("depart",""); quiet(w); target=rock(w,Vector2(800,300),62); target.split=false
	main.run.route_time=main.run.route_spec().duration; w.tick(.001); w.destroy(target); w.tick(.001)
	check(main.phase=="flight" and w.entities.size()==2,"Fragments of the final large asteroid must also be cleared")
	for e in w.entities.duplicate(): w.destroy(e,false)
	w.tick(.001); check(main.phase=="hangar" and main.run.route==2,"Clearing both fragments completes the route once")
	main._on_action("depart",""); quiet(w); target=rock(w,Vector2(0,300)); target.v=Vector2(-500,0)
	main.run.route_time=main.run.route_spec().duration; w.tick(.4)
	check(main.phase=="hangar" and main.run.route==3,"A threat that fully leaves the field no longer blocks progress")
	main._on_action("depart",""); quiet(w); target=rock(w,Vector2(800,300)); main.run.route_time=main.run.route_spec().duration
	w.tick(.001); check(not w.boss_spawned and main.phase=="flight","Boss approach cannot discard a surviving asteroid")
	w.hit(target,1000000)
	w.enemy_shots.append({"p":Vector2(700,250),"v":Vector2(-300,0),"r":6.0,"damage":14.0,"life":9.0,"dead":false})
	w.tick(.001); check(not w.boss_spawned,"Boss entry also waits for surviving enemy projectiles")
	w.enemy_shots[0].p=Vector2(-60,250); w.tick(.001)
	check(w.boss_spawned and not w.get_boss().is_empty() and w.get_boss().id>target.id,"Boss enters only after the final threat has cleared")
	var boss=w.get_boss(); w.spawn_drone("drone"); var guard=w.entities[-1]; guard.p=Vector2(950,300); guard.base_y=300; guard.cooldown=100
	w.enemy_shots.append({"p":Vector2(900,180),"v":Vector2(-300,0),"r":6.0,"damage":14.0,"life":9.0,"dead":false})
	w.hit(boss,1000000)
	check(main.phase=="flight" and not main.run.stage_resolved and not w.defeated_boss.is_empty() and w.escape_actor.is_empty(),"Defeated boss waits for its surviving guard instead of awarding the stage immediately")
	main.pause_game(); main.save_game(); check(main.load_game() and main.phase=="paused" and not main.world.defeated_boss.is_empty(),"Saving and reloading preserves a defeated boss that is waiting for cleanup")
	main.resume_game(); w=main.world; w.fire_timer=1000; w.invulnerable=1000; next_id=w.next_id; w.drone_timer=0
	w.tick(.001); check(w.next_id==next_id,"A defeated boss cannot summon another escort during cleanup")
	for e in w.entities.duplicate():
		if not e.dead: w.destroy(e,false)
	w.tick(.001); check(main.phase=="flight" and not main.run.stage_resolved,"Clearing the guard still waits for its last projectile")
	w.enemy_shots.clear(); w.tick(.001)
	if w.salvage_left>0:w.finish_salvage()
	check(main.phase=="boss_exit" and main.run.stage_resolved and not w.escape_actor.is_empty(),"Clearing the final boss projectile begins the real escape and stage reward")
	var stages=main.run.cleared_stages; var cargo=main.run.cargo.duplicate()
	w.finish_transition_if_clear(); check(main.run.cleared_stages==stages and main.run.cargo==cargo,"Repeated cleanup checks cannot duplicate the stage reward")
	main.finish_boss_exit(); check(main.phase=="stage_clear","The next stage screen follows the completed cleanup and escape")
	main.run=RunState.create(); main.run.galaxy=6; main.run.stage=4; main.run.route=0; w.begin(main.run); main.set_phase("flight"); quiet(w)
	main.run.route_time=main.run.route_spec().duration
	w.hazards.append({"kind":"gate","p":Vector2(900,w.player.y),"v":Vector2(-145,0),"warning":0.0,"life":10.0,"r":30.0,"age":0.0,"gap":210.0})
	w.gate_timer=0; w.tick(.02)
	check(main.phase=="flight" and w.hazards.size()==1 and w.hazards[0].p.x<900,"An existing gate keeps moving without creating another gate after cutoff")
	w.hazards[0].p.x=-160; w.tick(.001); check(main.phase=="hangar","The last gate leaving the screen allows the route to finish")
	main.run=RunState.create(); main.run.stage=9; main.run.stage_resolved=true; main.run.in_belt=true; w.begin(main.run); main.set_phase("flight"); quiet(w)
	target=rock(w,Vector2(900,300)); target.v=Vector2(-400,0); main.run.route_time=main.run.route_spec().duration; w.spawn_timer=0; next_id=w.next_id
	w.tick(.001)
	check(main.phase=="flight" and main.run.in_belt and w.next_id==next_id,"The unarmed belt stops incoming rocks and waits for the last one")
	target.p=Vector2(-160,300); w.tick(.001)
	check(main.phase=="story" and main.run.galaxy==1 and not main.run.in_belt,"The next galaxy story begins after the last belt rock leaves")
	main.run=RunState.create(); w.begin(main.run); main.set_phase("flight"); quiet(w); main.run.route_time=main.run.route_spec().duration
	w.shots=[{"p":Vector2(600,200),"previous":Vector2(600,200),"v":Vector2(100,0),"kind":"pulse","damage":8.0,"width":3.0,"length":20.0,"travel":0.0,"previous_travel":0.0,"remaining":1,"hits":[],"life":1.0,"dead":false}]
	w.loot(Vector2(900,300),"ferrite",2); w.tick(.001)
	check(main.phase=="hangar","Friendly autofire and mineral loot cannot cause a permanent cleanup wait")
	main.run=RunState.create(); w.begin(main.run); main.set_phase("flight"); quiet(w); main.run.shield=0; main.run.hull=1; main.run.route_time=main.run.route_spec().duration
	target=rock(w,w.player); w.invulnerable=0; w.tick(.001)
	check(main.phase=="defeat" and not main.run.stage_resolved,"The player can still be destroyed during cleanup without receiving a victory")
	main.queue_free(); await process_frame; Catalog.ship_cache.clear(); SignatureArsenal.cache.clear()
	print("WAVE CLEANUP TESTS: %d passed, %d failed" % [passed,failed]); quit(1 if failed else 0)
