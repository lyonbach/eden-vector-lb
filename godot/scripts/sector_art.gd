class_name SectorArt
extends RefCounted

static func draw(a,s: Vector2,g: int,progress: float,t: float) -> void:
	var hue=fposmod(.59+g*.61803398875,1)
	var c=Color.from_hsv(hue,.4,.9)
	var center=s*Vector2(.72+sin(g*2.3)*.08,.33+cos(g*.9)*.12)+a.depth.offset(0)
	var r=s.y*(.15+progress*.075)
	if CosmicRegions.dyson(g):DysonArt.background(a,s,g,progress);return
	# Natural celestial landmarks only; no transparent polygons or crosshatch overlays.
	match g%10:
		0:
			for side in [-1,1]:
				a.glow(center+Vector2(side*r*.8,side*r*.22),r*.7,c,.14)
				a.draw_circle(center+Vector2(side*r*.8,side*r*.22),r*.14,Color(c,.45))
		1:
			for i in 4:a.glow(center+Vector2(i*r*.12,0),r*(.5+i*.28),c,.025)
		2:
			for side in [-1,1]:
				var at=center+Vector2(side*r*.4,side*s.y*.22)
				a.draw_texture_rect(a.light,Rect2(at-Vector2(r*.16,s.y*.25),Vector2(r*.32,s.y*.5)),false,Color(c,.09))
			a.glow(center,r*.7,c,.2)
		3,5:
			for i in 7:
				var at=center+Vector2(sin(i*4.3+g)*r*2,cos(i*2.3)*r)
				a.draw_circle(at,7+(i%3)*4,c.darkened(.8));a.draw_arc(at,7+(i%3)*4,PI,PI*1.5,18,Color(c,.25),1,true)
		4:
			for arm in 3:
				var points=PackedVector2Array()
				for i in 65:
					var angle=i*.075+arm*TAU/3+g*.1+t*.003
					points.append(center+Vector2.from_angle(angle)*r*i/35)
				a.draw_polyline(points,Color(c,.06),14,true)
		6:
			a.glow(center,r*.7,c,.10)
		7,8:
			for i in 5:
				var at=center+Vector2((i-2)*r*.6,sin(i+g)*r*.5)
				a.draw_texture_rect(a.light,Rect2(at-Vector2(r*.9,r*.3),Vector2(r*1.8,r*.6)),false,Color(c,.055))
		9:
			a.draw_circle(center,r*.48,Color("030611"))
			for i in 5:a.draw_arc(center,r*(.55+i*.1),g*.4,g*.4+TAU*.8,70,Color(c,.18-i*.025),2,true)
