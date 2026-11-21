class_name BeltCourse
extends RefCounted

static func profile(state, rect: Rect2) -> Dictionary:
	var p = clampf(state.galaxy / 98.0, 0, 1)
	var minimum = minf(112, rect.size.y * .42)
	var start = maxf(minimum, minf(178, rect.size.y * .43))
	var gap = maxf(minimum, start * (1 - p * .25))
	var rank=Difficulty.rank(state)
	gap=maxf(minimum,gap*(1-rank*.035))
	var interval = (1.20 - p * .34)/float(Difficulty.rules(state.difficulty_id).get("belt_density",1.0))
	var tempo: float = Difficulty.rules(state.difficulty_id).belt_speed
	var speed = (380 + p * 160) * tempo
	return {"gap": gap, "interval": interval, "speed_min": speed,
		"speed_max": speed + (18 + p * 6) * tempo, "count": 7 + int(p >= .35) + int(p >= .75) + int(rank>=2),
		"scatter": speed * interval * .48,
		"shift": minf(rect.size.y * (.24 + p * .04), state.maneuver_speed() * interval * .90 * .30)}

static func wave_interval(course: Dictionary, rng: RandomNumberGenerator) -> float:
	return float(course.interval) * rng.randf_range(.90, 1.12)

static func safe_y(rect: Rect2, center: float, gap: float, radius: float, side: int, rng: RandomNumberGenerator) -> float:
	# Both radius and the ship's swept collision padding must stay outside the gap.
	var inner = center + side * (gap * .5 + radius * .84 + 20)
	var outer = rect.end.y + radius * .6 if side > 0 else rect.position.y - radius * .6
	outer = maxf(inner, outer) if side > 0 else minf(inner, outer)
	return lerpf(inner, outer, pow(rng.randf(), 1.7))
