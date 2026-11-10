class_name SectorArt
extends RefCounted

static func draw(a,s: Vector2,g: int,progress: float,t: float) -> void:
	var hue=fposmod(.59+g*.61803398875,1)
	var c=Color.from_hsv(hue,.4,.9)
	var center=s*Vector2(.72+sin(g*2.3)*.08,.33+cos(g*.9)*.12)+a.depth.offset(0)
	var r=s.y*(.15+progress*.075)
	match g%10:
		0:
			for side in [-1,1]:
				a.glow(center+Vector2(side*r*.8,side*r*.22),r*.7,c,.14)
				a.draw_circle(center+Vector2(side*r*.8,side*r*.22),r*.14,Color(c,.45))
		1:
			for i in 5:a.draw_arc(center,r*(.7+i*.17),.12+i*.2,4.8+i*.1,64,Color(c,.12-i*.015),4-i*.5,true)
		2:
			for side in [-1,1]:a.poly([center+Vector2(-r*.16,0),center+Vector2(side*r*.8,side*s.y*.55),center+Vector2(r*.16,0)],Color(c,.10))
			a.glow(center,r*.7,c,.25)
		3:
			for i in 7:
				var at=center+Vector2(sin(i*4.3+g)*r*2,cos(i*2.3)*r)
				a.poly([at+Vector2(-7,-45),at+Vector2(9,-50),at+Vector2(4,50),at+Vector2(-10,35)],Color(c.darkened(.7),.55),Color(c,.15),1)
		4:
			for arm in 3:
				var points=PackedVector2Array()
				for i in 65:
					var angle=i*.075+arm*TAU/3+g*.1+t*.003
					points.append(center+Vector2.from_angle(angle)*r*i/35)
				a.draw_polyline(points,Color(c,.10),8,true);a.draw_polyline(points,Color(c,.22),1.5,true)
		5:
			for i in 9:
				var at=center+Vector2.from_angle(i*TAU/9+g*.2)*r*(.8+(i%3)*.35)
				a.poly([at+Vector2(-22,-12),at+Vector2(18,-28),at+Vector2(35,8),at+Vector2(-4,27)],Color(c.darkened(.55),.5))
		6:
			a.draw_set_transform(center,-.4+g*.01)
			for i in 5:ExpeditionArt.ellipse(a,Vector2.ZERO,Vector2(r*(1.3+i*.14),r*(.2+i*.035)),Color(c,.12))
			a.draw_set_transform(Vector2.ZERO)
		7:
			for i in 8:
				var x=center.x+(i-4)*r*.44
				a.draw_line(Vector2(x,center.y-r),Vector2(x+r*.5,center.y+r),Color(c,.1),2,true)
				a.draw_line(Vector2(x,center.y+r),Vector2(x+r*.5,center.y-r),Color(c,.08),2,true)
		8:
			for band in 4:
				var points=PackedVector2Array()
				for i in 45:points.append(Vector2(s.x*i/44,s.y*(.18+band*.12)+sin(i*.14+g)*r*.4))
				a.draw_polyline(points,Color(c,.06),22,true)
		9:
			a.draw_circle(center,r*.48,Color("030611"))
			for i in 6:a.draw_arc(center,r*(.55+i*.1),g*.4,g*.4+TAU*.8,70,Color(c,.22-i*.025),2,true)
