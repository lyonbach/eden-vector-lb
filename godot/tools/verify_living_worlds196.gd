extends SceneTree

var main
var prefix := "desktop"

func _initialize() -> void:
	call_deferred("verify")

func capture(name: String) -> void:
	main.ui.update_hud(main.run, main.world)
	main.ui.localize_visible()
	main.painter.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("res://../artifacts/revision196/%s-%s.png" % [prefix,name]))

func quiet() -> void:
	var world = main.world
	world.set_physics_process(false)
	world.set_process(false)
	world.entities.clear()
	world.shots.clear()
	world.enemy_shots.clear()
	world.hazards.clear()
	world.minerals.clear()
	world.missiles.clear()
	world.spawn_timer = 999
	world.drone_timer = 999
	world.hazard_timer = 999
	world.gate_timer = 999
	world.fire_timer = 999
	world.invulnerable = 999

func verify() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/revision196"))
	SaveStore.directory_override = "res://tests/.tmp/preview196"
	main=load("res://scenes/main.tscn").instantiate()
	main.profiles_enabled=false
	main.cinematic_enabled=false
	main.animate_transitions=false
	root.add_child(main)
	main.transition_busy=true
	await process_frame
	if ViewportLayout.phone_mode():
		prefix = "phone"
		DisplayServer.window_set_size(Vector2i(844,390))
	else:
		DisplayServer.window_set_size(Vector2i(1280,720))
	await process_frame
	main.set_process(false)
	main.painter.set_process(false)
	main.audio.enabled=false
	Loc.configure("en")
	main.ui.rebuild()
	var world = main.world
	main.run = RunState.create()
	main.run.galaxy = 2
	main.run.stage = 1
	world.begin(main.run)
	main.set_phase("flight")
	quiet()
	var size: Vector2 = world.bounds()
	var rect := ViewportLayout.flight_rect(root)
	world.player = Vector2(size.x * .24,rect.get_center().y)
	for i in CreatureEcology.KINDS.size():
		world.spawn_drone(CreatureEcology.KINDS[i])
		var alien: Dictionary = world.entities.back()
		alien.p = Vector2(size.x * (.43 + .15 * (i % 3)), rect.position.y + rect.size.y * (.24 + .48 * (i / 3)))
		alien.base_y = alien.p.y
		alien.age = .3 * i
		alien.cooldown = 999
		world.enemy_attack(alien)
	for shot in world.enemy_shots:
		shot.delay = 0
		shot.p += shot.v * .22
	await capture("creatures-a")
	for alien in world.entities:
		alien.age += .51
	for shot in world.enemy_shots:
		shot.organic_age += .51
	await capture("creatures-b")
	for stage in [0,2,4,6,8,9]:
		main.run.stage = stage
		main.run.galaxy = 5
		main.run.route_time = 10.0
		main.run.time = stage * 150.0 + 10.0
		quiet()
		await capture("space-stage-%d" % stage)
	for biome in 6:
		var state := RunState.create()
		state.galaxy = biome
		state.exploration.activity = {"type":"surface","biome":biome,"seed":17813+biome*73,"min_duration":90.0,"duration":124.0}
		main.run = state
		world.begin(main.run)
		main.set_phase("flight")
		quiet()
		world.player = Vector2(size.x*.24,rect.position.y+rect.size.y*.30)
		for time in [6.0, 94.0]:
			main.run.route_time=time
			world.drone_timer=0.0
			ExpeditionFlight.spawn(world)
			for i in world.entities.size():
				world.entities[i].p = Vector2(size.x*(.46+i*.12),rect.position.y+rect.size.y*.36)
				world.entities[i].age=time*.2
			await capture("surface-%d-%d" % [biome,int(time)])
			world.entities.clear()
	# High-count render canary using actual enemies and organic projectiles.
	var state := RunState.create()
	state.galaxy=8
	main.run=state
	world.begin(state)
	quiet()
	for i in 24:
		world.spawn_drone(CreatureEcology.KINDS[i%6])
		var alien: Dictionary=world.entities.back()
		alien.p=Vector2(size.x*(.40+.08*(i%6)),rect.position.y+rect.size.y*(.13+.19*(i/6)))
		alien.base_y=alien.p.y
		alien.cooldown=i*.035
	DisplayServer.window_move_to_foreground()
	for i in 14:
		await process_frame
	var samples := PackedFloat32Array()
	var cpu := PackedFloat32Array()
	var since := Time.get_ticks_usec()
	for i in 240:
		var start := Time.get_ticks_usec()
		world.tick(1.0/60.0)
		main.painter._process(1.0/60.0)
		if i >= 60:
			cpu.append((Time.get_ticks_usec()-start)/1000.0)
		await process_frame
		var now := Time.get_ticks_usec()
		if i >= 60:
			samples.append((now-since)/1000.0)
		since=now
	samples.sort()
	cpu.sort()
	print("LIVING PREVIEW196 ",prefix," p95 frame ",samples[171]," ms, physics ",cpu[171]," ms")
	main.queue_free()
	await process_frame
	quit()
