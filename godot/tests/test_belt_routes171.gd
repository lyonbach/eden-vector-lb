extends SceneTree
# Check the actual spawned rocks across a whole crossing. Expanding reachable Y
# intervals by only 55% of rated speed leaves room for acceleration and reaction.
const STEP = .05
var checked := 0
var failed := 0
var stationary_collisions := 0

func _initialize() -> void:
	call_deferred("test")

func subtract_band(intervals: Array[Vector2], from: float, to: float) -> Array[Vector2]:
	var result: Array[Vector2] = []
	for interval in intervals:
		if to <= interval.x or from >= interval.y:
			result.append(interval)
			continue
		if from > interval.x: result.append(Vector2(interval.x, from))
		if to < interval.y: result.append(Vector2(to, interval.y))
	return result

func route_has_path(w: FlightWorld, s: RunState, seed: int) -> bool:
	w.begin(s)
	w.rng.seed = seed
	var rect = ViewportLayout.flight_rect(root)
	var profile = BeltCourse.profile(s, rect)
	var duration = float(s.route_spec().duration)
	var horizontal = w.player.x
	var events: Array[Vector4] = []
	var t := 1.0
	var spacing_ok := true
	while t < duration:
		w.entities.clear()
		w.spawn_belt_wall()
		var lo := INF
		var hi := -INF
		for rock in w.entities:
			var radius = rock.r * .84 + 17.0
			var speed = absf(rock.v.x)
			var contact = t + (rock.p.x - horizontal) / speed
			var span = radius / speed
			events.append(Vector4(contact - span, contact + span, rock.p.y - radius, rock.p.y + radius))
			lo = minf(lo, rock.p.x); hi = maxf(hi, rock.p.x)
		spacing_ok = spacing_ok and hi-lo >= profile.scatter * .65
		t += BeltCourse.wave_interval(profile, w.rng)
	events.sort_custom(func(a, b): return a.x < b.x)
	if events.any(func(e): return w.player.y >= e.z and w.player.y <= e.w): stationary_collisions += 1
	var reachable: Array[Vector2] = [Vector2(w.player.y - .1, w.player.y + .1)]
	var amount = s.maneuver_speed() * STEP * .55
	var start := 0
	t = 0.0
	while t < duration + 5:
		# Union the positions reachable before this time slice's swept obstacles.
		var expanded: Array[Vector2] = []
		for interval in reachable:
			var next = Vector2(maxf(rect.position.y, interval.x - amount), minf(rect.end.y, interval.y + amount))
			if not expanded.is_empty() and expanded[-1].y >= next.x: expanded[-1].y = next.y
			else: expanded.append(next)
		while start < events.size() and events[start].y < t: start += 1
		for i in range(start, events.size()):
			var event: Vector4 = events[i]
			if event.x > t + STEP: break
			if event.y >= t: expanded = subtract_band(expanded, event.z, event.w)
			if expanded.is_empty(): return false
		reachable = expanded
		t += STEP
	return spacing_ok

func test() -> void:
	var w = FlightWorld.new()
	root.add_child(w)
	w.set_physics_process(false)
	w.set_process(false)
	var s = RunState.create("aegis", {}, "veteran")
	s.in_belt = true; s.stage = 9
	for size in [Vector2i(844, 390), Vector2i(1280, 590), Vector2i(1920, 1080)]:
		root.size = size
		await process_frame
		for g in 99:
			s.galaxy = g
			for mode in Difficulty.ORDER:
				s.difficulty_id = mode
				for sample in 2:
					checked += 1
					if not route_has_path(w, s, Campaign.encounter_seed(g, 9, 9 + sample)):
						failed += 1
						push_error("FAIL Reachable scattered belt G%d seed %d size %s mode %s" % [g + 1, sample, size, mode])
	w.queue_free()
	await process_frame
	if stationary_collisions < checked * .90:
		failed += 1
		push_error("FAIL At least 90% of belt samples must require actual vertical maneuvering")
	print("BELT ROUTES TESTS: %d passed, %d failed" % [checked - failed, failed])
	print("BELT MOVEMENT: %d/%d courses hit a stationary ship" % [stationary_collisions, checked])
	quit(1 if failed else 0)
