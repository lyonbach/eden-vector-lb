class_name BossPortrait
extends Control

var identity: int = 0
var accent: Color = Color("edb27f")

func configure(spec: Dictionary) -> void:
	identity = spec.get("identity", 0); accent = spec.get("color", Color("edb27f")); queue_redraw()

func _draw() -> void:
	var factor = minf(size.x, size.y) / 100.0
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * factor)
	draw_rect(Rect2(0, 0, 100, 100), Color("07111d"))
	var silhouette = PackedVector2Array([Vector2(16, 100), Vector2(24, 75), Vector2(31, 67), Vector2(26, 35), Vector2(34, 13), Vector2(65, 9), Vector2(78, 33), Vector2(72, 68), Vector2(80, 78), Vector2(90, 100)])
	draw_colored_polygon(silhouette, Color("354a5e"))
	draw_polyline(silhouette, Color(accent, 0.8), 1.5, true)
	draw_colored_polygon(PackedVector2Array([Vector2(34, 28), Vector2(65, 24), Vector2(70, 56), Vector2(58, 77), Vector2(43, 74), Vector2(31, 53)]), Color("77828b"))
	draw_colored_polygon(PackedVector2Array([Vector2(50, 28), Vector2(65, 24), Vector2(70, 56), Vector2(58, 77), Vector2(49, 65)]), Color("334554"))
	var brow = 3 + identity % 5
	draw_line(Vector2(32, 40), Vector2(48, 43 - brow), Color("071521"), 5, true)
	draw_line(Vector2(53, 42 - brow), Vector2(69, 38), Color("071521"), 5, true)
	draw_line(Vector2(34, 45), Vector2(46, 46), accent, 3, true)
	draw_line(Vector2(55, 45), Vector2(67, 43), accent, 3, true)
	draw_line(Vector2(44, 63), Vector2(60, 61), Color("101d2c"), 3, true)
	if identity % 3 == 0: draw_line(Vector2(61, 30), Vector2(55, 66), Color("d2b5a2"), 1.8, true)
	if identity % 3 == 1: draw_arc(Vector2(65, 44), 12, -1.3, 1.3, 20, accent, 2, true)
	for i in 3: draw_line(Vector2(31 + i * 3, 79), Vector2(42 + i * 3, 95), Color(accent, 0.5), 1.2)
	for y in range(0, 100, 4): draw_line(Vector2(0, y), Vector2(100, y), Color(0.1, 0.3, 0.4, 0.10))
	draw_set_transform(Vector2.ZERO)
