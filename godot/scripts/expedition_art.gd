class_name ExpeditionArt
extends RefCounted

static func background(painter) -> void:
	var w=painter.world
	if not ExpeditionLog.active(w.run) or w.run.exploration.activity.type not in ["surface","cave"]:return
	var p=ExpeditionBiomes.for_world(w)
	var size=w.bounds();var time=w.run.route_time
	for i in 16:
		painter.draw_rect(Rect2(0,size.y*i/16,size.x,size.y/16+1),p.sky.lerp(p.rock,.25*i/16.0))
	if p.cave: cavern_depth(painter,p,size,time)
	else: alien_sky(painter,p,size,time)
	terrain(painter,p,size,time)

static func alien_sky(a,p: Dictionary,s: Vector2,t: float) -> void:
	var off=a.depth.offset(0)
	var sun=Vector2(s.x*(.65+sin(p.phase)*.12),s.y*.24)+off
	a.glow(sun,s.y*.22,p.accent,.14)
	a.draw_circle(sun,s.y*.056,p.light)
	if p.index in [0,3]:a.draw_circle(sun+Vector2(-s.y*.13,-s.y*.06),s.y*.028,p.accent)
	var moon=Vector2(s.x*.27,s.y*.25)+off
	var r=s.y*(.12+p.layout*.018)
	a.draw_circle(moon,r,p.rock.darkened(.3))
	for stripe in 7:
		a.draw_arc(moon,r*(.25+stripe*.1),p.phase+stripe*.13,p.phase+stripe*.13+PI*1.3,44,Color(p.light,.06),2+stripe,true)
	for i in 6:
		var at=moon+Vector2(sin(i*3.1+p.phase),cos(i*2.4))*r*.6
		a.draw_arc(at,r*(.14+i*.01),.2,4.5,22,Color(p.accent,.13),2,true)
	if p.index in [1,4,5]:
		a.draw_set_transform(moon,-.32+p.layout*.13)
		for i in 4:ellipse(a,Vector2.ZERO,Vector2(r*1.8,r*.3+i*2),Color(p.light,.10))
		a.draw_set_transform(Vector2.ZERO)
	for i in 52:
		var x=fposmod(i*137.1+p.seed*.03-t*1.4,s.x)
		var y=fposmod(i*63.7+p.phase*11,s.y*.52)
		a.draw_circle(Vector2(x,y)+off,.7+(i%3)*.35,Color(p.light,.16+(i%4)*.06))
	# High atmosphere bands are distant, distinct from collision terrain.
	for band in 3:
		var points=PackedVector2Array()
		for i in 28:
			var x=i*s.x/27
			points.append(Vector2(x,s.y*(.14+band*.075)+sin(x/s.y*2.7+p.phase+t*.025)*s.y*.028)+a.depth.offset(0))
		a.draw_polyline(points,Color(p.accent,.06 if p.index!=2 else .14),12+band*4,true)
	for layer in 3:
		var points=PackedVector2Array([Vector2(-60,s.y)])
		for i in 55:
			var x=-60+i*(s.x+120)/54
			var d=(x+t*(8+layer*17))/s.y
			var shape=absf(sin(d*(2.2+p.layout)+p.phase+layer)) if p.index in [0,1,4] else sin(d*2.7+p.phase+layer)*.5+.5
			var y=s.y*(.61+layer*.09)-shape*s.y*(.13-layer*.025)
			points.append(Vector2(x,y)+a.depth.offset(layer)*.4)
		points.append(Vector2(s.x+60,s.y))
		a.draw_colored_polygon(points,p.sky.lerp(p.rock,.28+layer*.16))
		if p.index==2:
			for i in 10:
				var x=fposmod(i*217-t*(8+layer*17)+p.seed,s.x+220)-110
				var at=Vector2(x,s.y*(.66+layer*.08))+a.depth.offset(layer)*.4
				fungus(a,at,s.y*(.06+layer*.015),p.rock.darkened(.35-layer*.08),p.accent,.12)
		if p.index==4:
			for i in 5:
				var x=fposmod(i*359+p.seed-t*(10+layer*12),s.x+320)-160
				var y=s.y*(.44+layer*.12)+sin(i+p.phase)*s.y*.05
				a.poly([Vector2(x-55,y),Vector2(x+70,y-8),Vector2(x+35,y+22),Vector2(x-15,y+60)],p.rock.darkened(.5-layer*.08))
	if p.index==5:
		for i in 18:
			var y=s.y*(.72+i*.013)
			a.draw_line(Vector2(0,y),Vector2(s.x,y),Color(p.light,.05),1,true)

