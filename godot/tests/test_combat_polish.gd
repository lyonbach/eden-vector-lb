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
	world.spawn_asteroid(680, {"r": 60.0, "y": 320.0, "split": true})
	var glowing_rock: Dictionary = world.entities.back()
	glowing_rock.angle = .65
	var state_before_hit = world.rng.state
	world.hit(glowing_rock, 1.0, "pulse", Vector2(500, 290), Vector2(750, 290))
	var mark: Vector2 = glowing_rock.impact_local
	var contact_normal: Vector2 = glowing_rock.impact_normal
	check(contact_normal.x < 0 and contact_normal.y < -.45 and contact_normal.y > -.55,
		"The hot spot follows an off-center bullet's entry into the asteroid")
	check(mark.rotated(glowing_rock.angle).normalized().is_equal_approx(contact_normal)
		and glowing_rock.impact_heat > glowing_rock.hit and world.rng.state == state_before_hit,
		"The short afterglow is attached to the rotating rock and preserves encounter randomness")
	glowing_rock.angle += .3
	world.hit(glowing_rock, 1.0, "pulse", Vector2(680, 500), Vector2(680, 200))
	check(glowing_rock.impact_local == mark, "Rapid fire keeps one bounded hot spot per rock")
	world.shots.clear()
	world.fire_timer = 100
	world.entities = [glowing_rock]
	world.tick(FlightWorld.ROCK_HEAT_DURATION + .01)
	check(glowing_rock.impact_heat == 0.0, "The asteroid hot spot cools completely")

	world.entities.clear()
	world.invulnerable = 0.0
	world.shake = 0.0
	world.hurt(5.0)
	var shield_shake = world.shake
	world.hurt(5.0)
	check(shield_shake > 0 and shield_shake < 5 and world.shake == shield_shake,
		"Accepted shield hits shake gently, with no retrigger during invulnerability")
	world.invulnerable = 0.0
	run.shield = 0
	world.hurt(5.0)
	check(world.shake > shield_shake and world.shake < 5, "Hull hits give slightly stronger bounded shake")
	world.tick_effects(.2)
	check(world.shake == 0, "Damage shake settles within two tenths of a second")

	var painter = SpacePainter.new()
	painter.world = world
	root.add_child(painter)
	painter.set_process(false)
	painter.mode = "flight"
	world.shake = 4.5
	var physics_position = world.player
	painter._process(.016)
	check(painter.position.length() > 0 and painter.position.length() < 8 and world.player == physics_position,
		"The entire painted scene shakes while physical coordinates stay fixed")
	painter.mode = "paused"
	painter._process(.016)
	check(painter.position == Vector2.ZERO, "Pause restores the stationary camera")
	painter.queue_free()
	check(SpacePainter.exhaust_strength(-5) < SpacePainter.exhaust_strength(0) and SpacePainter.exhaust_strength(0) < SpacePainter.exhaust_strength(5), "Exhaust length responds in the correct direction")
	for key in SoundSystem.ROCK_CUES:
		for i in range(1, 4):
			var cue = load("res://assets/audio/rock_sfx/%s_%d.wav" % [key, i])
			check(cue is AudioStreamWAV and cue.get_length() > .07 and cue.get_length() < 1.8, "Imported short cue: %s %d" % [key, i])
	world.queue_free()
	await process_frame
	print("COMBAT POLISH TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
