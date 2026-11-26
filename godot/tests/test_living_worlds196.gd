extends SceneTree

var passed := 0
var failed := 0
var world: FlightWorld

func _initialize() -> void:
	call_deferred("verify")

func check(condition: bool, description: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error(description)

func setup(state: RunState) -> void:
	world.begin(state)
	world.set_physics_process(false)
	world.set_process(false)
	world.entities.clear()
	world.player = Vector2(200, 430)
	world.invulnerable = 999
	world.fire_timer = 999
	world.spawn_timer = 999
	world.drone_timer = 999
	world.hazard_timer = 999
	world.gate_timer = 999

func check_surface_pose(species: int) -> void:
	var art := ExpeditionCreatures.habitat_art(false, ExpeditionBiomes.SURFACE[species]).get_image()
	if art.is_compressed(): art.decompress()
	var extent := Vector2(100, 75)
	var reference := CreatureMotion.surface_pose(species, 0.0, 0.0, extent)
	var strong_motion := 0.0
	var mesh_valid := true
	for sample in range(1, 13):
		var shape := CreatureMotion.surface_pose(species, sample * .125, 0.0, extent)
		for i in shape.size():
			var uv := CreatureMotion.uvs[i]
			var texel := Vector2i(uv * Vector2(art.get_size() - Vector2i.ONE))
			if art.get_pixelv(texel).a >= .6:
				var motion := (shape[i] - shape[27]).distance_to(reference[i] - reference[27])
				strong_motion = maxf(strong_motion, motion)
		for i in range(0, CreatureMotion.triangles.size(), 3):
			var a := shape[CreatureMotion.triangles[i]]
			var b := shape[CreatureMotion.triangles[i+1]]
			var c := shape[CreatureMotion.triangles[i+2]]
			mesh_valid = mesh_valid and (b-a).cross(c-a) > 0.0
	check(strong_motion >= 11.0, "Opaque body parts visibly deform: " + ExpeditionBiomes.SURFACE[species])
	check(mesh_valid, "Creature skin remains continuous across the cycle: " + ExpeditionBiomes.SURFACE[species])

func verify() -> void:
	world = FlightWorld.new()
	root.add_child(world)
	var kinds_seen := {}
	var looks_seen := {}
	for galaxy in range(Campaign.GALAXIES):
		var population := CreatureEcology.population(galaxy)
		check(population.size() == 3 and population[0] != population[1] and population[0] != population[2] and population[1] != population[2], "Each galaxy gets a varied regional population")
		for kind in population:
			kinds_seen[kind] = true
	check(kinds_seen.size() == 6, "All six creatures appear in campaign populations")

	for kind in CreatureEcology.KINDS:
		setup(RunState.create())
		world.spawn_drone(kind)
		var alien: Dictionary = world.entities.back()
		alien.p = Vector2(820, 430)
		alien.base_y = 430
		world.enemy_attack(alien)
		check(not world.enemy_shots.is_empty() and world.enemy_shots.size() <= 3, "Organic volleys are bounded for " + kind)
		var shot: Dictionary = world.enemy_shots[0]
		looks_seen[shot.organic] = true
		var origin: Vector2 = shot.p
		check(shot.delay > 0 and shot.damage > 0 and shot.owner == alien.id, "Attacks telegraph with positive damage for " + kind)
		world.tick(.02)
		check(shot.p == origin, "An organic volley telegraphs before moving")
		world.tick(.24)
		world.tick(.09)
		check(shot.p.distance_to(origin) > 12 and shot.p.x < origin.x, "Organic attack travels toward the player")
		var texture := VoidCreatures.art(kind)
		check(texture != null and texture.get_image().get_pixel(0, 0).a < .03, "Creature art has transparent corners")
		var pose_a := CreatureMotion.pose(VoidCreatures.STYLES[kind], 0.0, .7, Vector2(96,64), true)
		var pose_b := CreatureMotion.pose(VoidCreatures.STYLES[kind], .43, .7, Vector2(96,64), true)
		var local_motion := (pose_a[-1] - pose_a[0]).distance_to(pose_b[-1] - pose_b[0])
		check(local_motion > 2.0, "Body deforms internally rather than translating as a rigid sprite")
	check(looks_seen.size() == 6, "All six creatures have distinct organic looks")

	setup(RunState.create())
	world.spawn_drone("jelly")
	var jelly: Dictionary = world.entities.back()
	jelly.p = Vector2(800,430)
	world.enemy_attack(jelly)
	world.destroy(jelly)
	check(world.enemy_shots.all(func(s): return s.dead), "Defeated creatures cannot release a still-charging volley")
	setup(RunState.create())
	world.spawn_drone("interceptor")
	world.enemy_attack(world.entities[0])
	check(not world.enemy_shots[0].has("organic"), "Mechanical enemies still fire ship ordnance")

	for index in 6:
		check_surface_pose(index)
		for kind in ["surface", "cave"]:
			var state := RunState.create()
			state.exploration.activity = {"type":kind, "biome":index, "seed":17813, "min_duration":90.0, "duration":124.0}
			setup(state)
			world.drone_timer = 0
			ExpeditionFlight.spawn(world)
			var creature: Dictionary = world.entities[0]
			world.enemy_attack(creature)
			check(creature.species == index and world.enemy_shots[0].has("organic"), "Habitat creatures use their own organic attacks")
	var screen := Vector2(1800,900)
	for progress in [.08,.32,.58,.86]:
		var first := OrbitScenery.landmark(2, progress, screen)
		var later := OrbitScenery.landmark(2, progress + .01, screen)
		if first.kind == later.kind:
			check(later.at.x < first.at.x, "Intermediate worlds pass from right to left")
	var start := ExpeditionArt.surface_window(0, 15000, 0)
	var end := ExpeditionArt.surface_window(15000, 15000, 0)
	check(end.position.x - start.position.x > .16 and end.end.x < 1.0, "Surface horizon travels without revealing texture edges")
	world.queue_free()
	await process_frame
	Catalog.ship_cache.clear()
	VoidCreatures.textures.clear()
	print("LIVING WORLDS196: %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)
