class_name ViewportLayout
extends RefCounted

static func phone_mode() -> bool:
	return OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--phone-preview")

static func safe_rect(viewport: Viewport) -> Rect2:
	var full = Rect2(Vector2.ZERO, viewport.get_visible_rect().size)
	if OS.has_feature("mobile"):
		var display_safe = DisplayServer.get_display_safe_area()
		if display_safe.size.x > 0 and display_safe.size.y > 0:
			var safe = viewport.get_screen_transform().affine_inverse() * Rect2(display_safe)
			var intersection = full.intersection(safe)
			if intersection.has_area(): return intersection
	elif phone_mode():
		# A desktop preview of a landscape phone with a notch and home indicator.
		return Rect2(90, 0, full.size.x - 180, full.size.y - 50)
	return full

static func ui_scale(safe: Rect2, phone: bool) -> float:
	return minf(safe.size.y / 450.0, safe.size.x / 800.0) if phone else 1.0

static func flight_rect(viewport: Viewport) -> Rect2:
	var safe = safe_rect(viewport)
	var top = 205.0 if phone_mode() else 145.0
	var bottom = 170.0 if phone_mode() else 135.0
	return Rect2(safe.position + Vector2(95, top), safe.size - Vector2(270, top + bottom))

# World labels are drawn outside the scaled UI tree. On a landscape phone the
# 900-unit canvas shrinks to roughly390points, so they need their own text scale.
static func flight_label_size(desktop_size:int)->int:
	return roundi(desktop_size*2.1) if phone_mode() else desktop_size
