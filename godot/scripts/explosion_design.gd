class_name ExplosionDesign
extends RefCounted

const STYLES=["rock","ice","metal","crystal","organic","fighter","capital","boss","player","missile"]
const COLORS={"rock":"d4ae85","ice":"9deaff","metal":"ffcb7c","crystal":"ceacff","organic":"a6efa5","fighter":"ffb673","capital":"ff9e66","boss":"dcc0ff","player":"92dfff","missile":"ffc477"}

static func for_entity(entity: Dictionary) -> String:
	if entity.kind=="boss":return "boss"
	if entity.kind=="asteroid":return {"ice":"ice","metal":"metal","shard":"ice","diamond":"crystal"}.get(entity.get("rock_type","carbon"),"rock")
	if CreatureEcology.is_creature(entity.kind):return "organic"
	return "capital" if entity.kind=="carrier" else "fighter"

static func create(world,at: Vector2,radius: float,heavy: bool,style: String) -> void:
	if not STYLES.has(style):style="capital" if heavy else "fighter"
	if world.explosions.size()>=14:world.explosions.pop_front()
	var duration={"rock":.7,"ice":.85,"metal":.8,"crystal":.95,"organic":1.0,"fighter":.85,"capital":1.4,"boss":2.1,"player":1.6,"missile":.85}[style]
	world.explosions.append({"p":at,"r":radius,"age":0.0,"duration":duration,"rotation":world.fx.randf()*TAU,"heavy":heavy,"style":style,"variant":world.fx.randi_range(0,2)})
	var color=Color(COLORS[style])
	world.burst(at,color,mini(50,8+int(radius*.16)) if not heavy else 42,140+minf(radius*1.4,230))
	if style in ["organic","ice","crystal"]:
		for i in mini(16,int(radius*.18)+4):
			if world.particles.size()>=450:break
			var life=world.fx.randf_range(.4,1.1)
			world.particles.append({"p":at,"v":Vector2.from_angle(world.fx.randf()*TAU)*world.fx.randf_range(45,180),"life":life,"total":life,"size":world.fx.randf_range(1,3),"color":color,"mote":style=="organic","shard_fx":style!="organic"})
	if style!="missile":world.shake=maxf(world.shake,minf(7,radius*(.025 if style in ["ice","organic"] else .045)))
	if heavy or radius>=78:world.tactile.emit("blast")

static func draw(a,b: Dictionary) -> void:
	var kind=str(b.get("style","capital" if b.heavy else "fighter"))
	var age=float(b.age);var u=clampf(age/float(b.duration),0,1)
	var radius=float(b.r);var at:Vector2=b.p;var rot=float(b.rotation)
	var c=Color(COLORS.get(kind,"ffb673"))
	var spread=1-exp(-age*12)
	if kind in ["rock","metal"]:
		for i in 4:
			var center=at+Vector2.from_angle(rot+i*TAU/4)*radius*u*.65
			a.glow(center,radius*(.2+u*.5),Color("45414a" if kind=="rock" else "283c50"),(1-u)*.42)
		if kind=="metal":
			a.glow(at,radius*.65,c,exp(-age*16)*.7)
			for i in 10:
				var axis=Vector2.from_angle(rot+i*TAU/10)
				a.draw_line(at+axis*radius*u*.5,at+axis*radius*(.3+u*1.2),Color(c,(1-u)*.65),1.5,true)
		else:
			for i in 7:
				var point=at+Vector2.from_angle(rot+i*TAU/7)*radius*u
				a.draw_circle(point,maxf(.5,radius*.035*(1-u)),Color(c,(1-u)*.7))
		return
	if kind in ["ice","crystal"]:
		a.glow(at,radius*(.3+u),c,exp(-age*9)*.35)
		for i in 8:
			var axis=Vector2.from_angle(rot+i*TAU/8)
			var p=at+axis*radius*(.2+u*.85)
			a.poly([p+axis*radius*.1,p-axis*radius*.06+axis.orthogonal()*radius*.04,p-axis*radius*.06-axis.orthogonal()*radius*.04],Color(c,(1-u)*.75))
		if age<.6:a.draw_arc(at,radius*(.15+u*1.3),rot,rot+TAU*.9,48,Color(c,(1-u)*.45),1.5,true)
		return
	if kind=="organic":
		for i in 7:
			var point=at+Vector2.from_angle(rot+i*TAU/7)*radius*u*.9
			a.glow(point,radius*(.16+.22*u),c,(1-u)*.22)
			a.draw_circle(point,2+(1-u)*3,Color(c,(1-u)*.65))
		a.draw_arc(at,radius*(.2+u),rot,rot+PI*1.3,32,Color(c,(1-u)*.25),2,true)
		return
	# Ships ignite; larger reactors cascade into delayed secondary detonations.
	var cores=4 if kind=="boss" else 3 if kind in ["capital","player"] else 2 if kind=="missile" else 1
	for i in cores:
		var local_age=age-i*(.19 if kind=="boss" else .12)
		if local_age<0:continue
		var center=at+Vector2.from_angle(rot+i*2.3)*radius*(0 if i==0 else .46)
		var sub_r=radius*(1 if i==0 else .48)
		var alpha=exp(-local_age*(6 if cores>1 else 9))
		var growth=.25+(1-exp(-local_age*13))*.8
		a.glow(center,sub_r*1.7*growth,c,alpha*.5)
		a.draw_set_transform(center,rot+i*.8)
		a.draw_texture_rect(a.fireball,Rect2(-Vector2.ONE*sub_r*growth,Vector2.ONE*sub_r*growth*2),false,Color(c.lightened(.65),alpha))
		a.draw_set_transform(Vector2.ZERO)
		a.glow(center,sub_r*.25,c.lightened(.9),exp(-local_age*22))
		if local_age<.55:a.draw_arc(center,sub_r*(.15+local_age*2.6),0,TAU,48,Color(c,alpha*.5),2 if cores==1 else 3,true)
	if cores>1:
		for i in 5:
			var center=at+Vector2.from_angle(rot+i*TAU/5)*radius*u*.7+Vector2(0,-age*12)
			a.glow(center,radius*(.2+u*.4),Color("242b38"),(1-u)*minf(.5,age))