static func cavern_depth(a,p: Dictionary,s: Vector2,t: float) -> void:
	for layer in 2:
		var shade=p.rock.darkened(.64-layer*.15)
		for i in 15:
			var x=fposmod(i*179+p.seed*.07-t*(12+layer*16),s.x+200)-100
			var y=s.y*(.34+sin(i*2.3+p.phase)*.18)
			if p.index==3:
				var line=PackedVector2Array([Vector2(x,-10),Vector2(x-40,y*.5),Vector2(x+20,y),Vector2(x-55,s.y+10)])
				a.draw_polyline(line,shade,14-layer*4,true)
			elif p.index==4:
				a.draw_rect(Rect2(x,0,24,s.y),shade)
				for n in 5:a.draw_rect(Rect2(x+3,s.y*(.17+n*.14),18,4),Color(p.accent,.17))
			else:
				a.poly([Vector2(x-24,-20),Vector2(x+32,-20),Vector2(x+40,y),Vector2(x,y+60),Vector2(x-16,y)],shade)
				a.poly([Vector2(x+60,s.y+20),Vector2(x+130,s.y+20),Vector2(x+105,s.y-y*.6)],shade)
			a.glow(Vector2(x,y),s.y*.08,p.accent,.07)
	if p.index==1:
		for i in 7:
			var x=fposmod(i*271-t*20+p.seed,s.x+200)-100
			a.draw_line(Vector2(x,s.y*.18),Vector2(x+sin(i)*50,s.y*.9),Color(p.accent,.16),4,true)
	if p.index==5:
		for i in 6:
			var at=Vector2(fposmod(i*311-t*17+p.seed,s.x+200)-100,s.y*.5+sin(i+p.phase)*s.y*.12)
			a.draw_arc(at,s.y*.1,0,TAU,40,Color(p.accent,.15),3,true)

static func terrain(a,p: Dictionary,s: Vector2,t: float) -> void:
	var p_low=p.rock.darkened(.54)
	var top=PackedVector2Array([Vector2(-32,0)])
	var bottom=PackedVector2Array([Vector2(-32,s.y)])
	var te=PackedVector2Array();var be=PackedVector2Array()
	for x in range(-32,int(s.x)+65,16):
		var gap=ExpeditionFlight.corridor(a.world,x) if p.cave else Vector2(-40,ExpeditionFlight.surface_floor(a.world,x))
		top.append(Vector2(x,gap.x));bottom.append(Vector2(x,gap.y));te.append(Vector2(x,gap.x));be.append(Vector2(x,gap.y))
	top.append(Vector2(s.x+64,0));bottom.append(Vector2(s.x+64,s.y))
	if p.cave:a.draw_colored_polygon(top,p.rock.darkened(.55));a.draw_polyline(te,p.light.darkened(.25),2,true)
	a.draw_colored_polygon(bottom,p.rock.darkened(.4));a.draw_polyline(be,p.light.darkened(.2),2,true)
	for i in 24:
		var x=fposmod(i*117-t*p.speed,s.x+234)-117
		var gap=ExpeditionFlight.corridor(a.world,x) if p.cave else Vector2(-40,ExpeditionFlight.surface_floor(a.world,x))
		var next=ExpeditionFlight.corridor(a.world,x+117) if p.cave else Vector2(-40,ExpeditionFlight.surface_floor(a.world,x+117))
		a.poly([Vector2(x,gap.y+4),Vector2(x+117,next.y+4),Vector2(x+80,s.y+20),Vector2(x-20,s.y+20)],p.rock.darkened(.25+(i%3)*.09))
		if p.cave:a.poly([Vector2(x,gap.x-4),Vector2(x+117,next.x-4),Vector2(x+130,-20),Vector2(x-20,-20)],p.rock.darkened(.36+(i%3)*.08))
		for line in 3:
			var inset=12+line*16
			a.draw_line(Vector2(x,gap.y+inset),Vector2(x+117,next.y+inset+sin(i+line)*5),Color(p.light,.055),1,true)
			if p.cave:a.draw_line(Vector2(x,gap.x-inset),Vector2(x+117,next.x-inset),Color(p.light,.045),1,true)
		for facet in 3:
			var at_f=Vector2(x+facet*37,gap.y+70+facet*34)
			a.poly([at_f+Vector2(-12,7),at_f+Vector2(8,-4),at_f+Vector2(25,17),at_f+Vector2(-5,21)],p_low,Color(p.light,.06),.7)
		var at=Vector2(x,gap.y+65)
		if p.index in [0,1] and p.cave or p.index==1 and not p.cave:
			crystal(a,at,18+(i%4)*6,p)
		elif p.index==2 and not p.cave or p.index==3 and p.cave:
			fungus(a,at+Vector2(0,35),25+(i%3)*8,p.rock,p.accent,.18)
		elif p.index==4 and p.cave:
			a.draw_rect(Rect2(x,gap.y+9,70,11),p.rock)
			a.draw_line(Vector2(x+8,gap.y+13),Vector2(x+55,gap.y+13),p.accent,2,true)
		else:
			a.draw_line(at,at+Vector2(30,40),p.sky,3,true)
			a.draw_line(at+Vector2(6,0),at+Vector2(70,18),Color(p.light,.15),1,true)
		if p.index==0 and not p.cave or p.index==1 and p.cave:
			a.draw_polyline(PackedVector2Array([at,at+Vector2(18,20),at+Vector2(6,40),at+Vector2(35,70)]),p.accent,3,true)
			a.glow(at+Vector2(6,30),24,p.accent,.18)
		if p.cave and i%2==0:
			var roof=Vector2(x,gap.x-18)
			if p.index==4:
				a.draw_rect(Rect2(roof-Vector2(13,22),Vector2(26,22)),p.rock)
				a.draw_line(roof+Vector2(-8,-3),roof+Vector2(8,-3),p.accent,2,true)
			elif p.index==3:
				a.draw_arc(roof-Vector2(0,22),20,0,PI,20,p.accent.darkened(.4),3,true)
			else:a.poly([roof+Vector2(-15,-16),roof+Vector2(15,-16),roof+Vector2(4,10)],p.rock,p.accent,1)

