extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("test")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; push_error("FAIL " + label)

func test() -> void:
	var world = FlightWorld.new()
	root.add_child(world)
	world.set_physics_process(false)
	var run = RunState.create()
	world.begin(run)
	var cues: Array[String] = []
	world.sound.connect(func(id): cues.append(id))
	for row in [[30.0, "rock_small"], [53.0, "rock_medium"], [95.0, "rock_large"]]:
		world.spawn_asteroid(680, {"r": row[0], "y": 320.0, "split": true})
		var rock: Dictionary = world.entities.back()
		rock.rock_type = "shard"
		var rng_state = world.rng.state
		world.hit(rock, 1.0, "pulse")
		check(cues == ["hit_rock"] and world.rng.state == rng_state, "Nonlethal rock hit uses rock audio without advancing encounter RNG")
		cues.clear()
		world.hit(rock, rock.hp + 1, "pulse")
		check(cues == [row[1]], "Fatal rock hit triggers only its size-dependent blast")
		check(world.explosions.back().style == "ice", "Blue rock keeps its ice palette during the blast")
		var chip = world.particles.filter(func(p): return p.get("rock_chip", false)).back()
		check(chip.color.b > chip.color.g and chip.color.g > chip.color.r, "Blue asteroid debris stays blue")
		cues.clear()
	world.spawn_drone("drone")
	var fighter: Dictionary = world.entities.back()
	fighter.p = Vector2(690, 320)
	world.hit(fighter, 1.0, "laser", fighter.p + Vector2.UP * 50)
	check(cues == ["hit_hull"], "Hull impact differs from asteroid impact")
	check(fighter.hit == FlightWorld.TARGET_HIT_DURATION and fighter.impact_normal == Vector2.UP, "Nonlethal flash is anchored on the struck side of the hull")
	world.hit(fighter, 1.0, "laser", fighter.p + Vector2.LEFT * 50)
	check(fighter.impact_normal == Vector2.UP, "Rapid follow-up hits do not stack or reset the same flash")
	fighter.hit = 0.0
	world.hit(fighter, fighter.hp + 1.0, "laser")
	check(fighter.dead and fighter.hit == 0.0, "A fatal hit uses the existing explosion instead of a second effect")
	check(SpacePainter.exhaust_strength(-5) < SpacePainter.exhaust_strength(0) and SpacePainter.exhaust_strength(0) < SpacePainter.exhaust_strength(5), "Exhaust length responds in the correct direction")
	for key in SoundSystem.ROCK_CUES:
		for i in range(1, 4):
			var cue = load("res://assets/audio/rock_sfx/%s_%d.wav" % [key, i])
			check(cue is AudioStreamWAV and cue.get_length() > .07 and cue.get_length() < 1.8, "Imported short cue: %s %d" % [key, i])
	world.queue_free()
	await process_frame
	print("COMBAT POLISH TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
