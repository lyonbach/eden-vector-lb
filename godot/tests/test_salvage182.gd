extends SceneTree

var passed := 0
var failed := 0

func check(ok: bool, description: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL " + description)

func _initialize() -> void:
	call_deferred("tests")

func tests() -> void:
	var world = FlightWorld.new()
	root.add_child(world)
	world.set_physics_process(false)
	world.set_process(false)
	var state = RunState.create()
	for galaxy in [0, 49, 99]:
		state.galaxy = galaxy
		for duration in [100.0, 124.0, 180.0]:
			state.exploration.activity = {
				"type": "surface", "duration": duration, "challenge": 1,
				"challenge_progress": galaxy * 10, "seed": 17813, "biome": 0,
			}
			world.begin(state)
			world.spawn_timer = 999
			var opportunities = 0
			var elapsed = 7.0
			while elapsed < duration:
				world.entities.clear()
				world.drone_timer = 0
				ExpeditionFlight.spawn(world)
				opportunities += world.entities.size()
				elapsed += ExpeditionChallenge.spawn_interval(state)

			var thirds = [0, 0, 0]
			for trial in 512:
				world.rng.seed = 17813 + trial * 97 + galaxy
				world.mission.salvage_kills = 0
				for kill in opportunities:
					if ExpeditionFlight.salvage_allowed(world):
						thirds[mini(2, kill * 3 / opportunities)] += 1

			var mean = float(thirds[0] + thirds[1] + thirds[2]) / 512
			check(mean > 5.5 and mean < 6.5,
				"Random salvage stays near six normal payouts over a fully cleared scheduled sortie")
			check(thirds.all(func(count): return float(count) / 512 > 1.4 and float(count) / 512 < 2.6),
				"Salvage remains distributed across early, middle and late mission enemies")
			print("SALVAGE AUDIT G%d duration %.0f: %.3f payouts; thirds %.3f/%.3f/%.3f" % [
				galaxy + 1, duration, mean, thirds[0] / 512.0, thirds[1] / 512.0, thirds[2] / 512.0,
			])

	world.queue_free()
	await process_frame
	print("SALVAGE DISTRIBUTION TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
