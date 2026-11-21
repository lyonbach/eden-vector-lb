class_name TouchSteering
extends RefCounted

# A floating relative stick needs only a short comfortable thumb stroke.
static func radius(viewport: Viewport) -> float:
	return 40.0 * ViewportLayout.ui_scale(ViewportLayout.safe_rect(viewport), true)

static func anchor(origin: Vector2, finger: Vector2, reach: float) -> Vector2:
	var delta=finger-origin
	return finger-delta.limit_length(reach) if delta.length()>reach else origin

static func direction(origin: Vector2, finger: Vector2, reach: float) -> Vector2:
	return ((finger-origin)/maxf(1,reach)).limit_length(1.0)
