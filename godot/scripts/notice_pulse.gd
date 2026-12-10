class_name NoticePulse
extends Control

var active := false:
	set(value):
		if active == value: return
		active = value; set_process(value); queue_redraw()
var tint := Color("edd08f")
var clock := 0.0
var redraw_time := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(active)

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	clock += dt; redraw_time += dt
	if redraw_time >= 1.0 / 30:
		redraw_time = 0.0; queue_redraw()

func _draw() -> void:
	if not active or size.x < 20 or size.y < 20: return
	var strength = .30 + .35 * (.5 + .5 * sin(clock * TAU * .75))
	var inset := 3.0
	var rect = Rect2(Vector2.ONE * inset, size - Vector2.ONE * inset * 2)
	draw_rect(rect, Color(tint, strength * .38), false, 1.0, true)
	var length = minf(13, rect.size.y * .25)
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
		var direction = Vector2(1 if corner.x == rect.position.x else -1, 1 if corner.y == rect.position.y else -1)
		draw_line(corner, corner + Vector2(direction.x * length, 0), Color(tint, strength), 2, true)
		draw_line(corner, corner + Vector2(0, direction.y * length), Color(tint, strength), 2, true)
	draw_circle(Vector2(size.x - 10, 10), 3.2, Color(tint, .6 + strength * .4), true, -1, true)
