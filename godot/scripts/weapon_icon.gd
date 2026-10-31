class_name WeaponIcon
extends Control

var weapon_id: String = "pulse"

func _draw() -> void:
	var color: Color = Armory.COLORS.get(weapon_id, Color("79edcb"))
	var center = size * 0.5
	draw_circle(center, 17, Color(color, 0.12))
	match weapon_id:
		"laser", "hybrid":
			for y in [-6, 0, 6]: draw_line(center + Vector2(-19, y), center + Vector2(19, y), color, 2, true)
		"microwave":
			for radius in [7, 13, 19]: draw_arc(center + Vector2(-12, 0), radius, -0.8, 0.8, 16, color, 2, true)
		"magma", "plasma":
			draw_circle(center, 10, color); draw_circle(center + Vector2(3, -2), 5, Color("fff3dc"))
		_:
			for x in [-13, 0, 13]: draw_line(center + Vector2(x - 4, 0), center + Vector2(x + 4, 0), color, 4, true)
