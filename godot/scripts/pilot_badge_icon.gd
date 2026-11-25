class_name PilotBadgeIcon
extends Control

var earned := false
var category := "flight"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var center := size * .5
	var accent: Color = {
		"flight": Color("7ff2cf"), "precision": Color("c4aaff"),
		"challenge": Color("ffc46e"), "service": Color("8dc6fd"),
	}.get(category, Color.WHITE)
	if not earned:
		accent = Color("7891a2")
	var crest := PackedVector2Array()
	for i in 6:
		crest.append(center + Vector2.from_angle(i * TAU / 6 + PI / 6) * 16)
	draw_colored_polygon(crest, Color(accent, .14 if earned else .07))
	crest.append(crest[0])
	draw_polyline(crest, Color(accent, .85 if earned else .46), 1.4, true)
	var rays := 4 if category == "precision" else 6 if category == "challenge" else 5
	var star := PackedVector2Array()
	for i in rays * 2:
		var radius := 10.0 if i % 2 == 0 else 4.0
		star.append(center + Vector2.from_angle(i * PI / rays - PI * .5) * radius)
	if earned:
		draw_colored_polygon(star, accent)
	else:
		star.append(star[0])
		draw_polyline(star, Color(accent, .58), 1.2, true)
