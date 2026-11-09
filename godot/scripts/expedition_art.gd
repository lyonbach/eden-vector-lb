class_name ExpeditionArt
extends RefCounted

static func background(painter) -> void:
	var world=painter.world
	if not ExpeditionLog.active(world.run):return
	var event: Dictionary=world.run.exploration.activity
	var size=world.bounds();var travel=world.run.route_time
	if event.type not in ["surface","cave"]:return
	var hue=fposmod(.56+world.run.galaxy*.113,1)
	if event.type=="surface":
		painter.draw_texture_rect(Story.IMAGES[4],Rect2(Vector2.ZERO,size),false,Color("718191"))
	for i in 12:
		painter.draw_rect(Rect2(0,size.y*i/12,size.x,size.y/12+1),Color(Color.from_hsv(hue,.55,.13+i*.008),.6 if event.type=="surface" else 1))
	if event.type=="surface":
		var sun=Vector2(size.x*.78-travel*2,size.y*.18)
		painter.glow(sun,130,Color("ffd6aa"),.22);painter.draw_circle(sun,58,Color("d9b5a0"))
		for layer in 3:
			var points=PackedVector2Array([Vector2(-40,size.y),Vector2(-40,size.y*.6)])
			for x in range(-40,int(size.x)+81,40):
				var y=size.y*(.58+layer*.10)+sin((x+travel*(12+layer*22))*.004+world.run.galaxy)*45+sin(x*.013+travel*.2)*16
				points.append(Vector2(x,y))
			points.append(Vector2(size.x+80,size.y))
			painter.draw_colored_polygon(points,Color.from_hsv(hue,.45,.22-layer*.045))
	else:
		for i in 16:
			var x=fposmod(i*173-travel*35,size.x+200)-100
			var y=size.y*.45+sin(i*2.6)*size.y*.23
			painter.glow(Vector2(x,y),30,Color("a08cf5"),.12)
	var top=PackedVector2Array([Vector2(-32,0)])
	var bottom=PackedVector2Array([Vector2(-32,size.y)])
	var top_edge=PackedVector2Array();var bottom_edge=PackedVector2Array()
	for x in range(-32,int(size.x)+65,32):
		var gap=ExpeditionFlight.corridor(world,x) if event.type=="cave" else Vector2(-40,ExpeditionFlight.surface_floor(world,x))
		top.append(Vector2(x,gap.x));bottom.append(Vector2(x,gap.y));top_edge.append(Vector2(x,gap.x));bottom_edge.append(Vector2(x,gap.y))
	top.append(Vector2(size.x+64,0));bottom.append(Vector2(size.x+64,size.y))
	if event.type=="cave":
		painter.draw_colored_polygon(top,Color("171d31"));painter.draw_polyline(top_edge,Color("7885ac"),3,true)
	painter.draw_colored_polygon(bottom,Color("172631") if event.type=="surface" else Color("161e30"))
	painter.draw_polyline(bottom_edge,Color("829eb2"),3,true)
	# Facets and strata move with the collision terrain, with shaded rock
	# behind the brighter boundary. They never conceal a safe flight opening.
	for i in 32:
		var x=fposmod(i*97-travel*150,size.x+194)-97
		var next=x+97
		var gap=ExpeditionFlight.corridor(world,x) if event.type=="cave" else Vector2(-40,ExpeditionFlight.surface_floor(world,x))
		var other=ExpeditionFlight.corridor(world,next) if event.type=="cave" else Vector2(-40,ExpeditionFlight.surface_floor(world,next))
		var tone=.16+fposmod(sin(float(i*17+world.run.galaxy))*35,1)*.07
		painter.poly([Vector2(x,gap.y+3),Vector2(next,other.y+3),Vector2(next-25,size.y+20),Vector2(x-38,size.y+20)],Color.from_hsv(hue,.22,tone))
		painter.draw_line(Vector2(x,gap.y+7),Vector2(x+27,gap.y+70),Color("0a1424"),3,true)
		painter.draw_line(Vector2(x,gap.y+6),Vector2(next,other.y+6),Color("9ca2b944"),1.3,true)
		if event.type=="cave":
			painter.poly([Vector2(x,gap.x-4),Vector2(next,other.x-4),Vector2(next+30,-20),Vector2(x-15,-20)],Color.from_hsv(hue,.25,tone*.9))
			painter.draw_line(Vector2(x,gap.x-7),Vector2(x+45,gap.x-62),Color("080f1d"),3,true)
	for i in 22:
		var x=fposmod(i*111-travel*150,size.x+130)-65
		var gap=ExpeditionFlight.corridor(world,x) if event.type=="cave" else Vector2(-40,ExpeditionFlight.surface_floor(world,x))
		var at=Vector2(x,gap.y+14)
		painter.poly([at+Vector2(-12,18),at+Vector2(-4,-9),at+Vector2(3,-17),at+Vector2(13,14)],Color("67588d"),Color("b4a3db"),1)
		if i%3==0:painter.glow(at-Vector2(0,3),22,Color("bca0ff"),.18)

static func objectives(painter) -> void:
	var world=painter.world
	if ExpeditionLog.active(world.run):
		if world.run.exploration.activity.type in ["probe","rescue"]:
			painter.ship("aegis",world.mission.p,.24,0,.6 if world.mission.failed else 1)
			painter.draw_arc(world.mission.p,38,0,TAU,40,Color("c5a6ff"),2,true)
			if world.run.exploration.activity.type=="rescue":painter.draw_arc(world.mission.p,44,-PI*.5,-PI*.5+maxf(.01,TAU*world.mission.progress/5),40,Color("79edcb"),3,true)
		else:
			for node in world.mission.get("nodes",[]):
				painter.glow(node.p,50,Color("c4a1ff"),.35)
				painter.draw_arc(node.p,34,painter.clock,painter.clock+TAU*.8,32,Color("d7c4ff"),2,true)
				painter.poly([node.p+Vector2(-8,0),node.p+Vector2(0,-14),node.p+Vector2(8,0),node.p+Vector2(0,14)],Color("d6c2ff"))
	if ExpeditionLog.active(world.run) and world.run.route_time<1.4:
		painter.draw_rect(Rect2(Vector2.ZERO,world.bounds()),Color(.02,.03,.08,.65*(1-world.run.route_time/1.4)))
	if not world.run.exploration.passenger.is_empty():
		var at=ExpeditionFlight.companion(world)
		painter.ship(str(world.run.exploration.passenger.ship),at,.22,world.bank*.5)
		painter.draw_line(at+Vector2(-20,27),at+Vector2(-20+40*world.run.exploration.passenger.hp/100,27),Color("79edcb"),3)
	if world.run.exploration.active_gear=="wingmate":
		painter.ship("kestrel",world.player+Vector2(-35,-50+sin(painter.clock*3)*5),.12,0)
	elif world.run.exploration.active_gear=="lattice" and world.lattice_cooldown<=0:
		painter.draw_arc(world.player,44,-PI*.7,PI*.7,48,Color("a6b8ff66"),2,true)
