class_name BeltCourse
extends RefCounted

static func profile(state, rect: Rect2) -> Dictionary:
	var p = clampf(state.galaxy / 98.0, 0, 1)
	var minimum = minf(134, rect.size.y * .50)
	var start = maxf(minimum, minf(213, rect.size.y * .47))
	var gap = maxf(minimum, start * (1 - p * .35))
	var interval = 1.34 - p * .48
	var tempo = .95 if state.difficulty_id == "explorer" else 1.06 if state.difficulty_id == "veteran" else 1.0
	return {"gap": gap, "interval": interval, "speed_min": (360 + p * 160) * tempo,
		"speed_max": (382 + p * 166) * tempo, "count": 7 + int(p >= .35) + int(p >= .75),
		"scatter": 166.0 + p * 66.0,
		"shift": minf(gap * .29, minf(rect.size.y * (.072 + p * .042), state.maneuver_speed() * interval * .26))}

static func safe_y(rect: Rect2, center: float, gap: float, radius: float, side: int, rng: RandomNumberGenerator) -> float:
	# Both radius and the ship's swept collision padding must stay outside the gap.
	var inner = center + side * (gap * .5 + radius * .84 + 20)
	var outer = rect.end.y + radius * .6 if side > 0 else rect.position.y - radius * .6
	outer = maxf(inner, outer) if side > 0 else minf(inner, outer)
	return lerpf(inner, outer, rng.randf())