static func crystal(a,at: Vector2,r: float,p: Dictionary) -> void:
	a.poly([at+Vector2(-r*.4,15),at+Vector2(-r*.2,-r),at+Vector2(r*.2,-r*1.2),at+Vector2(r*.5,10)],p.rock,p.light,1)
	a.draw_line(at+Vector2(r*.2,-r),at+Vector2(0,12),p.accent,2,true)
	a.glow(at-Vector2(0,r*.5),r,p.accent,.12)

static func fungus(a,at: Vector2,r: float,stem: Color,cap: Color,alpha: float) -> void:
	a.draw_line(at,at-Vector2(0,r),stem,5,true)
	a.poly([at+Vector2(-r,-r),at+Vector2(-r*.6,-r*1.5),at+Vector2(r*.5,-r*1.7),at+Vector2(r,-r)],stem,Color(cap,alpha),1)
	for i in 3:a.draw_circle(at+Vector2((i-1)*r*.4,-r*1.2),2,Color(cap,alpha+.1))

static func objectives(a) -> void:
	var w=a.world
	if ExpeditionLog.active(w.run):
		if w.run.exploration.activity.type in ["probe","rescue"]:
			a.ship("aegis",w.mission.p,.24,0,.6 if w.mission.failed else 1)
			a.draw_arc(w.mission.p,38,0,TAU,40,Color("c5a6ff"),2,true)
			if w.run.exploration.activity.type=="rescue":
				for arc in 4:a.draw_arc(w.mission.p,120,arc*TAU/4,arc*TAU/4+1.1,22,Color("79edcb55"),1.5,true)
			if w.run.exploration.activity.type=="rescue":a.draw_arc(w.mission.p,44,-PI*.5,-PI*.5+maxf(.01,TAU*w.mission.progress/5),40,Color("79edcb"),3,true)
			var hp=float(w.mission.get("hp",100))/100
			a.draw_line(w.mission.p+Vector2(-30,45),w.mission.p+Vector2(-30+60*hp,45),Color("79edcb"),3,true)
		else:
			for node in w.mission.get("nodes",[]):
				a.glow(node.p,50,Color("c4a1ff"),.35)
				a.draw_arc(node.p,34,a.clock,a.clock+TAU*.8,32,Color("d7c4ff"),2,true)
				a.poly([node.p+Vector2(-8,0),node.p+Vector2(0,-14),node.p+Vector2(8,0),node.p+Vector2(0,14)],Color("d6c2ff"))
			if not w.mission.nodes.is_empty():
				var target:Vector2=w.mission.nodes[0].p
				var delta=target-w.player
				if delta.length()>100:
					var tip=w.player+delta.normalized()*82
					var side=delta.normalized().orthogonal()*7
					a.poly([tip+delta.normalized()*8,tip-delta.normalized()*7+side,tip-delta.normalized()*7-side],Color("d7c4ffaa"))
	if not w.run.exploration.passenger.is_empty():
		var at=ExpeditionFlight.companion(w)
		a.ship(str(w.run.exploration.passenger.ship),at,.22,w.bank*.5)
		a.draw_line(at+Vector2(-20,27),at+Vector2(-20+40*w.run.exploration.passenger.hp/100,27),Color("79edcb"),3)
	var id=w.run.exploration.active_gear
	if id=="wingmate":a.ship("kestrel",w.player+Vector2(-35,-50+sin(a.clock*3)*5),.12,0)
	elif id=="lattice" and w.lattice_cooldown<=0:a.draw_arc(w.player,44,-PI*.7,PI*.7,48,Color("a6b8ff66"),2,true)
	elif id=="repulsor":a.draw_arc(w.player,50,-PI*.6,PI*.6,32,Color("8ecaff55"),2,true)
	elif id=="prism":
		for side in [-1,1]:a.poly([w.player+Vector2(8,side*27),w.player+Vector2(22,side*35),w.player+Vector2(0,side*38)],Color("c9b8ff"))

static func ellipse(a,at: Vector2,r: Vector2,color: Color) -> void:
	var points=PackedVector2Array()
	for i in 65:points.append(at+Vector2(cos(i*TAU/64)*r.x,sin(i*TAU/64)*r.y))
	a.draw_polyline(points,color,2,true)
