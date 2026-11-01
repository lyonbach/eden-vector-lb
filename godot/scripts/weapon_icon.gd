class_name WeaponIcon
extends Control

var weapon_id: String = "pulse"
var signature_form: int = -1
var signature_color: Color = Color.WHITE

func configure(id: String, generation: int = 0) -> void:
	weapon_id = id; signature_form = SignatureArsenal.profile(generation).form if id == "hybrid" and generation > 0 else -1
	if signature_form >= 0: signature_color = SignatureArsenal.profile(generation).color
	queue_redraw()

func _draw() -> void:
	var color: Color = Armory.COLORS.get(weapon_id, Color("79edcb"))
	var center = size * 0.5
	if signature_form >= 0:
		color = signature_color
		draw_circle(center,20,Color(color,.12))
		match signature_form:
			0:
				for sign_value in [-1,1]:
					var points=PackedVector2Array()
					for n in 16: points.append(center+Vector2(-22+n*3,sin(n*.45)*sign_value*8))
					draw_polyline(points,color,2,true)
			1:
				for n in 3: draw_line(center+Vector2(-23+n*16,-6+n*6),center+Vector2(-13+n*16,-6+n*6),color,3,true)
			2:
				draw_arc(center,15,0,TAU,30,color,1.5,true)
				for n in 3: draw_circle(center+Vector2.from_angle(n*TAU/3)*15,3,color)
			3: draw_polyline(PackedVector2Array([center+Vector2(-15,-12),center+Vector2(14,0),center+Vector2(-15,12)]),color,3,true)
			4,9:
				for a in [-.6,-.2,.2,.6]: draw_line(center+Vector2(-15,0),center+Vector2.from_angle(a)*24,color,2,true)
			5: draw_circle(center,10,color); draw_circle(center+Vector2(3,-2),4,Color("fff4d5"))
			6:
				for r in [8,15,22]: draw_arc(center+Vector2(-12,0),r,-.9,.9,20,color,2,true)
			7: draw_line(center-Vector2(23,0),center+Vector2(23,0),color,4,true)
			8:
				for y in [-10,0,10]: draw_polyline(PackedVector2Array([center+Vector2(-9,y-3),center+Vector2(9,y),center+Vector2(-9,y+3)]),color,2,true)
		return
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
